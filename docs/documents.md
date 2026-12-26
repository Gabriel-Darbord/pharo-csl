# Documents

A `CSLDocument` looks at all citations together. The letter after a year, the
number of a reference and "ibid." depend on the citations around.

## Citations and cites

A citation is one place of the text: one pair of parentheses, or one note. It has
one or more cites, and each cite points to one reference:

```smalltalk
CSLCitation withAll: {
	((CSLCite id: 'rivers') prefix: 'see '; locator: '12-15'; yourself).
	((CSLCite id: 'mountains') locator: '3'; label: 'chapter'; yourself) }
```

- `prefix:` and `suffix:` are words before and after the cite.
- `locator:` is a place in the work. It is a page unless `label:` says another of
  the locators of CSL, such as `chapter`, `figure` or `verse`.
- `hidesAuthor: true` leaves the author out, for a text such as "Doe (2024) says".

## Changing a document

| Message | |
| --- | --- |
| `cite: id` | adds a citation of one reference at the end |
| `add: aCitation` | adds a citation at the end |
| `add: aCitation at: 3` | adds it between two others |
| `move: aCitation to: 1` | moves it |
| `remove: aCitation` | takes it out |
| `change: aCitation by: aBlock` | changes its cites |

`citationsChangedBy:` answers the other citations that have a new text. An editor
then writes only these again:

```smalltalk
| document first changed |
document := CSLDocument style: (CSLLibrary default styleNamed: 'chicago-author-date').
document addReferences: (CSLReferenceReader readAllFrom: '[
	{ "id": "a", "type": "book", "title": "Rivers", "author": [ { "family": "Doe" } ], "issued": { "date-parts": [ [ 2024 ] ] } },
	{ "id": "b", "type": "book", "title": "Mountains", "author": [ { "family": "Doe" } ], "issued": { "date-parts": [ [ 2024 ] ] } } ]').
first := document cite: 'a'.
document textOf: first. "'(Doe 2024)'"
changed := document citationsChangedBy: [ document cite: 'b' ].
changed asArray = { first }. "true"
document textOf: first. "'(Doe 2024b)'"
```

The text of a document is made when someone asks for it, and is kept until the
next change.

## Two references that look the same

A style can ask to tell them apart. The steps come in the order of the
specification: longer given names, more names, the conditions of the style, and
then a letter after the year.

## Notes

`document style isNoteStyle` says whether a style writes notes. Each citation is
then a note, and they have the numbers 1, 2, 3 and so on. When a text has notes
of its own between them, give the numbers with `noteNumber:`. A citation in the
text itself has the number 0.

```smalltalk
| document |
document := CSLDocument style: (CSLLibrary default styleNamed: 'chicago-notes-bibliography').
document addReferences: (CSLReferenceReader readAllFrom: '[
	{ "id": "a", "type": "book", "title": "Rivers", "author": [ { "family": "Doe", "given": "Jane" } ],
	  "publisher": "Map Press", "issued": { "date-parts": [ [ 2024 ] ] } } ]').
document cite: 'a'; cite: 'a'.
document citationTexts. "#('Jane Doe, Rivers (Map Press, 2024).' 'Doe, Rivers.')"
```

Styles know if a work was cited before, just before ("ibid."), or in a note near
by.

## Works that nothing cites

`include:` puts references into the bibliography that no citation names, and
`includeAll` all of them.
