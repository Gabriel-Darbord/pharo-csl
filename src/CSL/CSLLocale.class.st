"
I hold what a language needs to write references: terms, forms of dates, ordinal numbers, and whether a comma goes inside a closing quotation mark. A file of the CSL locales makes one of me, and each cs:locale element of a style another one. A document uses one that is merged from all that fit its language: the later ones win.

	(CSLLocaleReader read: aText) term: 'page' form: 'short' plural: true. "">>> 'pp.'""
"
Class {
	#name : 'CSLLocale',
	#superclass : 'Object',
	#instVars : [
		'language',
		'terms',
		'dates',
		'punctuationInQuote',
		'limitDayOrdinalsToDay1'
	],
	#category : 'CSL-Locales',
	#package : 'CSL',
	#tag : 'Locales'
}

{ #category : 'accessing' }
CSLLocale >> addDate: aDateElement [

	dates at: aDateElement form put: aDateElement
]

{ #category : 'accessing' }
CSLLocale >> addTerm: aTerm [

	terms at: (self keyOf: aTerm name form: aTerm form gender: aTerm genderForm) put: aTerm
]

{ #category : 'accessing' }
CSLLocale >> dateWithForm: aString [
	"Answer the form of a date, 'text' or 'numeric', or nil."

	^ dates at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLLocale >> dates [

	^ dates
]

{ #category : 'merging' }
CSLLocale >> definedLimitDayOrdinalsToDay1 [

	^ limitDayOrdinalsToDay1
]

{ #category : 'merging' }
CSLLocale >> definedPunctuationInQuote [

	^ punctuationInQuote
]

{ #category : 'terms' }
CSLLocale >> genderOf: aName [

	^ (self termNamed: aName form: 'long') ifNotNil: [ :term | term gender ]
]

{ #category : 'initialization' }
CSLLocale >> initialize [

	super initialize.
	terms := Dictionary new.
	dates := Dictionary new
]

{ #category : 'testing' }
CSLLocale >> isForLanguage: aString [
	"Whether I hold for the language: for all of them, for 'fr' when it is 'fr-CA', or for exactly this one."

	^ language isNil or: [ language = aString or: [ language = (aString copyUpTo: $-) ] ]
]

{ #category : 'private' }
CSLLocale >> keyOf: aName form: aForm gender: aGender [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: aName;
				  nextPut: $|;
				  nextPutAll: (aForm ifNil: [ 'long' ]).
			  aGender ifNotNil: [
					  stream
						  nextPut: $|;
						  nextPutAll: aGender ] ]
]

{ #category : 'accessing' }
CSLLocale >> language [
	"Answer the language tag, such as 'fr-CA', or nil when I hold for every language."

	^ language
]

{ #category : 'accessing' }
CSLLocale >> language: aString [

	language := aString
]

{ #category : 'accessing' }
CSLLocale >> limitDayOrdinalsToDay1 [

	^ limitDayOrdinalsToDay1 ifNil: [ false ]
]

{ #category : 'accessing' }
CSLLocale >> limitDayOrdinalsToDay1: aBoolean [

	limitDayOrdinalsToDay1 := aBoolean
]

{ #category : 'ordinals' }
CSLLocale >> longOrdinal: anInteger gender: aGender [
	"Answer the word for the ordinal, such as 'third', or nil after 'tenth'."

	^ (anInteger between: 1 and: 10) ifTrue: [
		  (self termNamed: 'long-ordinal-' , (anInteger printPaddedWith: $0 to: 2) gender: aGender) ifNotNil: [ :term | term single ] ]
]

{ #category : 'merging' }
CSLLocale >> merge: aLocale [
	"Take over everything that the other locale defines. Ordinals belong together: when it has any, all of mine go."

	(aLocale terms anySatisfy: #isOrdinal) ifTrue: [ terms := terms reject: #isOrdinal ].
	terms addAll: aLocale terms.
	dates addAll: aLocale dates.
	aLocale definedPunctuationInQuote ifNotNil: [ :value | punctuationInQuote := value ].
	aLocale definedLimitDayOrdinalsToDay1 ifNotNil: [ :value | limitDayOrdinalsToDay1 := value ]
]

{ #category : 'ordinals' }
CSLLocale >> ordinal: anInteger gender: aGender [
	"Answer the ending that makes an ordinal of the number, such as 'th'."

	| digits |
	digits := anInteger printPaddedWith: $0 to: 2.
	^ (self
		   ordinalNamed: 'ordinal-' , (digits last: 2)
		   for: anInteger
		   digits: 2
		   gender: aGender) ifNil: [
			  (self
				   ordinalNamed: 'ordinal-0' , (digits last: 1)
				   for: anInteger
				   digits: 1
				   gender: aGender) ifNil: [ (self termNamed: 'ordinal' gender: aGender) ifNil: [ '' ] ifNotNil: [ :term | term single ] ] ]
]

{ #category : 'ordinals' }
CSLLocale >> ordinalNamed: aName for: anInteger digits: aCount gender: aGender [

	^ (self termNamed: aName gender: aGender) ifNotNil: [ :term |
		  (term matchesNumber: anInteger digits: aCount) ifTrue: [ term single ] ]
]

{ #category : 'copying' }
CSLLocale >> postCopy [

	super postCopy.
	terms := terms copy.
	dates := dates copy
]

{ #category : 'printing' }
CSLLocale >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: language;
		<< ')'
]

{ #category : 'accessing' }
CSLLocale >> punctuationInQuote [
	"Whether a full stop or a comma after a closing quotation mark moves inside."

	^ punctuationInQuote ifNil: [ false ]
]

{ #category : 'accessing' }
CSLLocale >> punctuationInQuote: aBoolean [

	punctuationInQuote := aBoolean
]

{ #category : 'terms' }
CSLLocale >> term: aName [

	^ self term: aName form: 'long' plural: false
]

{ #category : 'terms' }
CSLLocale >> term: aName form: aForm plural: aBoolean [
	"Answer the text of the term, which is empty when the term is not known."

	^ (self termNamed: aName form: aForm) ifNil: [ '' ] ifNotNil: [ :term | term textWhenPlural: aBoolean ]
]

{ #category : 'terms' }
CSLLocale >> termNamed: aName form: aForm [
	"Answer the term in the form, or in the closest form that exists: verb-short falls back to verb, symbol to short, and all of them to long. Answer nil when there is none."

	| form |
	form := aForm ifNil: [ 'long' ].
	[ true ] whileTrue: [
			terms at: (self keyOf: aName form: form gender: nil) ifPresent: [ :term | ^ term ].
			form = 'long' ifTrue: [ ^ nil ].
			form := form = 'verb-short'
				        ifTrue: [ 'verb' ]
				        ifFalse: [
						        form = 'symbol'
							        ifTrue: [ 'short' ]
							        ifFalse: [ 'long' ] ] ]
]

{ #category : 'ordinals' }
CSLLocale >> termNamed: aName gender: aGender [

	aGender ifNotNil: [ terms at: (self keyOf: aName form: 'long' gender: aGender) ifPresent: [ :term | ^ term ] ].
	^ terms at: (self keyOf: aName form: 'long' gender: nil) ifAbsent: [ nil ]
]

{ #category : 'terms' }
CSLLocale >> termNamed: aName symbolIfNone: aString [
	"Answer the symbol of the term, and the string when the term has no symbol of its own."

	^ terms at: (self keyOf: aName form: 'symbol' gender: nil) ifPresent: [ :term | term single ] ifAbsent: [ aString ]
]

{ #category : 'accessing' }
CSLLocale >> terms [

	^ terms
]
