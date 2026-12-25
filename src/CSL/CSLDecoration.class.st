"
I am one way to set a text off from the text around it, such as italic or small capitals. My property says what I change and my value to what. A style sets a value. The markup inside a title toggles it: italic words in an italic title become upright.

	CSLDecoration attribute: 'font-style' value: 'italic'
	CSLDecoration toggle: #italic
"
Class {
	#name : 'CSLDecoration',
	#superclass : 'Object',
	#instVars : [
		'property',
		'value',
		'isToggle'
	],
	#classInstVars : [
		'fromAttributes'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'instance creation' }
CSLDecoration class >> attribute: aName value: aString [

	^ self new
		  setProperty: aName value: ((self fromAttributes at: aName) at: aString) isToggle: false;
		  yourself
]

{ #category : 'data' }
CSLDecoration class >> attributes [
	"The attributes of a style, with the property and the message to a format that each of their values stands for."

	^ {
		  ('font-style' -> {
			   ('italic' -> #italic:).
			   ('oblique' -> #oblique:).
			   ('normal' -> #upright:) }).
		  ('font-variant' -> {
			   ('small-caps' -> #smallCaps:).
			   ('normal' -> #normalCaps:) }).
		  ('font-weight' -> {
			   ('bold' -> #bold:).
			   ('light' -> #light:).
			   ('normal' -> #normalWeight:) }).
		  ('text-decoration' -> {
			   ('underline' -> #underline:).
			   ('none' -> #notUnderlined:) }).
		  ('vertical-align' -> {
			   ('sup' -> #superscript:).
			   ('sub' -> #subscript:).
			   ('baseline' -> #baseline:) }) } asDictionary collect: [ :each | each asDictionary ]
]

{ #category : 'data' }
CSLDecoration class >> fromAttributes [

	^ fromAttributes ifNil: [ fromAttributes := self attributes ]
]

{ #category : 'data' }
CSLDecoration class >> normalOf: aProperty [
	"Answer the message for a text without the property."

	^ (self fromAttributes at: aProperty) at: (aProperty = 'text-decoration'
			   ifTrue: [ 'none' ]
			   ifFalse: [
					   aProperty = 'vertical-align'
						   ifTrue: [ 'baseline' ]
						   ifFalse: [ 'normal' ] ])
]

{ #category : 'class initialization' }
CSLDecoration class >> reset [

	fromAttributes := nil
]

{ #category : 'instance creation' }
CSLDecoration class >> toggle: aSelector [
	"Answer a decoration for markup inside a text. The selector is a message to a format, such as #italic:."

	| property |
	property := self fromAttributes keys detect: [ :each | (self fromAttributes at: each) includes: aSelector ].
	^ self new
		  setProperty: property value: aSelector isToggle: true;
		  yourself
]

{ #category : 'printing' }
CSLDecoration >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << value << ')'
]

{ #category : 'accessing' }
CSLDecoration >> property [

	^ property
]

{ #category : 'initialization' }
CSLDecoration >> setProperty: aName value: aSelector isToggle: aBoolean [

	property := aName.
	value := aSelector.
	isToggle := aBoolean
]

{ #category : 'accessing' }
CSLDecoration >> value [

	^ value
]

{ #category : 'accessing' }
CSLDecoration >> valueAfter: aSelector [
	"Answer the value that holds inside me, when the given one holds around me."

	^ (isToggle and: [ value = aSelector ])
		  ifTrue: [ self class normalOf: property ]
		  ifFalse: [ value ]
]
