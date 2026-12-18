#!/usr/bin/env python3
"""Copy the guest serial log while recording host CPU contention by round."""
import csv
import datetime as dt
from pathlib import Path
import sys
import time

log = Path(sys.argv[1])
cpu = int(sys.argv[2])
base = Path(f"/sys/devices/system/cpu/cpu{cpu}")


def cpu_list(path):
    members = set()
    for field in path.read_text().strip().split(','):
        lo, _, hi = field.partition('-')
        members.update(range(int(lo), int(hi or lo)+1))
    return members


siblings = cpu_list(base / 'topology/thread_siblings_list')
sibling = next(iter(siblings-{cpu}), None)
other_l2 = set()
for path in (base / 'cache').glob('index*/level'):
    if path.read_text().strip() == '2':
        other_l2.update(cpu_list(path.parent / 'shared_cpu_list') - siblings)
tracked = {'cpu'} | {f'cpu{i}' for i in siblings | other_l2}


def sample():
    stat = {}
    for line in Path("/proc/stat").read_text().splitlines():
        fields = line.split()
        if fields[0] in tracked:
            values = list(map(int,fields[1:9]))
            stat[fields[0]] = sum(values), values[3]+values[4]
    return stat, time.monotonic()


with log.open("w",buffering=1) as out, log.with_suffix(".host.csv").open("w",buffering=1) as host:
    writer = csv.writer(host)
    writer.writerow(["utc","dataset","round","host_cpu","sibling","seconds","cpu_busy_pct",
                     "sibling_busy_pct","host_busy_pct","sample_mhz"] +
                    [f"other_l2_cpu{i}_busy_pct" for i in sorted(other_l2)])
    prev, start = sample()
    for line in sys.stdin:
        line = line.rstrip("\r\n") + "\n"
        out.write(line)
        if not line.startswith("ROW,"):
            print(line, end="", flush=True)
        if line.startswith("CHECK,") or line.startswith("ROUND,"):
            new, end = sample()
            if line.startswith("ROUND,"):
                _, table, iteration = line.strip().split(',')
                def util(key):
                    if key not in new:
                        return ''
                    elapsed = new[key][0]-prev[key][0]
                    idle = new[key][1]-prev[key][1]
                    return round(100-100*idle/elapsed,2) if elapsed else ''
                freq = base / 'cpufreq/scaling_cur_freq'
                writer.writerow([dt.datetime.now(dt.timezone.utc).isoformat(),table,iteration,cpu,
                                 sibling,round(end-start,4),util(f'cpu{cpu}'),util(f'cpu{sibling}'),
                                 util('cpu'),int(freq.read_text())//1000 if freq.exists() else ''] +
                                [util(f'cpu{i}') for i in sorted(other_l2)])
            prev, start = new, end
