"
I am the element <text value=""...""/>, which writes always the same text.
"
Class {
	#name : 'CSLValueText',
	#superclass : 'CSLElement',
	#instVars : [
		'value'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLValueText class >> rules [

	^ self textRules
		  at: 'value' put: #text;
		  yourself
]

{ #category : 'writing' }
CSLValueText >> contentIn: aContext [

	^ CSLRichTextParser parse: value
]

{ #category : 'reading' }
CSLValueText >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	value := anXMLElement attributeAt: 'value'
]
