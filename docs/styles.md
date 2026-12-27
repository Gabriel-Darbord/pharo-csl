# Styles and languages

## Where they come from

The CSL project keeps its styles at
https://github.com/citation-style-language/styles and its languages at
https://github.com/citation-style-language/locales.

**They are not in this repository.** They are the work of many people under
[CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), which is another
licence than the one of this code. A program that hands them on must name the
CSL project, link to https://citationstyles.org, and keep the licence.
`licence` answers the licence that a style names.

`CSLLibrary default` downloads a file when it is first needed, and keeps it in
`pharo-local/csl` beside the image. It takes the files of one fixed commit of
each repository, so a style gives the same text next year:

```smalltalk
CSLLibrary stylesCommit.
CSLLibrary localesCommit
```

## Without a network

Clone the two repositories, or copy the files that you need, and make a library
that never downloads:

```smalltalk
CSLLibrary default: (CSLLibrary
	styles: '/data/styles' asFileReference
	locales: '/data/locales' asFileReference)
```

## The name of a style

It is the name of its file: `apa`, `ieee`, `nature`, `chicago-author-date`. The
[style repository of Zotero](https://www.zotero.org/styles) has a search, with
the same names at the end of the links.

Most names are dependent styles. They have only the name of a journal and the
one of the style that it uses. `styleNamed:` answers this other style, with the
name and the language of the journal:

```smalltalk
| style |
style := CSLLibrary default styleNamed: 'nature-physics'.
style title. "'Nature Physics'"
style parentId. "'http://www.zotero.org/styles/nature'"
```

A style of your own is a text:

```text
CSLStyle fromString: 'my-style.csl' asFileReference contents
```

## Languages

A style has a language, or takes American English. Give another one to the
document:

```smalltalk
| document |
document := CSLDocument style: (CSLLibrary default styleNamed: 'chicago-notes-bibliography') language: 'de-DE'.
document addReferences: (CSLReferenceReader readAllFrom: '[ {
	"id": "rivers", "type": "article-journal", "title": "Rivers", "author": [ { "family": "Doe", "given": "Jane" } ],
	"container-title": "Maps", "volume": 12, "issued": { "date-parts": [ [ 2024 ] ] } } ]').
document includeAll.
document bibliographyEntries first. "'Doe, Jane. „Rivers“. Maps 12 (2024).'"
```

The language changes the terms, the dates, the quotation marks and the order of
the names. It does not translate the titles. What a language does not define
comes from its main dialect (`fr-FR` for `fr-CA`), and then from American
English.

## A mistake in a style

It is a `CSLError` with its place:

```smalltalk
[ CSLStyle fromString: '<style xmlns="http://purl.org/net/xbiblio/csl" version="1.0" class="in-text">
	<citation>
		<layout>
			<txt variable="author"/>
		</layout>
	</citation>
</style>' ] on: CSLError do: [ :error | error messageText ]. "'Line 4, column 4: <txt> cannot stand inside <layout>'"
```

The reader finds broken XML, elements and attributes that do not exist or stand
in the wrong place, values that are not allowed, and macros that are missing or
call themselves. `line`, `column` and `problem` answer the parts of the message.
