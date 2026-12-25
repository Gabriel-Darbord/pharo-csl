"
I read the terms, the forms of dates and the options of a language, from a locale file or from the <locale> of a style.

	CSLLocaleReader read: '<locale xml:lang=""en""><terms><term name=""and"">and</term></terms></locale>'
"
Class {
	#name : 'CSLLocaleReader',
	#superclass : 'CSLElementReader',
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'reading' }
CSLLocaleReader class >> read: aString [
	"Answer the locale that the XML text describes."

	^ self new readLocale: (CSLXMLReader read: aString)
]

{ #category : 'private' }
CSLLocaleReader >> readChild: anXMLElement into: aLocale [

	anXMLElement name = 'info' ifTrue: [ ^ self ].
	anXMLElement name = 'style-options' ifTrue: [ ^ self readOptions: anXMLElement into: aLocale ].
	anXMLElement name = 'date' ifTrue: [
			anXMLElement requiredAttributeAt: 'form'.
			^ aLocale addDate: (self readElement: anXMLElement ofClass: CSLDateElement rules: CSLDateElement localeRules) ].
	anXMLElement name = 'terms' ifTrue: [ ^ anXMLElement elements do: [ :each | self readTerm: each into: aLocale ] ].
	self signalUnexpected: anXMLElement in: 'locale'
]

{ #category : 'reading' }
CSLLocaleReader >> readLocale: anXMLElement [

	| locale |
	anXMLElement name = 'locale' ifFalse: [ anXMLElement signalProblem: '<locale> was expected' ].
	locale := CSLLocale new language: (anXMLElement attributeAt: 'xml:lang').
	anXMLElement elements do: [ :each | self readChild: each into: locale ].
	^ locale
]

{ #category : 'private' }
CSLLocaleReader >> readOptions: anXMLElement into: aLocale [

	self check: anXMLElement with: {
			('limit-day-ordinals-to-day-1' -> #boolean).
			('punctuation-in-quote' -> #boolean) } asDictionary.
	(anXMLElement attributeAt: 'limit-day-ordinals-to-day-1') ifNotNil: [ :value | aLocale limitDayOrdinalsToDay1: value = 'true' ].
	(anXMLElement attributeAt: 'punctuation-in-quote') ifNotNil: [ :value | aLocale punctuationInQuote: value = 'true' ]
]

{ #category : 'private' }
CSLLocaleReader >> readTerm: anXMLElement into: aLocale [

	| single multiple |
	anXMLElement name = 'term' ifFalse: [ ^ self signalUnexpected: anXMLElement in: 'terms' ].
	self check: anXMLElement with: (rules at: #term ifAbsentPut: [ self termRules ]).
	single := anXMLElement elementNamed: 'single'.
	multiple := anXMLElement elementNamed: 'multiple'.
	aLocale addTerm: (CSLTerm new
			 name: (anXMLElement requiredAttributeAt: 'name');
			 form: (anXMLElement attributeAt: 'form');
			 gender: (anXMLElement attributeAt: 'gender');
			 genderForm: (anXMLElement attributeAt: 'gender-form');
			 match: (anXMLElement attributeAt: 'match');
			 single: (self textOf: (single ifNil: [ anXMLElement ]));
			 multiple: (multiple ifNotNil: [ self textOf: multiple ]);
			 yourself)
]

{ #category : 'private' }
CSLLocaleReader >> termRules [

	^ {
		  ('name' -> #text).
		  ('form' -> CSLElement termForms).
		  ('gender' -> #( 'masculine' 'feminine' 'neuter' )).
		  ('gender-form' -> #( 'masculine' 'feminine' )).
		  ('match' -> #( 'last-digit' 'last-two-digits' 'whole-number' )) } asDictionary
]

{ #category : 'private' }
CSLLocaleReader >> textOf: anXMLElement [
	"Spaces at the edges of a term count, but a term with nothing except new lines and spaces is empty."

	| text |
	text := anXMLElement text.
	^ ((text includes: Character lf) and: [ text trimBoth isEmpty ])
		  ifTrue: [ '' ]
		  ifFalse: [ text ]
]
