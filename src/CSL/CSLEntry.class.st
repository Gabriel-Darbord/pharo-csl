"
I am a reference inside a document. The document gives me a number and an expansion, which says what my cites need to differ from the cites of the other entries.
"
Class {
	#name : 'CSLEntry',
	#superclass : 'Object',
	#instVars : [
		'reference',
		'number',
		'expansion'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLEntry class >> reference: aReference [

	^ self new
		  reference: aReference;
		  yourself
]

{ #category : 'labels' }
CSLEntry >> citationLabel [
	"Answer the label of the reference, which is made from the names and the year when the reference has none: Dave65 for one name, DaRo78 for two or three, and one letter of each from four."

	| base |
	base := (reference at: 'citation-label') ifNil: [ self namesOfLabel , self yearOfLabel ].
	^ expansion yearSuffixText ifNil: [ base ] ifNotNil: [ :letter | base , letter ]
]

{ #category : 'accessing' }
CSLEntry >> expansion [

	^ expansion
]

{ #category : 'accessing' }
CSLEntry >> expansion: anExpansion [

	expansion := anExpansion
]

{ #category : 'accessing' }
CSLEntry >> id [

	^ reference id
]

{ #category : 'initialization' }
CSLEntry >> initialize [

	super initialize.
	expansion := CSLExpansion new
]

{ #category : 'labels' }
CSLEntry >> namesOfLabel [

	| names size |
	names := CSLVocabulary nameVariables
		         detect: [ :each | reference includes: each ]
		         ifFound: [ :each | reference at: each ]
		         ifNone: [ ^ '' ].
	names := names collect: [ :each | (each family ifNil: [ each literal ifNil: [ '' ] ]) copyWithout: Character space ].
	size := #( 4 2 2 1 ) at: (names size min: 4).
	^ String streamContents: [ :stream |
		  (names first: (names size min: 4)) do: [ :each | stream nextPutAll: (each first: (size min: each size)) ] ]
]

{ #category : 'accessing' }
CSLEntry >> number [

	^ number
]

{ #category : 'accessing' }
CSLEntry >> number: anInteger [

	number := anInteger
]

{ #category : 'printing' }
CSLEntry >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: reference id;
		<< ')'
]

{ #category : 'accessing' }
CSLEntry >> reference [

	^ reference
]

{ #category : 'accessing' }
CSLEntry >> reference: aReference [

	reference := aReference
]

{ #category : 'labels' }
CSLEntry >> yearOfLabel [

	| date |
	date := (reference at: 'issued') ifNil: [ ^ '' ].
	^ date isLiteral
		  ifTrue: [ '' ]
		  ifFalse: [ date start year abs \\ 100 printPaddedWith: $0 to: 2 ]
]
