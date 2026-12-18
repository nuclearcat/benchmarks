// SPDX-License-Identifier: GPL-2.0-only
#pragma once
#include "common.h"

// Optional prefix to each driver's original command line. A named run times
// exactly the requested methods. Unfiltered calls still run the full suite.
struct Selection {
    vector<string> methods;
    string profile;

    void parse(int &argc, char **&argv) {
        if (argc<2 || string(argv[1])!="--only") return;
        require(argc>=5, "usage: --only METHOD[,METHOD...] PROFILE ...");
        string names=argv[2];
        profile=argv[3];
        for (size_t pos=0;;) {
            auto end=names.find(',',pos);
            auto name=names.substr(pos,end-pos);
            require(!name.empty(),"empty method name");
            methods.push_back(name);
            if (end==string::npos) break;
            pos=end+1;
        }
        require(!profile.empty(),"missing profile");
        argc-=3;
        argv+=3;
    }
    bool has(const string &name) const {
        return methods.empty() || std::find(methods.begin(),methods.end(),name)!=methods.end();
    }
    bool pair(const string &name) const {
        return has(name) || has(name+"_chain");
    }
    void check(size_t count,const vector<string> &profiles) const {
        require(methods.empty() || methods.size()==count,"unsupported or duplicate method");
        require(profile.empty() || std::find(profiles.begin(),profiles.end(),profile)!=profiles.end(),
                "unsupported profile");
    }
};
static Selection selected;
