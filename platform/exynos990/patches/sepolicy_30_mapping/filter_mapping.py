#!/usr/bin/env python3
"""Drop types that no policy file declares from the 30.0 mapping files.

The files come from an SM8250 port, so they name Qualcomm types an Exynos source does not have; secilc
rejects the whole policy for one unknown name. Usage: filter_mapping.py <policy dir>... -- <mapping>...
"""
import pathlib
import re
import sys

DECL = re.compile(r"^\((?:type|typeattribute|typealias) ([^\s()]+)\)", re.M)
SET = re.compile(r"^\(typeattributeset ([^\s()]+_30_0) \(([^()]*)\)\)$")

split = sys.argv.index("--")
mappings = [pathlib.Path(p) for p in sys.argv[split + 1:]]
policy = {f for d in sys.argv[1:split] for f in pathlib.Path(d).rglob("*.cil")
          # mappings of other vendor versions are not compiled in
          if f.parent.name != "mapping" or f.name.startswith("30.0")}
declared = set()
for f in policy | set(mappings):
    declared.update(DECL.findall(f.read_text()))

for path in mappings:
    out, dropped = [], 0
    for line in path.read_text().splitlines():
        m = SET.match(line)
        if m:
            names = m.group(2).split()
            keep = [n for n in names if n in declared]
            dropped += len(names) - len(keep)
            if not keep:
                continue
            line = "(typeattributeset %s (%s))" % (m.group(1), " ".join(keep))
        out.append(line)
    path.write_text("\n".join(out) + "\n")
    print("%s: %d undeclared type(s) dropped" % (path.name, dropped))
