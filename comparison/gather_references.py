"""Collect 300 references from public sources in the CSL-JSON form.

    python3 gather_references.py works > works.json
    python3 gather_references.py things > things.json
    python3 gather_references.py join works.json things.json > references.json

A second run can give other references, because the sources grow.
"""
import html
import json
import pathlib
import re
import sys
import time
import urllib.parse
import urllib.request

AGENT = {"User-Agent": "csl-reference-gatherer/1.0"}
CSL_TYPES = {
    "journal-article": "article-journal", "proceedings-article": "paper-conference", "book": "book",
    "monograph": "book", "edited-book": "book", "reference-book": "book", "book-chapter": "chapter",
    "book-section": "chapter", "dissertation": "thesis", "report": "report", "posted-content": "article",
    "dataset": "dataset", "database": "dataset", "reference-entry": "entry-encyclopedia", "standard": "standard"}
TEXTS = """title title-short container-title container-title-short collection-title publisher publisher-place
volume issue page edition collection-number DOI ISBN ISSN URL language genre number medium event-title event-place
archive version""".split()
NAMES = "author editor translator director composer illustrator inventor container-author collection-editor".split()
TOTAL = 300
# How many works of a type and a language come from OpenAlex.
WORKS = [
    ("article", "en", 42), ("article", "fr", 15), ("article", "de", 15), ("article", "es", 14), ("article", "pt", 9),
    ("article", "it", 8), ("article", "ru", 7), ("article", "zh", 5), ("article", "ja", 5), ("article", "pl", 4),
    ("article", "tr", 4), ("article", "nl", 4),
    ("book", "en", 20), ("book", "fr", 6), ("book", "de", 6), ("book", "es", 4), ("book", "it", 3),
    ("book-chapter", "en", 18), ("book-chapter", "fr", 4), ("book-chapter", "de", 4), ("book-chapter", "es", 3),
    ("dissertation", "en", 7), ("dissertation", "fr", 2), ("report", "en", 7), ("dataset", "en", 6),
    ("preprint", "en", 6), ("reference-entry", "en", 4), ("standard", "en", 2)]
# The class of a thing in Wikidata, the CSL type, how many, and the property that gives its makers.
THINGS = [
    ("Q11424", "motion_picture", 8, "P57", "director"), ("Q5707594", "article-newspaper", 9, "P50", "author"),
    ("Q30070590", "article-magazine", 4, "P50", "author"), ("Q820655", "legislation", 5, None, None),
    ("Q131569", "treaty", 4, None, None), ("Q2334719", "legal_case", 5, None, None),
    ("Q253623", "patent", 4, "P61", "author"), ("Q7397", "software", 5, "P178", "author"),
    ("Q7366", "song", 5, "P86", "composer"), ("Q93184", "graphic", 4, "P170", "author"),
    ("Q87167", "manuscript", 3, "P50", "author"), ("Q861911", "speech", 3, "P823", "author"),
    ("Q35127", "webpage", 5, None, None), ("Q4006", "map", 2, "P170", "author"),
    ("Q21191270", "broadcast", 4, "P57", "director")]


def fetch(url, accept="application/json"):
    for pause in (2, 10, 30, None):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={**AGENT, "Accept": accept}), timeout=90) as answer:
                return json.load(answer)
        except (OSError, ValueError) as error:
            if getattr(error, "code", None) == 404 or pause is None:
                print(url, error, file=sys.stderr)
                return None
            # "Too many requests": the query service of Wikidata can ask for one request in a minute.
            time.sleep(90 if getattr(error, "code", None) == 429 else pause)


def clean(value):
    if isinstance(value, list):
        value = value[0] if value else None
    return html.unescape(re.sub(r"\s+", " ", str(value))).strip() if value else None


def names(values):
    result = []
    for value in values:
        name = {key: clean(value[key]) for key in ("family", "given", "suffix") if value.get(key)}
        if not name.get("family"):
            name = {"literal": clean(value.get("literal") or value.get("name") or name.get("given"))}
        if any(name.values()):
            result.append(name)
    return result


def from_doi(doi, language):
    item = fetch("https://doi.org/" + urllib.parse.quote(doi), "application/vnd.citationstyles.csl+json")
    if not item or not clean(item.get("title")):
        return None
    kind = item.get("type")
    result = {"id": "doi:" + doi, "type": CSL_TYPES.get(kind, kind if "-" not in kind else "document")}
    for key in NAMES:
        if item.get(key):
            result[key] = names(item[key])
    for key in TEXTS:
        if clean(item.get(key)):
            result[key] = clean(item[key])
    parts = (item.get("issued") or {}).get("date-parts")
    if parts and parts[0] and parts[0][0]:
        result["issued"] = {"date-parts": [[int(part) for part in parts[0]]]}
    result["language"] = result.get("language", language)
    return result


def works(kind, language, count):
    query = urllib.parse.urlencode({
        "filter": f"language:{language},type:{kind},has_doi:true", "per_page": count * 3, "select": "doi",
        "sort": "cited_by_count:desc"})
    found = []
    for work in (fetch("https://api.openalex.org/works?" + query) or {}).get("results", []):
        if len(found) == count:
            break
        item = from_doi(work["doi"].removeprefix("https://doi.org/"), language)
        if item:
            found.append(item)
    print(kind, language, len(found), file=sys.stderr)
    return found


def things(kind, csl_type, count, maker, role):
    makers = f"?item wdt:{maker} ?maker ." if maker else ""
    query = f"""SELECT ?item (SAMPLE(?links) AS ?n) WHERE {{
        ?item wdt:P31 wd:{kind} ; wdt:P577|wdt:P571|wdt:P585 ?date ; wikibase:sitelinks ?links . {makers}
        }} GROUP BY ?item ORDER BY DESC(?n) ?item LIMIT {count}"""
    time.sleep(65)
    rows = fetch("https://query.wikidata.org/sparql?" + urllib.parse.urlencode({"query": query}),
                 "application/sparql-results+json")
    found = []
    for row in rows["results"]["bindings"] if rows else []:
        found.append(thing(row["item"]["value"].rsplit("/", 1)[1], csl_type, maker, role))
    print(csl_type, len(found), file=sys.stderr)
    return found


def entities(ids):
    answer = fetch("https://www.wikidata.org/w/api.php?" + urllib.parse.urlencode(
        {"action": "wbgetentities", "ids": "|".join(ids), "props": "labels|claims", "format": "json"}))
    return answer["entities"]


def label(entity):
    labels = entity.get("labels", {})
    return (labels.get("en") or labels.get("mul") or next(iter(labels.values()), {})).get("value")


def values(entity, name):
    claims = entity.get("claims", {}).get(name, [])
    return [claim["mainsnak"]["datavalue"]["value"] for claim in claims if "datavalue" in claim["mainsnak"]]


def linked(entity, name):
    ids = [value["id"] for value in values(entity, name)[:12]]
    if not ids:
        return []
    found = entities(ids)
    return [found[each] for each in ids if label(found[each])]


def person(entity):
    text = label(entity)
    if "Q5" not in [value["id"] for value in values(entity, "P31")] or " " not in text:
        return {"literal": text}
    given, family = text.rsplit(" ", 1)
    return {"family": family, "given": given}


def thing(item_id, csl_type, maker, role):
    entity = entities([item_id])[item_id]
    result = {"id": "wikidata:" + item_id, "type": csl_type}
    makers = linked(entity, maker) if maker else []
    if makers:
        result[role] = [person(each) for each in makers]
    title = values(entity, "P1476")
    result["title"] = title[0]["text"] if title else label(entity)
    if title:
        result["language"] = title[0]["language"]
    for key, name in (("container-title", "P1433"), ("publisher", "P123"), ("publisher-place", "P291"),
                      ("authority", "P4884"), ("jurisdiction", "P1001")):
        found = linked(entity, name)
        if found:
            result[key] = label(found[0])
    for key, name in (("page", "P304"), ("volume", "P478"), ("issue", "P433"), ("number", "P1246"),
                      ("version", "P348"), ("URL", "P953"), ("URL", "P856")):
        found = values(entity, name)
        if found and key not in result:
            result[key] = found[-1]
    date = next((value for name in ("P577", "P571", "P585") for value in values(entity, name)), None)
    if date:
        parts = [int(part) for part in date["time"][1:11].split("-")][:max(1, date["precision"] - 8)]
        result["issued"] = {"date-parts": [parts]}
    if "URL" in result:
        result["accessed"] = {"date-parts": [[2026, 12, 24]]}
    return result


def join(paths):
    references = [reference for path in paths for reference in json.loads(pathlib.Path(path).read_text(encoding="utf-8"))]
    unique = list({reference["id"]: reference for reference in references}.values())
    assert len(unique) >= TOTAL, len(unique)
    # What is too much goes from the start: the English articles are the most numerous.
    return unique[len(unique) - TOTAL:]


command, *paths = sys.argv[1:]
if command == "works":
    result = [reference for arguments in WORKS for reference in works(*arguments)]
elif command == "things":
    result = [reference for arguments in THINGS for reference in things(*arguments)]
else:
    result = join(paths)
json.dump(result, sys.stdout, ensure_ascii=False, indent=1)
