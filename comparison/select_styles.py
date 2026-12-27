"""Write the names of the 200 styles of the comparison, by the rule in README.md.

    python3 select_styles.py <directory with the styles repository> > styles.txt
"""
import collections
import pathlib
import re
import sys

BUNDLED = """american-chemical-society american-medical-association american-political-science-association
american-sociological-association apa chicago-author-date chicago-notes-bibliography
chicago-shortened-notes-bibliography elsevier-harvard harvard-cite-them-right ieee mhra-notes
modern-language-association nature nlm-citation-sequence""".split()
MOST_USED = 100
TOTAL = 200

styles = pathlib.Path(sys.argv[1])
names = sorted(path.stem for path in styles.glob("*.csl"))
parents = collections.Counter()
for path in (styles / "dependent").glob("*.csl"):
    link = re.search(r'<link[^>]*rel="independent-parent"[^>]*>', path.read_text(encoding="utf-8"))
    parents[re.search(r'href="[^"]*/([^"/]+)"', link.group(0)).group(1)] += 1

chosen = [name for name in BUNDLED if name in names]
for name in sorted(names, key=lambda name: (-parents[name], name)):
    if len(chosen) == MOST_USED:
        break
    if name not in chosen:
        chosen.append(name)
rest = [name for name in names if name not in chosen]
count = TOTAL - len(chosen)
chosen += [rest[index * len(rest) // count] for index in range(count)]
print("\n".join(chosen))
