"
I am a text in the output of a style, without any markup. When I keep my case, a change of case around me leaves me as I am. When I am literal, the author of the document wrote me before or after a cite.
	CSLOutputText string: 'Doe'
"
Class {
	#name : 'CSLOutputText',
	#superclass : 'CSLOutput',
	#instVars : [
		'string',
		'keepsCase',
		'isLiteral'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'instance creation' }
CSLOutputText class >> string: aString [

	^ self new
		  string: aString;
		  yourself
]

{ #category : 'instance creation' }
CSLOutputText class >> string: aString role: aSymbol [

	^ self new
		  string: aString;
		  role: aSymbol;
		  yourself
]

{ #category : 'converting' }
CSLOutputText >> addTokensTo: aCollection [

	string isEmpty ifFalse: [
			aCollection add: ((CSLToken text: string)
					 isLiteral: isLiteral;
					 yourself) ]
]

{ #category : 'initialization' }
CSLOutputText >> initialize [

	super initialize.
	keepsCase := false.
	isLiteral := false
]

{ #category : 'testing' }
CSLOutputText >> isBlank [

	^ string isEmpty
]

{ #category : 'accessing' }
CSLOutputText >> isLiteral: aBoolean [

	isLiteral := aBoolean
]

{ #category : 'testing' }
CSLOutputText >> keepsCase [

	^ keepsCase
]

{ #category : 'accessing' }
CSLOutputText >> keepsCase: aBoolean [

	keepsCase := aBoolean
]

{ #category : 'accessing' }
CSLOutputText >> string [

	^ string
]

{ #category : 'accessing' }
CSLOutputText >> string: aString [

	string := aString
]

{ #category : 'enumerating' }
CSLOutputText >> textsDo: aBlock [

	aBlock value: self
]

{ #category : 'converting' }
CSLOutputText >> writePlainOn: aStream [

	aStream nextPutAll: string
]
