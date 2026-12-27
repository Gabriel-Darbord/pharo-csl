"
I write the output as Markdown (CommonMark). What Markdown has no sign for, such as small capitals and superscripts, I write as HTML, which CommonMark allows inside a text.
"
Class {
	#name : 'CSLMarkdownFormat',
	#superclass : 'CSLFormat',
	#category : 'CSL-Formats',
	#package : 'CSL',
	#tag : 'Formats'
}

{ #category : 'blocks' }
CSLMarkdownFormat >> bibliography: aCollection layout: aLayout [
	"Each reference is a paragraph."

	^ String lf , String lf join: aCollection
]

{ #category : 'blocks' }
CSLMarkdownFormat >> block: aString display: aKind [
	"A block goes on its own line, except the one that follows a left margin."

	aKind = 'left-margin' ifTrue: [ ^ aString trimRight , ' ' ].
	^ aKind = 'right-inline'
		  ifTrue: [ aString ]
		  ifFalse: [ String streamContents: [ :stream | stream << aString << '\' << String lf ] ]
]

{ #category : 'decorations' }
CSLMarkdownFormat >> bold: aString [

	^ self mark: '**' around: aString
]

{ #category : 'private' }
CSLMarkdownFormat >> element: aName around: aString [

	^ '<{1}>{2}</{1}>' format: {
			  aName.
			  aString }
]

{ #category : 'blocks' }
CSLMarkdownFormat >> entry: aString id: anId [

	| text |
	text := aString trimRight.
	(text endsWith: '\') ifTrue: [ text := text allButLast ].
	^ self escapeListNumberIn: text
]

{ #category : 'private' }
CSLMarkdownFormat >> escapeListNumberIn: aString [
	"A line that begins with '1. ' or '1) ' is an item of a list in Markdown."

	| end |
	end := aString findFirst: [ :each | each isDigit not ].
	(end < 2 or: [ (aString at: end + 1 ifAbsent: [ nil ]) ~= Character space ]) ifTrue: [ ^ aString ].
	^ ('.)' includes: (aString at: end))
		  ifTrue: [ aString copyReplaceFrom: end to: end - 1 with: '\' ]
		  ifFalse: [ aString ]
]

{ #category : 'decorations' }
CSLMarkdownFormat >> italic: aString [

	^ self mark: '*' around: aString
]

{ #category : 'decorations' }
CSLMarkdownFormat >> link: aString to: anAddress [

	^ '[{1}](<{2}>)' format: {
			  aString.
			  ((anAddress copyReplaceAll: '<' with: '%3C') copyReplaceAll: '>' with: '%3E') }
]

{ #category : 'private' }
CSLMarkdownFormat >> mark: aMark around: aString [
	"The marks must touch the text, so spaces at its edges go outside."

	| text start |
	text := aString trimBoth.
	text ifEmpty: [ ^ aString ].
	start := aString size - aString trimLeft size.
	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: (aString copyFrom: 1 to: start);
				  nextPutAll: aMark;
				  nextPutAll: text;
				  nextPutAll: aMark;
				  nextPutAll: (aString copyFrom: start + text size + 1 to: aString size) ]
]

{ #category : 'decorations' }
CSLMarkdownFormat >> normalCaps: aString [

	^ self style: 'font-variant:normal;' around: aString
]

{ #category : 'decorations' }
CSLMarkdownFormat >> normalWeight: aString [

	^ self style: 'font-weight:normal;' around: aString
]

{ #category : 'decorations' }
CSLMarkdownFormat >> smallCaps: aString [

	^ self style: 'font-variant:small-caps;' around: aString
]

{ #category : 'decorations' }
CSLMarkdownFormat >> style: aStyle around: aString [

	^ '<span style="{1}">{2}</span>' format: {
			  aStyle.
			  aString }
]

{ #category : 'decorations' }
CSLMarkdownFormat >> subscript: aString [

	^ self element: 'sub' around: aString
]

{ #category : 'decorations' }
CSLMarkdownFormat >> superscript: aString [

	^ self element: 'sup' around: aString
]

{ #category : 'text' }
CSLMarkdownFormat >> text: aString [
	"Put a backslash before the characters that Markdown could read as markup."

	^ String streamContents: [ :stream |
			  aString do: [ :each |
					  ('\`*_[]<>#|~&' includes: each) ifTrue: [ stream nextPut: $\ ].
					  stream nextPut: each ] ]
]

{ #category : 'decorations' }
CSLMarkdownFormat >> underline: aString [

	^ self element: 'u' around: aString
]

{ #category : 'decorations' }
CSLMarkdownFormat >> upright: aString [
	"Marks inside each other, as in '*a *b* c*', are italic twice in CommonMark, so this needs HTML."

	^ self style: 'font-style:normal;' around: aString
]
