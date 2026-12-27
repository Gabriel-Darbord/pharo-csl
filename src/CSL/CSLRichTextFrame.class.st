"
I am a tag or a quotation mark that is open while CSLRichTextParser reads a text. I collect what stands inside. My mark says what closes me; my source is the text that I put back when nothing does.
"
Class {
	#name : 'CSLRichTextFrame',
	#superclass : 'Object',
	#instVars : [
		'mark',
		'source',
		'children'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'accessing' }
CSLRichTextFrame >> add: anOutput [

	children add: anOutput
]

{ #category : 'accessing' }
CSLRichTextFrame >> children [

	^ children
]

{ #category : 'closing' }
CSLRichTextFrame >> closed [
	"Answer what I hold with the decoration of my tag, or between quotation marks."

	| group |
	group := CSLOutputGroup withAll: children.
	self isQuote ifTrue: [
			^ group
				  isQuoted: true;
				  yourself ].
	group decorations: (self decorationsFor: source).
	(#( '<i>' '<b>' ) includes: source) ifFalse: [ group textsDo: [ :each | each keepsCase: true ] ].
	^ group
]

{ #category : 'closing' }
CSLRichTextFrame >> decorationsFor: aTag [

	aTag = '<i>' ifTrue: [ ^ { (CSLDecoration toggle: #italic:) } ].
	aTag = '<b>' ifTrue: [ ^ { (CSLDecoration toggle: #bold:) } ].
	aTag = '<sup>' ifTrue: [ ^ { (CSLDecoration toggle: #superscript:) } ].
	aTag = '<sub>' ifTrue: [ ^ { (CSLDecoration toggle: #subscript:) } ].
	(aTag = '<sc>' or: [ aTag includesSubstring: 'small-caps' ]) ifTrue: [ ^ { (CSLDecoration toggle: #smallCaps:) } ].
	(aTag includesSubstring: 'nodecor') ifTrue: [
		^ #( 'font-style' 'font-variant' 'font-weight' ) collect: [ :each | CSLDecoration attribute: each value: 'normal' ] ].
	^ #(  )
]

{ #category : 'closing' }
CSLRichTextFrame >> dissolved [
	"Answer my mark as a text, followed by what I hold."

	| text |
	text := source = ''''
		        ifTrue: [ CSLCharacters apostrophe asString ]
		        ifFalse: [ source ].
	^ { (CSLOutputText string: text) } , children asArray
]

{ #category : 'initialization' }
CSLRichTextFrame >> initialize [

	super initialize.
	children := OrderedCollection new
]

{ #category : 'testing' }
CSLRichTextFrame >> isEmptyQuote [

	^ self isQuote and: [ children isEmpty ]
]

{ #category : 'testing' }
CSLRichTextFrame >> isQuote [
	"A closing tag has more than one character."

	^ mark isNotNil and: [ mark size = 1 ]
]

{ #category : 'accessing' }
CSLRichTextFrame >> mark [

	^ mark
]

{ #category : 'initialization' }
CSLRichTextFrame >> setMark: aMark source: aString [

	mark := aMark.
	source := aString
]
