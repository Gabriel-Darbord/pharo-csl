"
I am a CSL style: the citation, the bibliography, the macros that they share, and the terms that the style changes in some languages. A dependent style has nothing of this, only the id of the style that it follows, its parent, and perhaps another language.

	style := CSLStyle fromString: aText.
	style title. "">>> 'American Psychological Association 7th edition'""
	style isDependent. "">>> false""
"
Class {
	#name : 'CSLStyle',
	#superclass : 'Object',
	#instVars : [
		'id',
		'title',
		'parentId',
		'licence',
		'attributes',
		'locales',
		'macros',
		'citation',
		'bibliography'
	],
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'instance creation' }
CSLStyle class >> fromString: aString [
	"Read a style from its XML text."

	^ CSLStyleReader read: aString
]

{ #category : 'accessing' }
CSLStyle >> addLocale: aLocale [

	locales add: aLocale
]

{ #category : 'accessing' }
CSLStyle >> areas [

	^ {
		  citation.
		  bibliography } copyWithout: nil
]

{ #category : 'accessing' }
CSLStyle >> attributes: aDictionary [

	attributes := aDictionary
]

{ #category : 'accessing' }
CSLStyle >> bibliography [
	"Answer how the list of references is written, or nil: many styles with notes have no such list."

	^ bibliography
]

{ #category : 'accessing' }
CSLStyle >> bibliography: anArea [

	bibliography := anArea
]

{ #category : 'accessing' }
CSLStyle >> citation [

	^ citation
]

{ #category : 'accessing' }
CSLStyle >> citation: anArea [

	citation := anArea
]

{ #category : 'accessing' }
CSLStyle >> citationUseFirst [
	"Answer how many names a cite shows of a long list."

	^ (CSLNameOptions withAll: {
			   self nameAttributes.
			   citation nameAttributes }) useFirst ifNil: [ 1 ]
]

{ #category : 'accessing' }
CSLStyle >> defaultLanguage [

	^ attributes at: 'default-locale' ifAbsent: [ 'en-US' ]
]

{ #category : 'accessing' }
CSLStyle >> demotion [
	"Answer 'never', 'sort-only' or 'display-and-sort': where a particle such as van stands after the family name."

	^ attributes at: 'demote-non-dropping-particle' ifAbsent: [ 'display-and-sort' ]
]

{ #category : 'testing' }
CSLStyle >> hasDefaultLanguage [

	^ attributes includesKey: 'default-locale'
]

{ #category : 'accessing' }
CSLStyle >> id [

	^ id
]

{ #category : 'accessing' }
CSLStyle >> id: aString [

	id := aString
]

{ #category : 'initialization' }
CSLStyle >> initialize [

	super initialize.
	attributes := Dictionary new.
	locales := OrderedCollection new.
	macros := Dictionary new
]

{ #category : 'testing' }
CSLStyle >> isDependent [
	"Whether I only point to another style."

	^ parentId isNotNil and: [ citation isNil ]
]

{ #category : 'testing' }
CSLStyle >> isNoteStyle [

	^ (attributes at: 'class' ifAbsent: [ nil ]) = 'note'
]

{ #category : 'testing' }
CSLStyle >> keepsHyphenOfInitials [

	^ (attributes at: 'initialize-with-hyphen' ifAbsent: [ 'true' ]) = 'true'
]

{ #category : 'accessing' }
CSLStyle >> licence [
	"Answer the address of the licence of the style, or nil."

	^ licence
]

{ #category : 'accessing' }
CSLStyle >> licence: aString [

	licence := aString
]

{ #category : 'accessing' }
CSLStyle >> localeFrom: aLocale [
	"Answer the locale with what I change in it. What I say for one dialect wins over what I say for the language, and this over what I say for all languages."

	| locale |
	locale := aLocale copy.
	(locales select: [ :each | each isForLanguage: (locale language ifNil: [ 'en-US' ]) ] thenCollect: [ :each | each ])
		sort: [ :a :b | (a language ifNil: [ '' ]) size <= (b language ifNil: [ '' ]) size ];
		do: [ :each | locale merge: each ].
	^ locale
]

{ #category : 'accessing' }
CSLStyle >> locales [

	^ locales
]

{ #category : 'accessing' }
CSLStyle >> macros [

	^ macros
]

{ #category : 'accessing' }
CSLStyle >> macros: aDictionary [

	macros := aDictionary
]

{ #category : 'accessing' }
CSLStyle >> nameAttributes [

	^ attributes
]

{ #category : 'accessing' }
CSLStyle >> pageRangeFormat [

	^ attributes at: 'page-range-format' ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLStyle >> parentId [
	"Answer the id of the style that a dependent style follows, or nil."

	^ parentId
]

{ #category : 'accessing' }
CSLStyle >> parentId: aString [

	parentId := aString
]

{ #category : 'testing' }
CSLStyle >> placesYearSuffix [
	"Whether the citation or the bibliography writes the year letter by itself. The other one shows no letter then, unless it writes it too."

	^ citation placesYearSuffix or: [ bibliography isNotNil and: [ bibliography placesYearSuffix ] ]
]

{ #category : 'printing' }
CSLStyle >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: title;
		<< ')'
]

{ #category : 'accessing' }
CSLStyle >> title [

	^ title
]

{ #category : 'accessing' }
CSLStyle >> title: aString [

	title := aString
]

{ #category : 'copying' }
CSLStyle >> withLanguageOf: aStyle [
	"Answer me as the dependent style wants me: with its names, and with its language when it has one."

	| style |
	style := self copy.
	aStyle hasDefaultLanguage ifTrue: [
			style attributes: (attributes copy
					 at: 'default-locale' put: aStyle defaultLanguage;
					 yourself) ].
	^ style
		  id: aStyle id;
		  title: aStyle title;
		  parentId: id;
		  yourself
]
