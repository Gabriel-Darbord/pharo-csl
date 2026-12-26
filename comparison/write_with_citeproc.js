// Write the compared document with citeproc-js in every style.
//
//     node write_with_citeproc.js <data> <out> [<style> ...]
//
// <data> has the directories "styles" and "locales". <out> gets one JSON file for each style, with its citations and its
// bibliography in HTML. Without names of styles, styles.txt names them.
const fs = require("fs");
const path = require("path");
const CSL = require("citeproc");

const [data, out, ...names] = process.argv.slice(2);
const here = name => fs.readFileSync(path.join(__dirname, name), "utf8");
// citeproc-js stops at a volume that is a number of JSON and not a text.
const asText = (key, value) => typeof value === "number" && key !== "" && isNaN(key) ? String(value) : value;
const references = new Map(JSON.parse(here("references.json"), asText).map(each => [each.id, each]));
const document = JSON.parse(here("document.json"));
const styles = names.length ? names : here("styles.txt").trim().split("\n");

const system = {
  retrieveLocale(language) {
    const file = path.join(data, "locales", `locales-${language}.xml`);
    return fs.existsSync(file) ? fs.readFileSync(file, "utf8") : false;
  },
  // citeproc-js can change what it gets.
  retrieveItem: id => structuredClone(references.get(id)),
};

fs.mkdirSync(out, { recursive: true });
for (const style of styles) {
  const engine = new CSL.Engine(system, fs.readFileSync(path.join(data, "styles", `${style}.csl`), "utf8"));
  const isNote = engine.opt.xclass === "note";
  const citations = document.map((items, index) => ({
    citationID: `c${index}`,
    citationItems: structuredClone(items),
    properties: { noteIndex: isNote ? index + 1 : 0 },
  }));
  const texts = engine.rebuildProcessorState(citations, "html").map(([, , text]) => text);
  const bibliography = engine.makeBibliography();
  const entries = bibliography ? bibliography[1].map(each => each.trim()) : [];
  fs.writeFileSync(path.join(out, `${style}.json`), JSON.stringify({ citations: texts, bibliography: entries }, null, 1));
}
