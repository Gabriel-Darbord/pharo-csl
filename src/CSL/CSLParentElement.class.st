"
I am an element with other elements inside, which I write one after the other.
"
Class {
	#name : 'CSLParentElement',
	#superclass : 'CSLElement',
	#instVars : [
		'children'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLParentElement class >> isLeaf [

	^ false
]

{ #category : 'accessing' }
CSLParentElement >> children [

	^ children
]

{ #category : 'accessing' }
CSLParentElement >> children: aCollection [

	children := aCollection
]

{ #category : 'writing' }
CSLParentElement >> contentIn: aContext [

	| outputs |
	outputs := self outputsIn: aContext.
	outputs ifEmpty: [ ^ nil ].
	^ (CSLOutputGroup withAll: outputs)
		  delimiter: delimiter;
		  yourself
]

{ #category : 'initialization' }
CSLParentElement >> initialize [

	super initialize.
	children := #(  )
]

{ #category : 'writing' }
CSLParentElement >> outputsIn: aContext [

	| outputs |
	outputs := OrderedCollection new.
	children do: [ :each | each addOutputTo: outputs in: aContext ].
	^ outputs
]

{ #category : 'reading' }
CSLParentElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	children := anXMLElement elements collect: [ :each | aReader readRenderingElement: each ] thenReject: #isNil
]

{ #category : 'enumerating' }
CSLParentElement >> withAllDo: aBlock [

	super withAllDo: aBlock.
	children do: [ :each | each withAllDo: aBlock ]
]
