"
I am the element <text macro=""...""/>, which writes what a macro writes.
"
Class {
	#name : 'CSLMacroText',
	#superclass : 'CSLElement',
	#instVars : [
		'name',
		'macro'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLMacroText class >> rules [

	^ self textRules
		  at: 'macro' put: #text;
		  yourself
]

{ #category : 'writing' }
CSLMacroText >> contentIn: aContext [

	^ macro contentIn: aContext
]

{ #category : 'accessing' }
CSLMacroText >> macro [

	^ macro
]

{ #category : 'accessing' }
CSLMacroText >> macro: aMacro [

	macro := aMacro
]

{ #category : 'accessing' }
CSLMacroText >> name [

	^ name
]

{ #category : 'reading' }
CSLMacroText >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	name := anXMLElement attributeAt: 'macro'.
	aReader addCall: self at: anXMLElement
]

{ #category : 'enumerating' }
CSLMacroText >> withAllDo: aBlock [

	super withAllDo: aBlock.
	macro withAllDo: aBlock
]
