"
I write the output as a plain text, without decorations and links.
"
Class {
	#name : 'CSLPlainTextFormat',
	#superclass : 'CSLFormat',
	#category : 'CSL-Formats',
	#package : 'CSL',
	#tag : 'Formats'
}

{ #category : 'blocks' }
CSLPlainTextFormat >> block: aString display: aKind [
	"A block goes on its own line, except the one that follows a left margin."

	aKind = 'left-margin' ifTrue: [ ^ aString trimRight , ' ' ].
	^ aKind = 'right-inline'
		  ifTrue: [ aString ]
		  ifFalse: [ aString , String lf ]
]

{ #category : 'blocks' }
CSLPlainTextFormat >> entry: aString id: anId [

	^ aString trimRight
]
