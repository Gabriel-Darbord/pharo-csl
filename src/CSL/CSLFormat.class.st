"
I say how the output looks in one language of texts, such as HTML. I receive pieces of text that are already written in my format, and I answer them with a decoration, as a link or as a block. By myself I write no decoration at all.

To support another language, make a subclass and override what it can show. #text: receives every text of the style and of the references, and must escape the characters that mean something in the language.

	CSLFormat subclass: #MyFormat ...

	MyFormat >> italic: aString
		^ '//' , aString , '//'
"
Class {
	#name : 'CSLFormat',
	#superclass : 'Object',
	#category : 'CSL-Formats',
	#package : 'CSL',
	#tag : 'Formats'
}

{ #category : 'decorations' }
CSLFormat >> baseline: aString [
	"Text inside a superscript or a subscript that is neither."

	^ aString
]

{ #category : 'blocks' }
CSLFormat >> bibliography: aCollection layout: aLayout [
	"The entries of a bibliography, already written, with what the style says about their lines."

	^ String lf join: aCollection
]

{ #category : 'blocks' }
CSLFormat >> block: aString display: aKind [
	"The kind is 'block', 'left-margin', 'right-inline' or 'indent'."

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> bold: aString [

	^ aString
]

{ #category : 'blocks' }
CSLFormat >> entry: aString id: anId [
	"One reference of a bibliography."

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> italic: aString [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> light: aString [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> link: aString to: anAddress [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> normalCaps: aString [
	"Text inside small capitals that has none."

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> normalWeight: aString [
	"Text inside bold text that is not bold."

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> notUnderlined: aString [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> oblique: aString [

	^ self italic: aString
]

{ #category : 'decorations' }
CSLFormat >> smallCaps: aString [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> subscript: aString [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> superscript: aString [

	^ aString
]

{ #category : 'text' }
CSLFormat >> text: aString [
	"Answer a text of the style or of a reference as it must be written in my language. Override me to escape characters."

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> underline: aString [

	^ aString
]

{ #category : 'decorations' }
CSLFormat >> upright: aString [
	"Text inside italic text that is not italic."

	^ aString
]
