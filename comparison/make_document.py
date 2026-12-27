"""Write the citations of the compared document: every reference is cited, in all ways that a document cites.

    python3 make_document.py references.json > document.json

The document has no chance in it: the same references give the same citations.
"""
import json
import pathlib
import sys

ids = [reference["id"] for reference in json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))]
# The sources give the references by type and language. Steps of 7 mix them; 7 has no common divisor with their number.
assert len(ids) % 7
ids = [ids[index * 7 % len(ids)] for index in range(len(ids))]

citations = []
rest = list(ids)


def cite(*items):
    citations.append([item if isinstance(item, dict) else {"id": item} for item in items])


def take(count):
    taken, rest[:count] = rest[:count], []
    return taken


while rest:
    for one in take(1):
        cite(one)
        cite(one)
        cite({"id": one, "locator": "12"})
        cite({"id": one, "locator": "12"})
        cite({"id": one, "locator": "14-19"})
    if rest:
        cite(*take(3))
    for one in take(1):
        cite({"id": one, "locator": "123-129", "label": "page"})
    if rest:
        cite(*take(5))
    for one in take(1):
        cite({"id": one, "prefix": "see ", "suffix": ", for example"})
    for one in take(1):
        cite({"id": one, "locator": "3", "label": "chapter"})
        # Cited some citations ago, and long ago.
        cite(citations[-3][0]["id"])
        cite({"id": citations[len(citations) // 2][0]["id"], "locator": "7"})
    if rest:
        cite(*take(8))
json.dump(citations, sys.stdout, ensure_ascii=False, indent=0)
