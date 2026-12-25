"
I read references in the CSL-JSON form, which Zotero, Pandoc and DOI servers write. A value of a wrong form is a CSLError that names the reference and the variable.

	CSLReferenceReader readAllFrom: '[{""id"":""doe"",""type"":""book"",""title"":""A Book"",""author"":[{""family"":""Doe"",""given"":""Jane""}],""issued"":{""date-parts"":[[2024]]}}]'

Some programs keep variables that they do not know in the note of a reference, one on each line, such as ""original-date: 1850"". This is not part of CSL. I read them only when I am asked:

	CSLReferenceReader new
		readsNoteVariables: true;
		readAllFrom: '[{""id"":""doe"",""type"":""book"",""note"":""original-date: 1850""}]'
"
Class {
	#name : 'CSLReferenceReader',
	#superclass : 'Object',
	#instVars : [
		'readsNoteVariables'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'reading' }
CSLReferenceReader class >> readAllFrom: aString [
	"Answer the references of a text in the CSL-JSON form."

	^ self new readAllFrom: aString
]

{ #category : 'reading' }
CSLReferenceReader >> dateFrom: aValue of: aVariable in: aReference [

	aValue isString ifTrue: [ ^ CSLDate fromString: aValue ].
	aValue isDictionary ifFalse: [ self signalProblem: 'a date' with: aVariable in: aReference ].
	^ CSLDate fromDictionary: aValue
]

{ #category : 'initialization' }
CSLReferenceReader >> initialize [

	super initialize.
	readsNoteVariables := false
]

{ #category : 'reading' }
CSLReferenceReader >> namesFrom: aValue of: aVariable in: aReference [

	| names |
	(aValue isArray and: [ aValue allSatisfy: #isDictionary ]) ifFalse: [
		self signalProblem: 'a list of names' with: aVariable in: aReference ].
	names := aValue collect: [ :each | CSLName fromDictionary: each ].
	^ names reject: #isEmpty
]

{ #category : 'reading' }
CSLReferenceReader >> read: aDictionary [

	| reference |
	reference := CSLReference new.
	reference id: (aDictionary at: 'id' ifAbsent: [ CSLError signalProblem: 'A reference has no id' ]) asString.
	aDictionary at: 'type' ifPresent: [ :type | type ifNotNil: [ reference type: type ] ].
	aDictionary keysAndValuesDo: [ :key :value |
		(#( 'id' 'type' ) includes: key) ifFalse: [ self read: value as: (self variableNamed: key) in: reference ] ].
	readsNoteVariables ifTrue: [ self readNoteOf: reference ].
	^ reference
]

{ #category : 'reading' }
CSLReferenceReader >> read: aValue as: aVariable in: aReference [
	"An empty value is the same as no value."

	| kind value |
	aValue ifNil: [ ^ self ].
	kind := CSLVocabulary kindOfVariable: aVariable.
	value := kind = #names
		         ifTrue: [ self namesFrom: aValue of: aVariable in: aReference ]
		         ifFalse: [
				         kind = #date
					         ifTrue: [ self dateFrom: aValue of: aVariable in: aReference ]
					         ifFalse: [ self textFrom: aValue ] ].
	(value isNil or: [ value isEmpty ]) ifFalse: [ aReference at: aVariable put: value ]
]

{ #category : 'reading' }
CSLReferenceReader >> readAll: aCollection [
	"Read a list of dictionaries, as a JSON parser makes them."

	^ aCollection collect: [ :each | self read: each ] as: Array
]

{ #category : 'reading' }
CSLReferenceReader >> readAllFrom: aString [

	| data |
	data := [ STONJSON fromString: aString ]
		        on: STONReaderError
		        do: [ :error | CSLError signalProblem: 'The references are not valid JSON: ' , error messageText ].
	data isDictionary ifTrue: [ data := { data } ].
	^ self readAll: data
]

{ #category : 'reading' }
CSLReferenceReader >> readNoteOf: aReference [
	"Each line of the note that is a known variable and a value gives a variable that the reference does not have."

	(aReference at: 'note') ifNotNil: [ :note |
			note linesDo: [ :line |
					| colon |
					colon := line indexOf: $:.
					colon > 1 ifTrue: [
						self
							readNoteValue: (line copyFrom: colon + 1 to: line size) trimBoth
							as: (line copyFrom: 1 to: colon - 1) trimBoth
							in: aReference ] ] ]
]

{ #category : 'reading' }
CSLReferenceReader >> readNoteValue: aString as: aVariable in: aReference [

	| kind |
	kind := (CSLVocabulary kindOfVariable: aVariable) ifNil: [ ^ self ].
	aString isEmpty ifTrue: [ ^ self ].
	kind = #names ifTrue: [
			| parts |
			parts := (aString splitOn: '||') collect: [ :each | each trimBoth ].
			^ aReference at: aVariable put: ((aReference at: aVariable) ifNil: [ #(  ) ]) , { (parts size = 1
					   ifTrue: [ CSLName literal: aString ]
					   ifFalse: [ CSLName family: parts first given: parts second ]) } ].
	(aReference includes: aVariable) ifTrue: [ ^ self ].
	aReference at: aVariable put: (kind = #date
			 ifTrue: [ CSLDate fromString: aString ]
			 ifFalse: [ aString ])
]

{ #category : 'reading' }
CSLReferenceReader >> readsNoteVariables: aBoolean [

	readsNoteVariables := aBoolean
]

{ #category : 'reading' }
CSLReferenceReader >> signalProblem: aString with: aVariable in: aReference [

	^ CSLError signalProblem: ('Reference "{1}": the variable "{2}" must be {3}' format: {
				   aReference id.
				   aVariable.
				   aString })
]

{ #category : 'reading' }
CSLReferenceReader >> textFrom: aValue [
	"Lists and objects under a key that CSL does not know are left out."

	aValue isString ifTrue: [ ^ aValue ].
	^ (aValue isNumber or: [ aValue isKindOf: Boolean ]) ifTrue: [ aValue asString ]
]

{ #category : 'reading' }
CSLReferenceReader >> variableNamed: aString [
	"CSL-JSON has older names for two variables."

	aString = 'shortTitle' ifTrue: [ ^ 'title-short' ].
	aString = 'journalAbbreviation' ifTrue: [ ^ 'container-title-short' ].
	^ aString
]
