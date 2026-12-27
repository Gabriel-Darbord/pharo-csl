# CSL

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-csl/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-csl/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

CSL writes citations and bibliographies in the style that a journal, a
university or a publisher asks for.

The [Citation Style Language](https://citationstyles.org) describes such styles
in XML. Zotero, Mendeley and Pandoc use it, and thousands of styles are free.
This library reads the styles of CSL 1.0.2 and references in the CSL-JSON form,
and writes plain text, HTML, Markdown or LaTeX. It is written in Pharo only.

## Example

```smalltalk
| references document citation |
references := CSLReferenceReader readAllFrom: '[
	{ "id": "rivers", "type": "article-journal", "title": "Rivers and their names",
	  "author": [ { "family": "Doe", "given": "Jane" }, { "family": "Smith", "given": "Ali" } ],
	  "container-title": "Journal of Maps", "volume": 12, "page": "10-25", "issued": { "date-parts": [ [ 2024 ] ] } },
	{ "id": "mountains", "type": "book", "title": "Mountains",
	  "author": [ { "family": "Doe", "given": "Jane" }, { "family": "Smith", "given": "Ali" } ],
	  "publisher": "Map Press", "issued": { "date-parts": [ [ 2024 ] ] } } ]'.
document := CSLDocument style: (CSLLibrary default styleNamed: 'chicago-author-date').
document addReferences: references.

citation := document cite: 'rivers'.
document textOf: citation. "'(Doe and Smith 2024)'"
document cite: 'mountains'.
document textOf: citation. "'(Doe and Smith 2024b)'"
document bibliographyEntries first. "'Doe, Jane, and Ali Smith. 2024a. Mountains. Map Press.'"
```

The second citation changed the first one: both works have the same authors and
the same year, so each year gets a letter.

`CSLLibrary default` downloads a style and a language when a program first asks
for them. [Styles and languages](docs/styles.md) says where the files go, and
how to work without a network.

## Load

```smalltalk
Metacello new
	baseline: 'CSL';
	repository: 'github://Gabriel-Darbord/pharo-csl:main/src';
	load
```

This loads the library. Other groups add to it, for example
`load: 'Citezen-Support'` in place of `load`:

- `Citezen-Support`: the library and its reader of BibTeX
- `Tests`: the library and its tests
- `all`: everything, with the checks that need the files of the CSL project

The library uses [Collation](https://github.com/Gabriel-Darbord/pharo-collation)
to sort names and titles as each language does.

## CSL and Citezen

[Citezen](https://github.com/Ducasse/Citezen) reads and writes BibTeX, and makes
lists of publications for web sites in a few forms of its own. It does not read
CSL styles. The two work together: the group `Citezen-Support` takes the entries
that Citezen has parsed, and makes references of them for any CSL style. See
[References](docs/references.md#bibtex).

## What it does not cover

- It does not look for references. A program gives them, from a file, from
  Zotero, or from `https://doi.org`.
- It has no editor for styles, and it does not write CSL.
- It leaves out CSL-M, the extensions of Juris-M for law in many languages.
- It writes no Word or OpenDocument files. A program can add an
  [output of its own](docs/outputs.md#your-own-output).

[What is left out](docs/limits.md) has the details.

## Documentation

- [A first bibliography](docs/first-bibliography.md)
- [Citation keys in a Markdown text](docs/markdown.md): a small program
- [References](docs/references.md): CSL-JSON, BibTeX, names and dates
- [Styles and languages](docs/styles.md): where they come from, their licence,
  and errors in a style
- [Documents](docs/documents.md): notes, "ibid.", and which citations change
- [Outputs](docs/outputs.md): text, HTML, Markdown, LaTeX, and your own
- [What is left out](docs/limits.md)
- [Tests](docs/testing.md): the official suite, and what fails and why
- [Comparison with citeproc-js](comparison/README.md)
- [Speed](docs/performance.md)
- [Changelog](CHANGELOG.md)

## Licence

The code is under the [MIT licence](LICENSE). The styles and the locales of the
CSL project are under
[CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/). They are not in
this repository.
