"
I am one term of a language, such as ""page"" with its plural ""pages"". My form is long, short, verb, verb-short or symbol. A noun can have a gender, which chooses among the ordinal numbers; an ordinal number has a gender form, and its match says which digits of the number it looks at.
"
Class {
	#name : 'CSLTerm',
	#superclass : 'Object',
	#instVars : [
		'name',
		'form',
		'single',
		'multiple',
		'gender',
		'genderForm',
		'match'
	],
	#category : 'CSL-Locales',
	#package : 'CSL',
	#tag : 'Locales'
}

{ #category : 'accessing' }
CSLTerm >> form [

	^ form
]

{ #category : 'accessing' }
CSLTerm >> form: aString [

	form := aString
]

{ #category : 'accessing' }
CSLTerm >> gender [

	^ gender
]

{ #category : 'accessing' }
CSLTerm >> gender: aString [

	gender := aString
]

{ #category : 'accessing' }
CSLTerm >> genderForm [

	^ genderForm
]

{ #category : 'accessing' }
CSLTerm >> genderForm: aString [

	genderForm := aString
]

{ #category : 'accessing' }
CSLTerm >> isOrdinal [

	^ name = 'ordinal' or: [ name beginsWith: 'ordinal-' ]
]

{ #category : 'accessing' }
CSLTerm >> match: aString [

	match := aString
]

{ #category : 'accessing' }
CSLTerm >> matchesNumber: anInteger digits: aCount [
	"Whether I stand for the number, when my name was found with its last digits."

	match = 'whole-number' ifTrue: [ ^ anInteger < (10 raisedTo: aCount) ].
	match = 'last-two-digits' ifTrue: [ ^ aCount = 2 ].
	match = 'last-digit' ifTrue: [ ^ aCount = 1 ].
	^ aCount = 2
		  ifTrue: [ (name last: 2) asInteger >= 10 ]
		  ifFalse: [ true ]
]

{ #category : 'accessing' }
CSLTerm >> multiple [

	^ multiple
]

{ #category : 'accessing' }
CSLTerm >> multiple: aString [

	multiple := aString
]

{ #category : 'accessing' }
CSLTerm >> name [

	^ name
]

{ #category : 'accessing' }
CSLTerm >> name: aString [

	name := aString
]

{ #category : 'printing' }
CSLTerm >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << name << ' ' << (form ifNil: [ 'long' ]) << ')'
]

{ #category : 'accessing' }
CSLTerm >> single [

	^ single
]

{ #category : 'accessing' }
CSLTerm >> single: aString [

	single := aString
]

{ #category : 'accessing' }
CSLTerm >> textWhenPlural: aBoolean [

	^ aBoolean
		  ifTrue: [ multiple ifNil: [ single ] ]
		  ifFalse: [ single ]
]
