"
I write the output as LaTeX. The links need the package hyperref, and a document compiled with pdfLaTeX must read UTF-8, which is the default since 2018.
"
Class {
	#name : 'CSLLaTeXFormat',
	#superclass : 'CSLFormat',
	#category : 'CSL-Formats',
	#package : 'CSL',
	#tag : 'Formats'
}

{ #category : 'blocks' }
CSLLaTeXFormat >> bibliography: aCollection layout: aLayout [
	"Each reference is a paragraph."

	^ String lf , String lf join: aCollection
]

{ #category : 'blocks' }
CSLLaTeXFormat >> block: aString display: aKind [
	"The command \newline ends a line, and not \\, which takes a bracket after it as its option."

	aKind = 'left-margin' ifTrue: [ ^ aString trimRight , ' ' ].
	aKind = 'right-inline' ifTrue: [ ^ aString ].
	^ String streamContents: [ :stream |
			  aKind = 'indent' ifTrue: [ stream << '\hspace*{2em}' ].
			  stream << aString << self lineEnd << String lf ]
]

{ #category : 'decorations' }
CSLLaTeXFormat >> bold: aString [

	^ self command: 'textbf' around: aString
]

{ #category : 'private' }
CSLLaTeXFormat >> command: aName around: aString [

	^ String streamContents: [ :stream | stream << '\' << aName << '{' << aString << '}' ]
]

{ #category : 'blocks' }
CSLLaTeXFormat >> entry: aString id: anId [

	| text |
	text := aString trimRight.
	^ (text endsWith: self lineEnd)
		  ifTrue: [ text allButLast: self lineEnd size ]
		  ifFalse: [ text ]
]

{ #category : 'text' }
CSLLaTeXFormat >> escape: aCharacter [
	"The old font encoding of pdfLaTeX has other signs in the places of < > and |."

	('&%$#_{}' includes: aCharacter) ifTrue: [ ^ '\' , aCharacter asString ].
	aCharacter = CSLCharacters noBreakSpace ifTrue: [ ^ '~' ].
	#( $\ 'backslash' $~ 'asciitilde' $^ 'asciicircum' $< 'less' $> 'greater' $| 'bar' ) pairsDo: [ :each :name |
		each = aCharacter ifTrue: [ ^ '\text' , name , '{}' ] ].
	^ aCharacter asString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> italic: aString [

	^ self command: 'textit' around: aString
]

{ #category : 'private' }
CSLLaTeXFormat >> lineEnd [

	^ '\newline'
]

{ #category : 'decorations' }
CSLLaTeXFormat >> link: aString to: anAddress [
	"In an address only the characters % # and \ need care, and braces, which would end it."

	| address |
	address := (anAddress copyReplaceAll: '{' with: '%7B') copyReplaceAll: '}' with: '%7D'.
	#( '\' '%' '#' ) do: [ :each | address := address copyReplaceAll: each with: '\' , each ].
	^ String streamContents: [ :stream | stream << '\href{' << address << '}{' << aString << '}' ]
]

{ #category : 'decorations' }
CSLLaTeXFormat >> normalCaps: aString [

	^ self command: 'textup' around: aString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> normalWeight: aString [

	^ self command: 'textmd' around: aString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> oblique: aString [

	^ self command: 'textsl' around: aString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> smallCaps: aString [

	^ self command: 'textsc' around: aString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> subscript: aString [

	^ self command: 'textsubscript' around: aString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> superscript: aString [

	^ self command: 'textsuperscript' around: aString
]

{ #category : 'text' }
CSLLaTeXFormat >> text: aString [
	"LaTeX makes a dash of two hyphens, which would change an address. An empty group keeps them apart."

	| previous |
	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  (each = $- and: [ previous = $- ]) ifTrue: [ stream nextPutAll: '{}' ].
					  stream nextPutAll: (self escape: each).
					  previous := each ] ]
]

{ #category : 'decorations' }
CSLLaTeXFormat >> underline: aString [

	^ self command: 'underline' around: aString
]

{ #category : 'decorations' }
CSLLaTeXFormat >> upright: aString [

	^ self command: 'textup' around: aString
]
