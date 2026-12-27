# References

## CSL-JSON

`CSLReferenceReader` reads the CSL-JSON form, the one that Zotero, Pandoc and
`https://doi.org` write. It takes a text or a file.

```smalltalk
| reference |
reference := (CSLReferenceReader readAllFrom: '[ {
	"id": "vlist", "type": "book", "title": "RELAX NG",
	"author": [ { "family": "van der Vlist", "given": "Eric" } ],
	"issued": { "date-parts": [ [ 2003, 12 ] ] } } ]') first.
reference type. "'book'"
(reference at: 'title'). "'RELAX NG'"
(reference at: 'author') first nonDroppingParticle. "'van der'"
```

A value with the wrong form is a `CSLError` that names the reference and the
variable, such as `Reference "doe": the variable "author" must be a list of
names`. This holds for the parts of a name and of a date too. `null` and an empty
text are the same as no value. A list or an object in the place of a text is left
out without an error, because Crossref writes such lists, for example for `ISSN`.

### Names

A name has the parts of CSL: `family`, `given`, `suffix`, `dropping-particle`,
`non-dropping-particle`, or only `literal` for an institution. When a source
leaves a particle or a suffix inside the family or the given name, it is found:
a particle starts with a small letter. To keep a name as it is, put it in
double quotation marks, or give `"parse-names": false`.

### Dates

A date is one of these:

| Form | Example |
| --- | --- |
| Parts | `{ "date-parts": [ [ 2024, 12, 24 ] ] }` |
| Range | `{ "date-parts": [ [ 2024, 1 ], [ 2024, 3 ] ] }` |
| Season | `{ "date-parts": [ [ 2024 ] ], "season": 1 }` |
| Uncertain | `{ "date-parts": [ [ 1550 ] ], "circa": true }` |
| Only a text | `{ "literal": "in press" }` |
| Extended Date/Time Format | `"2024-12-24"`, `"2024-01/2024-03"`, `"1550~"` |

A year before Christ is negative.

A date that is only a text sorts by this text, so it comes after all years, and
before them when the style sorts downwards. The specification does not name this
case. A reference without a date is always the last one.

### Text inside a title

A title can have the marks `<i>`, `<b>`, `<sub>`, `<sup>`,
`<span style="font-variant:small-caps;">` and `<span class="nocase">`. An output
writes them in its own form, and italic text inside italic text becomes upright.

### Variables in a note

Some programs keep what they do not know in the note, one variable on each line,
such as `original-date: 1850`. This is not part of CSL. Send
`readsNoteVariables: true` to a reader to read them.

## BibTeX

The group `Citezen-Support` reads BibTeX:

```smalltalk
Metacello new
	baseline: 'CSL';
	repository: 'github://Gabriel-Darbord/pharo-csl:main/src';
	load: 'Citezen-Support'
```

[Citezen](https://github.com/Ducasse/Citezen) parses the file, and
`CSLBibTeXReader` gives its entries the types and the variables of CSL:

```text
references := CSLBibTeXReader readAllFrom: 'references.bib' asFileReference contents.
document addReferences: references
```

A program that already has the entries of Citezen gives them to `readAll:`.

How the two share the work:

- Citezen reads the entries, the abbreviations of `@string`, and the texts that
  `#` joins.
- The names, the LaTeX in a text and the dates are read here. The parser of
  names in Citezen loses the given name of `Last, Jr., First`, and its expanded
  texts lose the braces. CSL needs them: they say which words keep their
  capitals.

What a reader should know:

- A title keeps the capitals of the file. Words in braces keep them also in a
  style that changes the case of titles. CSL asks for titles in sentence case,
  because title case can be made from it, and not the reverse.
- The names of BibTeX and the most used ones of BibLaTeX are known. A field
  without a variable in CSL is left out.
- A LaTeX command that is not known loses its name and keeps its text.
- A month can have a day, as in `"10~" # jan`, or be two months, as in
  `May--June`. When it is not understood, the date is the year alone.
- `and others` becomes a name "others".

The commit of Citezen is fixed in the baseline.
