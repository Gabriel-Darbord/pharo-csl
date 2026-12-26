"
I am one place of a document that cites one or more references: what stands in one pair of parentheses, or in one note. A document writes me.

The number of the note is 0 when I stand in the text. A document in a style for notes numbers its notes by itself when I have no number.

	CSLCitation withAll: {
		((CSLCite id: 'doe2024') locator: '12-15').
		(CSLCite id: 'smith2020') }
"
Class {
	#name : 'CSLCitation',
	#superclass : 'Object',
	#instVars : [
		'cites',
		'noteNumber'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLCitation class >> id: aString [
	"Answer a citation of one reference."

	^ self with: (CSLCite id: aString)
]

{ #category : 'instance creation' }
CSLCitation class >> ids: someIds [
	"Answer a citation of several references."

	^ self withAll: (someIds collect: [ :each | CSLCite id: each ])
]

{ #category : 'instance creation' }
CSLCitation class >> with: aCite [

	^ self withAll: { aCite }
]

{ #category : 'instance creation' }
CSLCitation class >> withAll: someCites [

	^ self new
		  cites: someCites;
		  yourself
]

{ #category : 'accessing' }
CSLCitation >> cites [

	^ cites
]

{ #category : 'accessing' }
CSLCitation >> cites: aCollection [

	cites := aCollection asOrderedCollection
]

{ #category : 'initialization' }
CSLCitation >> initialize [

	super initialize.
	cites := OrderedCollection new
]

{ #category : 'accessing' }
CSLCitation >> noteNumber [
	"Answer the number of my note, 0 for a citation in the text, or nil when the document decides."

	^ noteNumber
]

{ #category : 'accessing' }
CSLCitation >> noteNumber: anInteger [

	noteNumber := anInteger
]

{ #category : 'printing' }
CSLCitation >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	cites do: [ :each | aStream print: each id ] separatedBy: [ aStream space ].
	aStream nextPut: $)
]
