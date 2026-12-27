"
I say what is added to the cites of one reference, so that they differ from the cites of the others: how many names more than the style shows, how much of each given name, how many disambiguate conditions of the style hold, and the letter after the year.

The level of a given name is 0 for the form of the style, 1 for initials, 2 for the full name. This one shows one name more, and the letter b:

	CSLExpansion new
		addedNames: 1;
		yearSuffix: 2;
		yearSuffixText
"
Class {
	#name : 'CSLExpansion',
	#superclass : 'Object',
	#instVars : [
		'addedNames',
		'givenLevels',
		'yearSuffix',
		'conditionCount'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'accessing' }
CSLExpansion >> addedNames [

	^ addedNames
]

{ #category : 'accessing' }
CSLExpansion >> addedNames: anInteger [

	addedNames := anInteger
]

{ #category : 'accessing' }
CSLExpansion >> conditionCount [
	"Answer how many disambiguate conditions of the style hold, counted from the start of a cite."

	^ conditionCount
]

{ #category : 'accessing' }
CSLExpansion >> conditionCount: anInteger [

	conditionCount := anInteger
]

{ #category : 'initialization' }
CSLExpansion >> initialize [

	super initialize.
	addedNames := 0.
	givenLevels := Dictionary new.
	conditionCount := 0
]

{ #category : 'accessing' }
CSLExpansion >> levelOf: aName [

	^ givenLevels at: aName ifAbsent: [ 0 ]
]

{ #category : 'accessing' }
CSLExpansion >> name: aName putLevel: anInteger [

	givenLevels at: aName put: anInteger
]

{ #category : 'copying' }
CSLExpansion >> postCopy [

	super postCopy.
	givenLevels := givenLevels copy
]

{ #category : 'accessing' }
CSLExpansion >> yearSuffix [
	"Answer the number of the letter, from 1 for a, or nil."

	^ yearSuffix
]

{ #category : 'accessing' }
CSLExpansion >> yearSuffix: anInteger [

	yearSuffix := anInteger
]

{ #category : 'accessing' }
CSLExpansion >> yearSuffixText [
	"Answer a, b, ... z, aa, ab, and so on, or nil."

	| rest |
	yearSuffix ifNil: [ ^ nil ].
	rest := yearSuffix.
	^ (String streamContents: [ :stream |
			   [ rest > 0 ] whileTrue: [
					   stream nextPut: (Character value: 97 + (rest - 1 \\ 26)).
					   rest := rest - 1 // 26 ] ]) reversed
]
