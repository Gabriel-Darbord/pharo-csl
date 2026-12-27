"
I am one work that a document cites: a book, an article, a web page. I have an identifier, which the citations use, a type, and variables. The value of a name variable is a list of CSLName, the value of a date variable is a CSLDate, and every other value is a string.

	CSLReference new
		id: 'doe2024';
		type: 'book';
		at: 'title' put: 'A Book';
		at: 'author' put: { CSLName family: 'Doe' given: 'Jane' };
		at: 'issued' put: (CSLDate year: 2024);
		yourself

CSLReferenceReader makes references from CSL-JSON.
"
Class {
	#name : 'CSLReference',
	#superclass : 'Object',
	#instVars : [
		'id',
		'type',
		'variables'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'accessing' }
CSLReference >> at: aVariable [
	"Answer the value of the variable, or nil. The two names of the title of an event are the same variable."

	^ variables at: aVariable ifAbsent: [
			  aVariable = 'event-title'
				  ifTrue: [ variables at: 'event' ifAbsent: [ nil ] ]
				  ifFalse: [ aVariable = 'event' ifTrue: [ variables at: 'event-title' ifAbsent: [ nil ] ] ] ]
]

{ #category : 'accessing' }
CSLReference >> at: aVariable put: aValue [

	^ variables at: aVariable put: aValue
]

{ #category : 'accessing' }
CSLReference >> id [

	^ id
]

{ #category : 'accessing' }
CSLReference >> id: aString [

	id := aString
]

{ #category : 'testing' }
CSLReference >> includes: aVariable [

	^ (self at: aVariable) isNotNil
]

{ #category : 'initialization' }
CSLReference >> initialize [

	super initialize.
	type := 'document'.
	variables := OrderedDictionary new
]

{ #category : 'printing' }
CSLReference >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: id;
		<< ')'
]

{ #category : 'accessing' }
CSLReference >> removeAt: aVariable [

	variables removeKey: aVariable ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLReference >> type [

	^ type
]

{ #category : 'accessing' }
CSLReference >> type: aString [

	type := aString
]

{ #category : 'accessing' }
CSLReference >> variables [

	^ variables
]
