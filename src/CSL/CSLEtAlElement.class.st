"
I am the element <et-al>: the term for the names that are left out, and how it looks.
"
Class {
	#name : 'CSLEtAlElement',
	#superclass : 'CSLElement',
	#instVars : [
		'term'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLEtAlElement class >> rules [

	^ self decorationRules
		  at: 'term' put: #( 'et-al' 'and others' );
		  yourself
]

{ #category : 'writing' }
CSLEtAlElement >> contentIn: aContext [

	^ CSLOutputText string: (aContext locale term: term)
]

{ #category : 'initialization' }
CSLEtAlElement >> initialize [

	super initialize.
	term := 'et-al'
]

{ #category : 'reading' }
CSLEtAlElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	term := anXMLElement attributeAt: 'term' ifAbsent: [ 'et-al' ]
]
