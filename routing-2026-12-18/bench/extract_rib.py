#!/usr/bin/env python3
"""Extract one intact peer's IPv4 unicast RIB from the dated RIS MRT archive."""
import array
import collections
import datetime as dt
import gzip
import hashlib
import ipaddress
import json
from pathlib import Path
import struct

root = Path(__file__).resolve().parents[1]
src = root / "data/bview.20261218.0000.gz"
dest = root / "data/full.txt"
digest = hashlib.file_digest(src.open("rb"), "sha256").hexdigest()
if digest != "11bf08295035267a517963ab6c65e864201eac8fba19c2e0aa376d2adb1c482b":
    raise ValueError("This script expects the RRC20 midnight 2026-12-18 snapshot")
u16 = struct.Struct("!H").unpack_from
header = struct.Struct("!IHHI").unpack
entry = struct.Struct("!H4xH").unpack_from
peers, routes = [], []
subtypes = collections.Counter()
with gzip.open(src) as f:
    while h := f.read(12):
        ts, typ, sub, size = header(h)
        assert typ == 13
        b = f.read(size)
        assert len(b) == size
        subtypes[sub] += 1
        if sub == 1:  # PEER_INDEX_TABLE
            assert not peers
            stamp = dt.datetime.fromtimestamp(ts, dt.timezone.utc).isoformat()
            i = 6 + u16(b, 4)[0]
            count = u16(b, i)[0]
            i += 2
            for n in range(count):
                flags = b[i]
                i += 5
                alen, aslen = (16 if flags & 1 else 4), (4 if flags & 2 else 2)
                ip = str(ipaddress.ip_address(b[i:i+alen]))
                i += alen
                asn = int.from_bytes(b[i:i+aslen], "big")
                i += aslen
                peers.append(dict(index=n, asn=asn, peer=ip))
                routes.append(array.array("Q"))
            assert i == size
        elif sub == 2:  # RIB_IPV4_UNICAST
            length = b[4]
            assert 0 <= length <= 32
            i = 5 + (length+7)//8
            ip = int.from_bytes(b[5:i].ljust(4, b'\0'), "big")
            assert ip & (0xffffffff >> length) == 0
            key = (ip << 8) + length
            entries = u16(b, i)[0]
            i += 2
            for _ in range(entries):
                peer, attrsize = entry(b, i)
                routes[peer].append(key)
                i += 8 + attrsize
            assert i == size
        elif sub != 4:  # IPv6 unicast is outside the IPv4 test.
            raise ValueError(f"unexpected MRT subtype {sub}")
for p, r in zip(peers, routes):
    p["ipv4_entries"] = len(r)
peers.sort(key=lambda p: p["ipv4_entries"], reverse=True)
print(peers[:12], subtypes, flush=True)
chosen = peers[0]
raw = routes[chosen["index"]]
unique = sorted(set(raw) - {0})
assert len(unique) > 900_000, "No full-table peer in this dump"
with dest.open("w") as out:
    for key in unique:
        out.write(f"{ipaddress.IPv4Address(key >> 8)}/{key & 255}\n")
metadata = dict(
    source="https://data.ris.ripe.net/rrc20/2026.12/" + src.name, utc=stamp,
    sha256=digest, selected=chosen, selection="most IPv4 unicast entries",
    default_routes_excluded=raw.count(0), duplicates_removed=len(raw)-raw.count(0)-len(unique),
    prefixes=len(unique), prefix_lengths=dict(sorted(collections.Counter(k & 255 for k in unique).items())),
    output_sha256=hashlib.file_digest(dest.open("rb"), "sha256").hexdigest(),
    subtypes=subtypes, peers=peers)
(root / "results/rib.json").write_text(json.dumps(metadata, indent=2) + "\n")
print({k:v for k,v in metadata.items() if k != "peers"})
