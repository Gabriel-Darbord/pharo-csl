"
I say what is wrong in a style, a locale or a reference, and where. My line and column count from 1; they are nil when the mistake has no place in a text.

	[ CSLStyle fromString: '<style><citation/></style>' ]
		on: CSLError
		do: [ :error | error line -> error problem ]
"
Class {
	#name : 'CSLError',
	#superclass : 'Error',
	#instVars : [
		'line',
		'column',
		'problem'
	],
	#category : 'CSL-XML',
	#package : 'CSL',
	#tag : 'XML'
}

{ #category : 'signalling' }
CSLError class >> signal: aString in: aSource at: aPosition [
	"Signal the problem with the line and the column of the position in the source."

	| line lineStart |
	line := 1.
	lineStart := 0.
	1 to: (aPosition - 1 min: aSource size) do: [ :index |
			| character |
			character := aSource at: index.
			(character = Character lf or: [ character = Character cr and: [ (aSource at: index + 1 ifAbsent: [ nil ]) ~= Character lf ] ])
				ifTrue: [
						line := line + 1.
						lineStart := index ] ].
	^ self new
		  problem: aString;
		  line: line;
		  column: aPosition - lineStart;
		  signal
]

{ #category : 'signalling' }
CSLError class >> signalProblem: aString [
	"Signal a problem that has no place in a text."

	^ self new
		  problem: aString;
		  signal
]

{ #category : 'accessing' }
CSLError >> column [

	^ column
]

{ #category : 'accessing' }
CSLError >> column: anInteger [

	column := anInteger
]

{ #category : 'accessing' }
CSLError >> line [

	^ line
]

{ #category : 'accessing' }
CSLError >> line: anInteger [

	line := anInteger
]

{ #category : 'accessing' }
CSLError >> messageText [

	^ line ifNil: [ problem ] ifNotNil: [
			  'Line {1}, column {2}: {3}' format: {
					  line.
					  column.
					  problem } ]
]

{ #category : 'accessing' }
CSLError >> problem [
	"What is wrong, without the place."

	^ problem
]

{ #category : 'accessing' }
CSLError >> problem: aString [

	problem := aString
]
