"
I read references from BibTeX. Citezen (https://github.com/Ducasse/Citezen) parses the file; I give its entries the types and variables of CSL.

	CSLBibTeXReader readAllFrom: '@book{doe, author = {Jane Doe}, title = {A Book}, year = 2024}'.
	CSLBibTeXReader readAllFrom: 'references.bib' asFileReference contents

A program that already has the entries of Citezen gives them to me:

	CSLBibTeXReader readAll: aCZSet entries

I know the fields of BibTeX and the most used ones of BibLaTeX. Fields without a variable in CSL are left out.
"
Class {
	#name : 'CSLBibTeXReader',
	#superclass : 'Object',
	#instVars : [
		'entry',
		'result'
	],
	#category : 'CSL-Citezen',
	#package : 'CSL-Citezen'
}

{ #category : 'data' }
CSLBibTeXReader class >> literalVariables [
	"The fields whose characters mean nothing to LaTeX."

	^ #( 'doi' 'DOI' 'url' 'URL' 'isbn' 'ISBN' 'issn' 'ISSN' 'pmid' 'PMID' )
]

{ #category : 'reading' }
CSLBibTeXReader class >> readAll: someEntries [
	"Answer the references of entries of Citezen."

	^ CSLReferenceReader new readAll: (someEntries collect: [ :each | self new dictionaryFrom: each ])
]

{ #category : 'reading' }
CSLBibTeXReader class >> readAllFrom: aString [
	"Answer the references of a text in the BibTeX form."

	| set |
	set := CZBibParser parse: aString.
	set scope: CZSet standardDefinitions.
	^ self readAll: set entries
]

{ #category : 'data' }
CSLBibTeXReader class >> roles [

	^ #( 'author' 'author' 'editor' 'editor' 'translator' 'translator' 'bookauthor' 'container-author' )
]

{ #category : 'data' }
CSLBibTeXReader class >> types [

	^ {
		  ('article' -> 'article-journal').
		  ('book' -> 'book').
		  ('booklet' -> 'pamphlet').
		  ('collection' -> 'book').
		  ('conference' -> 'paper-conference').
		  ('dataset' -> 'dataset').
		  ('electronic' -> 'webpage').
		  ('inbook' -> 'chapter').
		  ('incollection' -> 'chapter').
		  ('inproceedings' -> 'paper-conference').
		  ('inreference' -> 'entry-encyclopedia').
		  ('manual' -> 'book').
		  ('mastersthesis' -> 'thesis').
		  ('mvbook' -> 'book').
		  ('online' -> 'webpage').
		  ('patent' -> 'patent').
		  ('phdthesis' -> 'thesis').
		  ('proceedings' -> 'book').
		  ('report' -> 'report').
		  ('software' -> 'software').
		  ('techreport' -> 'report').
		  ('thesis' -> 'thesis').
		  ('unpublished' -> 'manuscript').
		  ('www' -> 'webpage') } asDictionary
]

{ #category : 'data' }
CSLBibTeXReader class >> variables [
	"The fields that hold a text, with their variables. When two fields have the same variable, the first one here wins."

	^ #( 'journaltitle' 'container-title' 'journal' 'container-title' 'booktitle' 'container-title' 'maintitle' 'container-title'
	     'shorttitle' 'title-short' 'shortjournal' 'container-title-short' 'series' 'collection-title' 'eventtitle' 'event-title'
	     'venue' 'event-place' 'volume' 'volume' 'volumes' 'number-of-volumes' 'issue' 'issue' 'edition' 'edition' 'chapter'
	     'chapter-number' 'pages' 'page' 'pagetotal' 'number-of-pages' 'publisher' 'publisher' 'school' 'publisher' 'institution'
	     'publisher' 'organization' 'publisher' 'location' 'publisher-place' 'address' 'publisher-place' 'version' 'version'
	     'type' 'genre' 'howpublished' 'medium' 'language' 'language' 'langid' 'language' 'note' 'note' 'abstract' 'abstract'
	     'keywords' 'keyword' 'annote' 'annote' 'annotation' 'annote' )
]

{ #category : 'private' }
CSLBibTeXReader >> at: aVariable put: aValue [

	aValue ifNotNil: [ result at: aVariable ifAbsentPut: [ aValue ] ]
]

{ #category : 'private' }
CSLBibTeXReader >> datesWith: aMonth in: aYear [
	"Answer the texts that can be the date: in one month, or from one month to another one."

	| months |
	months := (aMonth copyReplaceAll: CSLCharacters enDash asString with: '/') splitOn: [ :each | '/-' includes: each ].
	months := months reject: [ :each | each trimBoth isEmpty ].
	^ {
		  (' ' join: {
				   aMonth.
				   aYear }) trimBoth.
		  ('/' join: (months collect: [ :each |
					    ' ' join: {
							    each trimBoth.
							    aYear } ])) }
]

{ #category : 'reading' }
CSLBibTeXReader >> dictionaryFrom: aCZEntry [
	"Answer the entry in the CSL-JSON form."

	entry := aCZEntry.
	result := Dictionary new.
	result
		at: 'id' put: aCZEntry key asString;
		at: 'type' put: (self class types at: self entryType ifAbsent: [ 'document' ]).
	self readTitle.
	self class variables pairsDo: [ :field :variable | self at: variable put: (self textOf: field) ].
	self class literalVariables pairsDo: [ :field :variable | self at: variable put: (self literalOf: field) ].
	self class roles pairsDo: [ :field :variable |
		self at: variable put: ((self sourceOf: field) ifNotNil: [ :source | CSLBibTeXNames read: source ]) ].
	self readNumber.
	self readGenre.
	self at: 'issued' put: self issued.
	self at: 'accessed' put: ((self literalOf: 'urldate') ifNotNil: [ :text | { ('raw' -> text) } asDictionary ]).
	^ result
]

{ #category : 'private' }
CSLBibTeXReader >> entryType [

	^ entry type asString asLowercase
]

{ #category : 'private' }
CSLBibTeXReader >> issued [
	"The month is a name, a number, two names such as 'May--June', or a text with a day such as '5 May'. When it is something else, the year alone is the date, so that the reference is still cited and sorted by its year."

	| year month |
	(self literalOf: 'date') ifNotNil: [ :text | ^ { ('raw' -> text) } asDictionary ].
	year := (self textOf: 'year') ifNil: [ ^ nil ].
	month := (self textOf: 'month') ifNil: [ '' ].
	(month isNotEmpty and: [ month isAllDigits ]) ifTrue: [ month := CSLDateParser monthNames at: month asInteger ifAbsent: [ '' ] ].
	^ { ('raw' -> ((self datesWith: month in: year) detect: [ :each | (CSLDate fromString: each) isLiteral not ] ifNone: [ year ])) }
		  asDictionary
]

{ #category : 'private' }
CSLBibTeXReader >> literalOf: aField [
	"An address often has the backslashes that LaTeX wants before some characters."

	^ (self sourceOf: aField) ifNotNil: [ :source | source reject: [ :each | '{}\' includes: each ] ]
]

{ #category : 'private' }
CSLBibTeXReader >> readGenre [
	"The type of a thesis says which one it is."

	self entryType = 'phdthesis' ifTrue: [ self at: 'genre' put: 'PhD thesis' ].
	self entryType = 'mastersthesis' ifTrue: [ self at: 'genre' put: 'Master''s thesis' ]
]

{ #category : 'private' }
CSLBibTeXReader >> readNumber [
	"The number of an article is its issue, the number of a book is its place in the series."

	| type |
	type := result at: 'type'.
	self
		at: (type = 'article-journal'
				 ifTrue: [ 'issue' ]
				 ifFalse: [
						 (#( 'book' 'chapter' 'paper-conference' ) includes: type)
							 ifTrue: [ 'collection-number' ]
							 ifFalse: [ 'number' ] ])
		put: (self textOf: 'number')
]

{ #category : 'private' }
CSLBibTeXReader >> readTitle [

	| titles |
	titles := #( 'title' 'subtitle' ) collect: [ :each | self sourceOf: each ] thenReject: #isNil.
	titles ifNotEmpty: [ self at: 'title' put: (': ' join: (titles collect: [ :each | CSLLaTeXReader readTitle: each ])) ]
]

{ #category : 'private' }
CSLBibTeXReader >> sourceOf: aField [
	"Answer the text of the field as the file has it, or nil."

	| source |
	source := CSLBibTeXValue sourceOf: (entry at: aField asSymbol ifAbsent: [ ^ nil ]).
	^ source trimBoth ifEmpty: [ nil ]
]

{ #category : 'private' }
CSLBibTeXReader >> textOf: aField [

	^ (self sourceOf: aField) ifNotNil: [ :source | CSLLaTeXReader read: source ]
]
