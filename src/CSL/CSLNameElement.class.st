"
I am the element <name>, which says how the names of a list are written. CSLNameWriter follows me.
"
Class {
	#name : 'CSLNameElement',
	#superclass : 'CSLElement',
	#instVars : [
		'attributes',
		'partElements'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLNameElement class >> isLeaf [

	^ false
]

{ #category : 'rules' }
CSLNameElement class >> rules [

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self delimiterRules.
			  CSLNameOptions rules.
			  { ('form' -> CSLNameOptions forms) } asDictionary }
]

{ #category : 'accessing' }
CSLNameElement >> attributes [

	^ attributes
]

{ #category : 'initialization' }
CSLNameElement >> initialize [

	super initialize.
	attributes := Dictionary new.
	partElements := Dictionary new
]

{ #category : 'accessing' }
CSLNameElement >> partNamed: aString [
	"Answer how the family name or the given name is written."

	^ partElements at: aString ifAbsent: [ nil ]
]

{ #category : 'reading' }
CSLNameElement >> readFrom: anXMLElement in: aReader [
	"The delimiter and the form have longer names where they are handed down."

	super readFrom: anXMLElement in: aReader.
	attributes := anXMLElement attributes associations
		              select: [ :each |
		              (CSLNameOptions attributeNames includes: each key) or: [ #( 'delimiter' 'form' ) includes: each key ] ]
		              thenCollect: [ :each |
				              (#( 'delimiter' 'form' ) includes: each key)
					              ifTrue: [ 'name-' , each key -> each value ]
					              ifFalse: [ each ] ].
	attributes := attributes asDictionary.
	anXMLElement elements do: [ :each |
		(aReader readElement: each ofClass: CSLNamePartElement) ifNotNil: [ :part | partElements at: part name put: part ] ]
]
