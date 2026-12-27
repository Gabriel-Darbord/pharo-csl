"
I am the element <text term=""...""/>, which writes a term of the language, such as ""retrieved"".
"
Class {
	#name : 'CSLTermText',
	#superclass : 'CSLElement',
	#instVars : [
		'name',
		'form',
		'isPlural'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLTermText class >> rules [

	^ self textRules
		  at: 'term' put: #text;
		  at: 'form' put: self termForms;
		  at: 'plural' put: #boolean;
		  yourself
]

{ #category : 'writing' }
CSLTermText >> contentIn: aContext [

	^ CSLOutputText string: (aContext locale term: name form: form plural: isPlural) role: #term
]

{ #category : 'initialization' }
CSLTermText >> initialize [

	super initialize.
	isPlural := false
]

{ #category : 'reading' }
CSLTermText >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	name := anXMLElement attributeAt: 'term'.
	form := anXMLElement attributeAt: 'form'.
	isPlural := (anXMLElement attributeAt: 'plural') = 'true'
]
