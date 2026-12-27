"
I am a text that cites references: I write its citations and its bibliography in one style. I look at all citations together, because a letter after a year, a number or ""ibid."" depends on the other ones.

	document := CSLDocument style: (CSLLibrary default styleNamed: 'apa').
	document addReferences: (CSLReferenceReader new readAllFrom: 'references.json' asFileReference).
	citation := document cite: 'doe2024'.
	document textOf: citation.
	document bibliography

I write plain text until I get another format, such as CSLHTMLFormat new.

A new citation can change the ones that are there. This answers the citations with another text than before:

	document citationsChangedBy: [ document cite: 'doe2024b' ]
"
Class {
	#name : 'CSLDocument',
	#superclass : 'Object',
	#instVars : [
		'style',
		'locale',
		'format',
		'isLinking',
		'references',
		'citations',
		'uncitedIds',
		'entries',
		'sortedCites',
		'texts',
		'entriesById'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLDocument class >> style: aStyle [
	"Answer a document in the language of the style."

	^ self style: aStyle language: aStyle defaultLanguage
]

{ #category : 'instance creation' }
CSLDocument class >> style: aStyle language: aString [
	"Answer a document in a language such as 'fr-FR'."

	^ self style: aStyle locale: (CSLLibrary default localeFor: aString)
]

{ #category : 'instance creation' }
CSLDocument class >> style: aStyle locale: aLocale [
	"What the style says about the language wins over the locale."

	^ self new
		  setStyle: aStyle locale: (aStyle localeFrom: aLocale);
		  yourself
]

{ #category : 'citations' }
CSLDocument >> add: aCitation [

	^ self add: aCitation at: citations size + 1
]

{ #category : 'citations' }
CSLDocument >> add: aCitation at: anInteger [
	"The integer is the place among the citations."

	aCitation cites do: [ :each | self referenceAt: each id ].
	citations add: aCitation beforeIndex: anInteger.
	self reset.
	^ aCitation
]

{ #category : 'references' }
CSLDocument >> addReferences: aCollection [
	"The references are at hand for the citations. Only the ones that are cited, or that cite nothing but are included, stand in the bibliography."

	aCollection do: [ :each | references at: each id put: each ].
	self reset
]

{ #category : 'writing' }
CSLDocument >> bibliography [

	^ format bibliography: self bibliographyEntries layout: style bibliography
]

{ #category : 'contexts' }
CSLDocument >> bibliographyContextFor: anEntry [

	^ self newContextIn: style bibliography for: anEntry
]

{ #category : 'writing' }
CSLDocument >> bibliographyEntries [
	"Answer the text of each entry, without what a format puts around all of them. A style without a bibliography has none."

	| result |
	self layOut.
	result := OrderedCollection new.
	style bibliography ifNil: [ ^ result ].
	entries
		with: (CSLBibliographyWriter outputsIn: self)
		do: [ :entry :output | output ifNotNil: [ result add: (format entry: (self write: output) id: entry id) ] ].
	^ result
]

{ #category : 'citations' }
CSLDocument >> change: aCitation by: aBlock [
	"Change a citation that is already mine, for example its cites."

	aBlock value: aCitation.
	aCitation cites do: [ :each | self referenceAt: each id ].
	self reset
]

{ #category : 'contexts' }
CSLDocument >> citationContextFor: anEntry cite: aCite [

	^ (self newContextIn: style citation for: anEntry)
		  cite: aCite;
		  yourself
]

{ #category : 'writing' }
CSLDocument >> citationTexts [

	^ citations collect: [ :each | self textOf: each ] as: Array
]

{ #category : 'accessing' }
CSLDocument >> citations [

	^ citations copy
]

{ #category : 'citations' }
CSLDocument >> citationsChangedBy: aBlock [
	"Evaluate the block, which adds, moves or removes citations. Answer the other citations whose text is not what it was, in the order of the document."

	| before |
	before := IdentityDictionary new.
	citations do: [ :each | before at: each put: (self textOf: each) ].
	aBlock value.
	^ citations select: [ :each |
		  (before at: each ifAbsent: [ nil ]) ifNil: [ false ] ifNotNil: [ :text | text ~= (self textOf: each) ] ]
]

{ #category : 'citations' }
CSLDocument >> cite: aString [
	"Add a citation of one reference at the end and answer it."

	^ self add: (CSLCitation id: aString)
]

{ #category : 'entries' }
CSLDocument >> citesOf: aCitation [
	"Answer the cites in the order in which they are written."

	^ sortedCites at: aCitation
]

{ #category : 'entries' }
CSLDocument >> entries [
	"Answer the entries of the bibliography in their order."

	self layOut.
	^ entries
]

{ #category : 'entries' }
CSLDocument >> entryAt: aString [

	^ entriesById at: aString
]

{ #category : 'laying out' }
CSLDocument >> findEntries [

	entriesById := OrderedDictionary new.
	self findIds do: [ :each | entriesById at: each ifAbsentPut: [ CSLEntry reference: (self referenceAt: each) ] ].
	entries := entriesById values.
	self numberEntries
]

{ #category : 'laying out' }
CSLDocument >> findIds [
	"The cited references come first, in the order of their first citation."

	^ (citations flatCollect: [ :citation | citation cites collect: [ :each | each id ] ]) , uncitedIds
]

{ #category : 'accessing' }
CSLDocument >> format [

	^ format
]

{ #category : 'accessing' }
CSLDocument >> format: aFormat [
	"The object that turns decorations and links into text, such as a CSLHTMLFormat."

	format := aFormat.
	texts removeAll
]

{ #category : 'references' }
CSLDocument >> include: someIds [
	"Put references into the bibliography that no citation names. They come after the cited ones where the style does not sort."

	someIds do: [ :each | uncitedIds add: (self referenceAt: each) id ].
	self reset
]

{ #category : 'references' }
CSLDocument >> includeAll [

	self include: references keys asArray sort
]

{ #category : 'initialization' }
CSLDocument >> initialize [

	super initialize.
	format := CSLPlainTextFormat new.
	isLinking := true.
	references := Dictionary new.
	citations := OrderedCollection new.
	uncitedIds := OrderedCollection new.
	texts := IdentityDictionary new
]

{ #category : 'accessing' }
CSLDocument >> isLinking: aBoolean [
	"Whether a DOI, a URL and other identifiers become links in the bibliography and in the notes. They do by default."

	isLinking := aBoolean.
	texts removeAll
]

{ #category : 'laying out' }
CSLDocument >> layOut [
	"Bring the entries and cites up to date after a change."

	entries ifNotNil: [ ^ self ].
	self findEntries.
	self sortEntries.
	self sortCites.
	self placeCites.
	CSLDisambiguator disambiguate: entries style: style locale: locale
]

{ #category : 'accessing' }
CSLDocument >> locale [

	^ locale
]

{ #category : 'citations' }
CSLDocument >> move: aCitation to: anInteger [
	"The integer is the place that the citation has afterwards. A place that does not exist changes nothing."

	(anInteger between: 1 and: citations size) ifFalse: [ ^ SubscriptOutOfBounds signalFor: anInteger ].
	self remove: aCitation.
	^ self add: aCitation at: anInteger
]

{ #category : 'contexts' }
CSLDocument >> newCitationContext [
	"Answer a context for what stands around all cites."

	^ CSLContext style: style locale: locale
]

{ #category : 'contexts' }
CSLDocument >> newContextIn: anArea for: anEntry [

	^ (CSLContext style: style locale: locale)
		  area: anArea;
		  entry: anEntry;
		  isLinking: isLinking;
		  yourself
]

{ #category : 'laying out' }
CSLDocument >> numberEntries [

	entries withIndexDo: [ :each :index | each number: index ]
]

{ #category : 'laying out' }
CSLDocument >> placeCites [
	"A citation without a number of its own stands in the next note, or in the text when the style writes no notes."

	| finder last |
	finder := CSLPositionFinder distance:
		          ((style citation attributeAt: 'near-note-distance') ifNil: [ 5 ] ifNotNil: [ :each | each asInteger ]).
	last := 0.
	citations do: [ :each |
			| number |
			number := each noteNumber ifNil: [
					          style isNoteStyle
						          ifTrue: [ last + 1 ]
						          ifFalse: [ 0 ] ].
			finder place: (self citesOf: each) inNote: number.
			last := last max: number ]
]

{ #category : 'references' }
CSLDocument >> referenceAt: aString [

	^ references at: aString ifAbsent: [ CSLError signalProblem: ('No reference has the id "{1}"' format: { aString }) ]
]

{ #category : 'citations' }
CSLDocument >> remove: aCitation [

	citations remove: aCitation.
	self reset.
	^ aCitation
]

{ #category : 'laying out' }
CSLDocument >> reset [

	entries := nil.
	texts removeAll
]

{ #category : 'initialization' }
CSLDocument >> setStyle: aStyle locale: aLocale [

	style := aStyle.
	locale := aLocale
]

{ #category : 'laying out' }
CSLDocument >> sortCites [

	| sorter |
	sorter := CSLSorter keys: style citation sortKeys language: locale language.
	sortedCites := IdentityDictionary new.
	citations do: [ :each |
		sortedCites
			at: each
			put: (sorter sort: each cites with: [ :cite | self citationContextFor: (self entryAt: cite id) cite: cite ]) ]
]

{ #category : 'laying out' }
CSLDocument >> sortEntries [

	style bibliography ifNil: [ ^ self ].
	entries := (CSLSorter keys: style bibliography sortKeys language: locale language)
		           sort: entries
		           with: [ :each | self bibliographyContextFor: each ].
	self numberEntries
]

{ #category : 'accessing' }
CSLDocument >> style [

	^ style
]

{ #category : 'writing' }
CSLDocument >> textOf: aCitation [

	self layOut.
	^ texts at: aCitation ifAbsentPut: [ self write: (CSLCitationWriter outputOf: aCitation in: self) ]
]

{ #category : 'writing' }
CSLDocument >> write: anOutput [

	^ anOutput ifNil: [ '' ] ifNotNil: [ CSLOutputWriter write: anOutput locale: locale format: format ]
]
