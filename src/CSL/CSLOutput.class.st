"
I am a piece of the output of a style, before it is written in a format. My subclasses are a text and a group. Together they form a tree, which keeps what a string would lose: which part is a name, a year or a term. Collapsing and the replacement of authors need this.

My role says what I am for these: #names, #nameList, #person, #year, #yearSuffix, #citationNumber, #term, or nil.
"
Class {
	#name : 'CSLOutput',
	#superclass : 'Object',
	#instVars : [
		'role'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'converting' }
CSLOutput >> addTokensTo: aCollection [

	self subclassResponsibility
]

{ #category : 'enumerating' }
CSLOutput >> allWithRole: aSymbol [
	"Answer the pieces with the role, from left to right."

	^ Array streamContents: [ :stream | self withAllDo: [ :each | each role = aSymbol ifTrue: [ stream nextPut: each ] ] ]
]

{ #category : 'converting' }
CSLOutput >> asPlainString [
	"Answer the texts one after the other, without decorations and quotation marks."

	^ String streamContents: [ :stream | self writePlainOn: stream ]
]

{ #category : 'accessing' }
CSLOutput >> display [
	"Answer the kind of block that I am, or nil. Only a group can be one."

	^ nil
]

{ #category : 'enumerating' }
CSLOutput >> firstText [
	"Answer the first text that is not empty, or nil."

	self textsDo: [ :each | each isBlank ifFalse: [ ^ each ] ].
	^ nil
]

{ #category : 'enumerating' }
CSLOutput >> firstWithRole: aSymbol [

	self withAllDo: [ :each | each role = aSymbol ifTrue: [ ^ each ] ].
	^ nil
]

{ #category : 'testing' }
CSLOutput >> isBlank [
	"Whether nothing would be written."

	^ self subclassResponsibility
]

{ #category : 'printing' }
CSLOutput >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: self asPlainString;
		<< ')'
]

{ #category : 'private' }
CSLOutput >> replace: anOutput with: anotherOutput [
	"Only a group has pieces inside."

	
]

{ #category : 'accessing' }
CSLOutput >> role [

	^ role
]

{ #category : 'accessing' }
CSLOutput >> role: aSymbol [

	role := aSymbol
]

{ #category : 'enumerating' }
CSLOutput >> textsDo: aBlock [
	"Evaluate the block with each text, from left to right."

	self subclassResponsibility
]

{ #category : 'enumerating' }
CSLOutput >> withAllDo: aBlock [

	aBlock value: self
]

{ #category : 'converting' }
CSLOutput >> writePlainOn: aStream [

	self subclassResponsibility
]
