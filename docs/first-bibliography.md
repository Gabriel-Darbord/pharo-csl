# A first bibliography

You need three things: references, a style, and the places in your text that cite
the references.

## 1. The references

Most tools export the CSL-JSON form. In Zotero, choose *Export* and then *CSL
JSON*. For a work with a DOI, `https://doi.org` answers it too:

```bash
curl -LH 'Accept: application/vnd.citationstyles.csl+json' https://doi.org/10.1038/171737a0
```

`readAllFrom:` takes a text or a file:

```smalltalk
| references |
references := CSLReferenceReader readAllFrom: 'references.json' asFileReference
```

This page uses two references, written here:

```smalltalk
| references document citation |
references := CSLReferenceReader readAllFrom: '[
	{ "id": "watson", "type": "article-journal", "title": "Molecular structure of nucleic acids",
	  "author": [ { "family": "Watson", "given": "J. D." }, { "family": "Crick", "given": "F. H. C." } ],
	  "container-title": "Nature", "volume": 171, "issue": 4356, "page": "737-738", "issued": { "date-parts": [ [ 1953, 4, 25 ] ] } },
	{ "id": "brooks", "type": "book", "title": "The mythical man-month",
	  "author": [ { "family": "Brooks", "given": "Frederick P.", "suffix": "Jr." } ],
	  "publisher": "Addison-Wesley", "issued": { "date-parts": [ [ 1975 ] ] } } ]'.

"2. The style. Its name is the name of its file in the repository of the CSL project."
document := CSLDocument style: (CSLLibrary default styleNamed: 'apa').
document addReferences: references.

"3. The citations, in the order of the text."
citation := document cite: 'brooks'.
document textOf: citation. "'(Brooks, 1975)'"

"A citation of two references. The style puts them in its order."
citation := document add: (CSLCitation ids: #( 'watson' 'brooks' )).
document textOf: citation. "'(Brooks, 1975; Watson & Crick, 1953)'"

"A citation of some pages, with words before."
citation := document add: (CSLCitation with: ((CSLCite id: 'watson')
	prefix: 'see ';
	locator: '737-738')).
document textOf: citation. "'(see Watson & Crick, 1953, pp. 737–738)'"

"4. The list of references. It has the works that the text cites."
document bibliographyEntries first. "'Brooks, F. P., Jr. (1975). The mythical man-month. Addison-Wesley.'"
document bibliography
```

## Another style, language or output

Take the name of another style and nothing else changes:

| Style | The first citation |
| --- | --- |
| `apa` | (Brooks, 1975) |
| `ieee` | [1] |
| `modern-language-association` | (Brooks) |

[Styles and languages](styles.md) says how to find a name. To write HTML, send
this to the document at any time:

```text
document format: CSLHTMLFormat new
```

See [Outputs](outputs.md). To cite everything without a text, as for a list of
publications, send `includeAll` in place of the citations.
