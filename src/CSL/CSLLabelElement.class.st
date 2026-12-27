"
I am the element <label>, which writes the term of a number variable in the singular or the plural, such as ""p."" or ""pp."". Inside <names> I write the term of the role, such as ""eds."".
"
Class {
	#name : 'CSLLabelElement',
	#superclass : 'CSLElement',
	#instVars : [
		'variable',
		'form',
		'plural'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLLabelElement class >> nameRules [
	"What a label inside <names> may have."

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self periodRules.
			  self textCaseRules.
			  {
				  ('form' -> self termForms).
				  ('plural' -> #( 'always' 'never' 'contextual' )) } asDictionary }
]

{ #category : 'rules' }
CSLLabelElement class >> requiredAttributes [

	^ #( 'variable' )
]

{ #category : 'rules' }
CSLLabelElement class >> rules [

	^ self nameRules
		  at: 'variable' put: CSLVocabulary numberVariables;
		  at: 'form' put: #( 'long' 'short' 'symbol' );
		  yourself
]

{ #category : 'writing' }
CSLLabelElement >> contentIn: aContext [
	"A label describes a variable, but does not count as a call of it when a group looks whether its variables are empty."

	| value |
	value := aContext valueOf: variable.
	(value isString and: [ value isNotEmpty ]) ifFalse: [ ^ nil ].
	(variable = 'locator' and: [ aContext cite hasLabelInLocator ]) ifTrue: [ ^ nil ].
	^ CSLOutputText string: (aContext locale
			   term: (variable = 'locator'
					    ifTrue: [ aContext cite label ]
					    ifFalse: [ variable ])
			   form: form
			   plural: (self isPlural: [ self isPluralNumber: (CSLNumber fromString: value) ]))
]

{ #category : 'private' }
CSLLabelElement >> isPlural: aBlock [

	plural = 'contextual' ifTrue: [ ^ aBlock value ].
	^ plural = 'always'
]

{ #category : 'private' }
CSLLabelElement >> isPluralNumber: aNumber [
	"The number of pages or volumes counts things. Another number is the name of one thing."

	(#( 'number-of-pages' 'number-of-volumes' ) includes: variable) ifTrue: [
		^ aNumber integerValue isNil or: [ aNumber integerValue > 1 ] ].
	^ aNumber isPlural
]

{ #category : 'writing' }
CSLLabelElement >> outputForRole: aVariable count: anInteger in: aContext [
	"Answer the term for the persons of a name variable."

	^ self
		  wrap: (CSLOutputText string: (aContext locale term: aVariable form: form plural: (self isPlural: [ anInteger > 1 ])))
		  in: aContext
]

{ #category : 'reading' }
CSLLabelElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	variable := anXMLElement attributeAt: 'variable'.
	form := anXMLElement attributeAt: 'form'.
	plural := anXMLElement attributeAt: 'plural' ifAbsent: [ 'contextual' ]
]
