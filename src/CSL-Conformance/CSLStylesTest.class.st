"
I read every independent style of the styles repository, and write one book and one article with each.
I need the variable CSL_DATA of the environment, see CSLData.
"
Class {
	#name : 'CSLStylesTest',
	#superclass : 'TestCase',
	#instVars : [
		'data'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'tests' }
CSLStylesTest >> bookWithDates: aString [
	"Answer a book as a JSON parser makes it, in which every date is only the text."

	| book |
	book := {
		        ('id' -> aString).
		        ('type' -> 'book').
		        ('title' -> 'A Book to Come').
		        ('author' -> { { ('family' -> 'Brooks') } asDictionary }) } asDictionary.
	CSLVocabulary dateVariables do: [ :each | book at: each put: { ('literal' -> aString) } asDictionary ].
	^ book
]

{ #category : 'accessing' }
CSLStylesTest >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'data' }
CSLStylesTest >> references [

	^ CSLReferenceReader new readAll: (STONJSON fromString: '[
	{"id": "book", "type": "book", "title": "The mythical man-month: Essays on software engineering",
	 "author": [{"family": "Brooks", "given": "Frederick P.", "suffix": "Jr."}], "issued": {"date-parts": [[1975]]},
	 "publisher": "Addison-Wesley", "publisher-place": "Reading, MA", "ISBN": "0-201-00650-2", "number-of-pages": "195", "language": "en"},
	{"id": "article", "type": "article-journal", "title": "Molecular structure of nucleic acids", "container-title": "Nature",
	 "container-title-short": "Nature", "author": [{"family": "Watson", "given": "J. D."}, {"family": "Crick", "given": "F. H. C."}],
	 "issued": {"date-parts": [[1953, 4, 25]]}, "volume": 171, "issue": "4356", "page": "737-738", "DOI": "10.1038/171737a0", "language": "en"} ]')
]

{ #category : 'running' }
CSLStylesTest >> setUp [

	super setUp.
	data := CSLData fromEnvironment.
	data ifNil: [ self skip: 'the variable CSL_DATA is not set' ]
]

{ #category : 'tests' }
CSLStylesTest >> testEveryStyleSortsDatesThatAreOnlyAText [
	"Many styles sort by a date or compare the years, so a book without a year is written between two others."

	| library references texts |
	library := data library.
	texts := CSLReferenceReader new readAll: (#( 'forthcoming' 'in press' ) collect: [ :text | self bookWithDates: text ]).
	references := self references , texts.
	data styleNames do: [ :each |
			| style document |
			style := library styleNamed: each.
			document := CSLDocument style: style locale: (library localeFor: style defaultLanguage).
			document addReferences: references.
			document add: (CSLCitation ids: (references collect: [ :reference | reference id ])).
			self assert: document citationTexts size equals: 1.
			style bibliography ifNotNil: [
					self assert: document entries size equals: references size.
					document bibliographyEntries ] ]
]

{ #category : 'tests' }
CSLStylesTest >> testEveryStyleWritesABookAndAnArticle [
	"Two styles write less, and are right. One cites only documents of an archive. The other one has a form for what is a book, a thesis and a report at once, so it has none for a book."

	| library references names short |
	library := data library.
	references := self references.
	names := data styleNames.
	self assert: names size equals: 2873.
	short := names reject: [ :each |
			         | style document citation |
			         style := library styleNamed: each.
			         document := CSLDocument style: style locale: (library localeFor: style defaultLanguage).
			         document addReferences: references.
			         citation := document add: (CSLCitation ids: #( 'book' 'article' )).
			         (document textOf: citation) isNotEmpty and: [ style bibliography isNil or: [ document bibliographyEntries size = 2 ] ] ].
	self assertCollection: short hasSameElements: #( 'national-archives-of-australia' 'wikipedia-fr-templates' )
]
