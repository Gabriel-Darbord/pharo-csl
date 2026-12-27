"
I am one test of a branch, such as type=""book chapter"". Each of my values is one question, and the branch says whether all of them, one or none must be true.

	(CSLCondition test: 'type' values: #('book')) resultsIn: aContext
"
Class {
	#name : 'CSLCondition',
	#superclass : 'Object',
	#instVars : [
		'test',
		'values'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'instance creation' }
CSLCondition class >> test: aString values: aCollection [

	^ self new
		  setTest: (self tests at: aString) values: aCollection;
		  yourself
]

{ #category : 'instance creation' }
CSLCondition class >> tests [
	"The attributes of a branch that ask a question, with the message that answers it."

	^ {
		  ('disambiguate' -> #isDisambiguated:in:).
		  ('is-numeric' -> #isNumeric:in:).
		  ('is-uncertain-date' -> #isUncertainDate:in:).
		  ('locator' -> #isLocator:in:).
		  ('position' -> #isPosition:in:).
		  ('type' -> #isType:in:).
		  ('variable' -> #isVariable:in:) } asDictionary
]

{ #category : 'private' }
CSLCondition >> isDisambiguated: aString in: aContext [

	^ aContext takeCondition = (aString = 'true')
]

{ #category : 'testing' }
CSLCondition >> isForDisambiguation [

	^ test = #isDisambiguated:in:
]

{ #category : 'private' }
CSLCondition >> isLocator: aString in: aContext [

	^ aContext cite isNotNil and: [
			  aContext cite hasLocator and: [
					  aContext cite label = (aString = 'sub verbo'
						   ifTrue: [ 'sub-verbo' ]
						   ifFalse: [ aString ]) ] ]
]

{ #category : 'private' }
CSLCondition >> isNumeric: aVariable in: aContext [

	| value |
	value := aContext unsuppressedValueOf: aVariable.
	^ value isString and: [ value isNotEmpty and: [ (CSLNumber fromString: value) isNumeric ] ]
]

{ #category : 'private' }
CSLCondition >> isPosition: aString in: aContext [
	"A bibliography has no positions."

	^ aContext cite isNotNil and: [ aContext cite matchesPosition: aString ]
]

{ #category : 'private' }
CSLCondition >> isType: aString in: aContext [

	^ aContext reference type = aString
]

{ #category : 'private' }
CSLCondition >> isUncertainDate: aVariable in: aContext [

	^ (aContext hasValue: aVariable) and: [ (aContext unsuppressedValueOf: aVariable) isUncertain ]
]

{ #category : 'private' }
CSLCondition >> isVariable: aVariable in: aContext [

	^ aContext hasValue: aVariable
]

{ #category : 'testing' }
CSLCondition >> resultsIn: aContext [

	^ values collect: [ :each | self perform: test with: each with: aContext ]
]

{ #category : 'initialization' }
CSLCondition >> setTest: aSelector values: aCollection [

	test := aSelector.
	values := aCollection
]

{ #category : 'accessing' }
CSLCondition >> values [

	^ values
]
