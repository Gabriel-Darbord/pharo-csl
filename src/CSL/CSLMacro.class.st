"
I am the element <macro>: elements with a name, which a style uses in several places through <text macro=""name""/> and sorts by through <key macro=""name""/>.
"
Class {
	#name : 'CSLMacro',
	#superclass : 'CSLParentElement',
	#instVars : [
		'name'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLMacro class >> requiredAttributes [

	^ #( 'name' )
]

{ #category : 'rules' }
CSLMacro class >> rules [

	^ { ('name' -> #text) } asDictionary
]

{ #category : 'writing' }
CSLMacro >> contentIn: aContext [

	^ aContext group: [ super contentIn: aContext ]
]

{ #category : 'accessing' }
CSLMacro >> name [

	^ name
]

{ #category : 'printing' }
CSLMacro >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << (name ifNil: [ '' ]) << ')'
]

{ #category : 'reading' }
CSLMacro >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	name := anXMLElement attributeAt: 'name'
]
