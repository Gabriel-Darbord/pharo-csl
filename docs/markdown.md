# Citation keys in a Markdown text

This small program reads a Markdown text with citation keys, writes the
citations in their places, and adds the list of references at the end. A citation
stands in brackets, as in Pandoc: `[@doe2024]`, `[see @doe2024, 12-15]` or
`[@doe2024; @smith2020]`.

Paste it into a Playground.

```smalltalk
| text references document citeFrom pattern citations result |
text := 'Rivers change their names [@rivers, 12]. Mountains keep theirs [see @mountains; @rivers].'.
references := CSLReferenceReader readAllFrom: '[
	{ "id": "rivers", "type": "article-journal", "title": "Rivers and their names",
	  "author": [ { "family": "Doe", "given": "Jane" } ], "container-title": "Journal of Maps", "volume": 12,
	  "page": "10-25", "issued": { "date-parts": [ [ 2024 ] ] } },
	{ "id": "mountains", "type": "book", "title": "Mountains",
	  "author": [ { "family": "Smith", "given": "Ali" } ], "publisher": "Map Press", "issued": { "date-parts": [ [ 2020 ] ] } } ]'.

document := CSLDocument style: (CSLLibrary default styleNamed: 'apa').
document
	format: CSLMarkdownFormat new;
	addReferences: references.

"From 'see @rivers, 12' to a cite with a prefix and a locator."
citeFrom := [ :part |
	| key cite |
	key := part copyAfter: $@.
	cite := CSLCite id: (key copyUpTo: $,) trimBoth.
	cite prefix: (part copyUpTo: $@) trimLeft.
	(key includes: $,) ifTrue: [ cite locator: (key copyAfter: $,) trimBoth ].
	cite ].

"First find all citations: a later one can change the text of an earlier one."
pattern := '\[[^]@]*@[^]]+\]' asRegex.
citations := OrderedCollection new.
pattern matchesIn: text do: [ :match |
	| parts |
	parts := (match copyWithoutAll: '[]') substrings: ';'.
	citations add: (document add: (CSLCitation withAll: (parts collect: citeFrom))) ].

"Then write each one in its place."
result := pattern copy: text translatingMatchesUsing: [ :match | document textOf: citations removeFirst ].
result. "'Rivers change their names (Doe, 2024, p. 12). Mountains keep theirs (Doe, 2024; see Smith, 2020).'"

String streamContents: [ :stream |
	stream
		nextPutAll: result; lf; lf;
		nextPutAll: '# References'; lf; lf;
		nextPutAll: document bibliography ]
```

The last expression answers this text:

```markdown
Rivers change their names (Doe, 2024, p. 12). Mountains keep theirs (Doe, 2024; see Smith, 2020).

# References

Doe, J. (2024). Rivers and their names. *Journal of Maps*, *12*, 10–25.

Smith, A. (2020). *Mountains*. Map Press.
```

## To go on from here

- **A file.** Take `'article.md' asFileReference contents` for the text, and give
  the file of the references to `readAllFrom:`.
- **A key without a reference.** `add:` signals a `CSLError` that names the key.
- **Notes.** For a style that writes footnotes, such as
  `chicago-notes-bibliography`, write `[^1]` in the place of the citation, and
  `[^1]: ` with its text at the end. `document style isNoteStyle` says which kind
  a style is.
- **Labels.** Here a locator is a page. For a chapter, send `label: 'chapter'` to
  the cite.
