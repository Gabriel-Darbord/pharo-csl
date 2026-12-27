"
I am one element of the XML text of a style or a locale. I know my name without its namespace prefix, my attributes, and my children, which are elements and strings. I also know my place in the text, so that an error can say it.

	(CSLXMLReader read: '<style version=""1.0""><info/></style>') attributeAt: 'version'
"
Class {
	#name : 'CSLXMLElement',
	#superclass : 'Object',
	#instVars : [
		'name',
		'attributes',
		'children',
		'source',
		'position'
	],
	#category : 'CSL-XML',
	#package : 'CSL',
	#tag : 'XML'
}

{ #category : 'instance creation' }
CSLXMLElement class >> named: aString in: aSource at: aPosition [

	^ self new setName: aString source: aSource position: aPosition
]

{ #category : 'accessing' }
CSLXMLElement >> attributeAt: aString [

	^ self attributeAt: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLXMLElement >> attributeAt: aString ifAbsent: aBlock [

	^ attributes at: aString ifAbsent: aBlock
]

{ #category : 'accessing' }
CSLXMLElement >> attributes [

	^ attributes
]

{ #category : 'accessing' }
CSLXMLElement >> children [

	^ children
]

{ #category : 'accessing' }
CSLXMLElement >> elementNamed: aString [
	"My first child element with the name, or nil."

	^ children detect: [ :child | child isString not and: [ child name = aString ] ] ifNone: [ nil ]
]

{ #category : 'accessing' }
CSLXMLElement >> elements [
	"My children without the text between them."

	^ children reject: [ :child | child isString ]
]

{ #category : 'accessing' }
CSLXMLElement >> elementsNamed: aString [

	^ children select: [ :child | child isString not and: [ child name = aString ] ]
]

{ #category : 'testing' }
CSLXMLElement >> hasAttribute: aString [

	^ attributes includesKey: aString
]

{ #category : 'initialization' }
CSLXMLElement >> initialize [

	super initialize.
	attributes := OrderedDictionary new.
	children := OrderedCollection new
]

{ #category : 'accessing' }
CSLXMLElement >> name [

	^ name
]

{ #category : 'printing' }
CSLXMLElement >> printOn: aStream [

	aStream
		nextPut: $<;
		print: name asSymbol;
		nextPut: $>
]

{ #category : 'accessing' }
CSLXMLElement >> requiredAttributeAt: aString [

	^ self attributeAt: aString ifAbsent: [
			  self signalProblem: ('<{1}> needs the attribute "{2}"' format: {
						   name.
						   aString }) ]
]

{ #category : 'initialization' }
CSLXMLElement >> setName: aString source: aSource position: anInteger [

	name := aString.
	source := aSource.
	position := anInteger
]

{ #category : 'signalling' }
CSLXMLElement >> signalProblem: aString [

	^ CSLError signal: aString in: source at: position
]

{ #category : 'accessing' }
CSLXMLElement >> text [
	"The text inside me and my children, as it is written."

	^ String streamContents: [ :stream |
			  children do: [ :child |
					  stream nextPutAll: (child isString
							   ifTrue: [ child ]
							   ifFalse: [ child text ]) ] ]
]
