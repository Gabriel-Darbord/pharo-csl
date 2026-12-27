"
I am the element <key> of <sort>: a variable or a macro whose output orders the entries, upwards or downwards.
"
Class {
	#name : 'CSLSortKey',
	#superclass : 'Object',
	#instVars : [
		'variable',
		'macro',
		'isDescending',
		'nameAttributes',
		'nameOptions'
	],
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'accessing' }
CSLSortKey class >> rules [

	^ {
		  ('variable'
		   -> (CSLVocabulary dateVariables , CSLVocabulary nameVariables , CSLVocabulary numberVariables , CSLVocabulary titleVariables
			    , CSLVocabulary stringVariables)).
		  ('macro' -> #text).
		  ('names-min' -> #integer).
		  ('names-use-first' -> #integer).
		  ('names-use-last' -> #boolean).
		  ('sort' -> #( 'ascending' 'descending' )) } asDictionary
]

{ #category : 'accessing' }
CSLSortKey >> attributes: aDictionary [
	"The attributes for names replace the ones of the style."

	variable := aDictionary at: 'variable' ifAbsent: [ nil ].
	macro := aDictionary at: 'macro' ifAbsent: [ nil ].
	isDescending := (aDictionary at: 'sort' ifAbsent: [ nil ]) = 'descending'.
	{
		('names-min' -> #( 'et-al-min' 'et-al-subsequent-min' )).
		('names-use-first' -> #( 'et-al-use-first' 'et-al-subsequent-use-first' )).
		('names-use-last' -> #( 'et-al-use-last' )) } do: [ :each |
		aDictionary at: each key ifPresent: [ :value | each value do: [ :name | nameAttributes at: name put: value ] ] ]
]

{ #category : 'initialization' }
CSLSortKey >> initialize [

	super initialize.
	isDescending := false.
	nameAttributes := Dictionary new.
	nameOptions := IdentityDictionary new
]

{ #category : 'testing' }
CSLSortKey >> isDescending [

	^ isDescending
]

{ #category : 'accessing' }
CSLSortKey >> macro: aMacro [

	macro := aMacro
]

{ #category : 'accessing' }
CSLSortKey >> name [
	"Answer the name of my macro, before I get the macro itself."

	^ macro
]

{ #category : 'accessing' }
CSLSortKey >> nameAttributes [

	^ nameAttributes
]

{ #category : 'accessing' }
CSLSortKey >> optionsOf: aNameElement ifAbsentPut: aBlock [

	^ nameOptions at: aNameElement ifAbsentPut: aBlock
]

{ #category : 'comparing' }
CSLSortKey >> valueIn: aContext [
	"Answer a number or a string to compare, or nil when the reference has nothing for me."

	| value |
	aContext sortKey: self.
	value := variable
		         ifNil: [ (macro contentIn: aContext) ifNotNil: [ :output | output asPlainString ] ]
		         ifNotNil: [ self valueOfVariableIn: aContext ].
	^ (value isNil or: [ value isString and: [ value isEmpty ] ]) ifFalse: [ value ]
]

{ #category : 'private' }
CSLSortKey >> valueOfVariableIn: aContext [

	| value kind |
	value := aContext unsuppressedValueOf: variable.
	value ifNil: [ ^ nil ].
	kind := CSLVocabulary kindOfVariable: variable.
	kind = #names ifTrue: [ ^ CSLNameWriter sortTextOf: value options: aContext variableNameOptions in: aContext ].
	kind = #date ifTrue: [ ^ value sortTextWith: #( 'year' 'month' 'day' ) ].
	(value isString and: [ value isEmpty ]) ifTrue: [ ^ nil ].
	kind = #number ifTrue: [ (CSLNumber fromString: value) integerValue ifNotNil: [ :number | ^ number ] ].
	^ (CSLRichTextParser parse: value) asPlainString
]

{ #category : 'accessing' }
CSLSortKey >> variable [

	^ variable
]
