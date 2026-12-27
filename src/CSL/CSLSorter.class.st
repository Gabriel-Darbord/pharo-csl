"
I sort cites, or the entries of a bibliography, by the keys of a style.

Texts follow the alphabet of the language, and upper case does not count. A missing value comes last, for a descending key too. Numbers come before texts. What is equal keeps its order. The block answers a new context for each object:

	(CSLSorter keys: style bibliography sortKeys language: 'fr') sort: entries with: [ :each | document contextFor: each ]
"
Class {
	#name : 'CSLSorter',
	#superclass : 'Object',
	#instVars : [
		'keys',
		'collator'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLSorter class >> keys: someSortKeys language: aString [

	^ self new
		  setKeys: someSortKeys language: aString;
		  yourself
]

{ #category : 'private' }
CSLSorter >> comparable: aValue [
	"Punctuation does not count, so that a title in quotation marks stands at its first letter."

	aValue isString ifFalse: [ ^ aValue ].
	^ collator keyOf: (aValue reject: [ :each | CSLCharacters isPunctuation: each ]) asLowercase
]

{ #category : 'private' }
CSLSorter >> compare: someValues with: otherValues [
	"Answer a number below 0, 0 or above 0. The first key with a difference decides."

	keys withIndexDo: [ :each :index |
			| result |
			result := self compare: (someValues at: index) with: (otherValues at: index) by: each.
			result = 0 ifFalse: [ ^ result ] ].
	^ 0
]

{ #category : 'private' }
CSLSorter >> compare: aValue with: anotherValue by: aSortKey [

	| isBefore |
	aValue = anotherValue ifTrue: [ ^ 0 ].
	aValue ifNil: [ ^ 1 ].
	anotherValue ifNil: [ ^ -1 ].
	isBefore := aValue isNumber = anotherValue isNumber
		            ifTrue: [ aValue < anotherValue ]
		            ifFalse: [ aValue isNumber ].
	^ isBefore = aSortKey isDescending
		  ifTrue: [ 1 ]
		  ifFalse: [ -1 ]
]

{ #category : 'initialization' }
CSLSorter >> setKeys: someSortKeys language: aString [

	keys := someSortKeys.
	collator := Collator forLanguage: (aString ifNil: [ 'en' ])
]

{ #category : 'sorting' }
CSLSorter >> sort: aCollection with: aBlock [
	"Answer a sorted copy."

	| pairs |
	(keys isEmpty or: [ aCollection size < 2 ]) ifTrue: [ ^ aCollection ].
	pairs := aCollection
		         collect: [ :each | each -> (keys collect: [ :key | self comparable: (key valueIn: (aBlock value: each)) ]) ]
		         as: Array.
	pairs sort: [ :a :b | (self compare: a value with: b value) <= 0 ].
	^ pairs collect: [ :each | each key ] as: OrderedCollection
]
