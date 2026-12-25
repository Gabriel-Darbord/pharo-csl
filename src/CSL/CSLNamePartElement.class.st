"
I am the element <name-part>: how the family name or the given name is written, such as in capitals.
"
Class {
	#name : 'CSLNamePartElement',
	#superclass : 'CSLElement',
	#instVars : [
		'name'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLNamePartElement class >> requiredAttributes [

	^ #( 'name' )
]

{ #category : 'rules' }
CSLNamePartElement class >> rules [

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self textCaseRules.
			  { ('name' -> #( 'family' 'given' )) } asDictionary }
]

{ #category : 'accessing' }
CSLNamePartElement >> name [

	^ name
]

{ #category : 'reading' }
CSLNamePartElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	name := anXMLElement attributeAt: 'name'
]
