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
	(aValue isDictionary and: [ self isDate: aValue ]) ifFalse: [ self signalProblem: 'a date' with: aVariable in: aReference ].
	^ CSLDate fromDictionary: aValue
]

{ #category : 'private' }
CSLReferenceReader >> idIn: aDictionary [
	"Some programs give numbers to their references."

	| id |
	id := (aDictionary at: 'id' ifAbsent: [ nil ]) ifNil: [ CSLError signalProblem: 'A reference has no id' ].
	(id isString or: [ id isNumber ]) ifFalse: [ CSLError signalProblem: 'The id of a reference must be a text or a number' ].
	^ id asString
]

{ #category : 'initialization' }
CSLReferenceReader >> initialize [

	super initialize.
	readsNoteVariables := false
]

{ #category : 'reading' }
CSLReferenceReader >> isDate: aDictionary [
	"Whether the date has parts of the right form: a list with the numbers of one date, or a list of one or two such lists."

	| parts |
	(#( 'raw' 'literal' 'season' ) allSatisfy: [ :key | self isPlainValue: (aDictionary at: key ifAbsent: [ nil ]) ]) ifFalse: [
		^ false ].
	parts := (aDictionary at: 'date-parts' ifAbsent: [ nil ]) ifNil: [ ^ true ].
	^ (self isDateParts: parts) or: [ parts isArray and: [ parts allSatisfy: [ :each | each isNil or: [ self isDateParts: each ] ] ] ]
]

{ #category : 'testing' }
CSLReferenceReader >> isDatePart: anObject [
	"Some programs write the numbers as texts."

	anObject isString ifFalse: [ ^ anObject isNil or: [ anObject isNumber ] ].
	^ anObject trimBoth isEmpty or: [ anObject trimBoth asInteger isNotNil ]
]

{ #category : 'testing' }
CSLReferenceReader >> isDateParts: anObject [
	"Whether it is a list such as 2024, 12, 24."

	^ anObject isArray and: [ anObject allSatisfy: [ :each | self isDatePart: each ] ]
]

{ #category : 'reading' }
CSLReferenceReader >> isName: aDictionary [
	"Whether each part of the name is a text or missing."

	^ CSLName textKeys allSatisfy: [ :key |
			  | part |
			  part := aDictionary at: key ifAbsent: [ nil ].
			  part isNil or: [ part isString ] ]
]

{ #category : 'reading' }
CSLReferenceReader >> isPlainValue: anObject [

	^ anObject isNil or: [ anObject isString or: [ anObject isNumber ] ]
]

{ #category : 'reading' }
CSLReferenceReader >> namesFrom: aValue of: aVariable in: aReference [

	| names |
	(aValue isArray and: [ aValue allSatisfy: [ :each | each isDictionary and: [ self isName: each ] ] ]) ifFalse: [
		self signalProblem: 'a list of names' with: aVariable in: aReference ].
	names := aValue collect: [ :each | CSLName fromDictionary: each ].
	^ names reject: #isEmpty
]

{ #category : 'reading' }
CSLReferenceReader >> read: aDictionary [

	| reference |
	aDictionary isDictionary ifFalse: [
		CSLError signalProblem: 'A reference must be an object with an id, and not ' , aDictionary printString ].
	reference := CSLReference new.
	reference id: (self idIn: aDictionary).
	(aDictionary at: 'type' ifAbsent: [ nil ]) ifNotNil: [ :type |
			type isString ifFalse: [ self signalProblem: 'a text' with: 'type' in: reference ].
			reference type: type ].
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

	(aCollection isCollection and: [ aCollection isString not and: [ aCollection isDictionary not ] ]) ifFalse: [
		CSLError signalProblem: 'The references must be a list of objects' ].
	^ aCollection collect: [ :each | self read: each ] as: Array
]

{ #category : 'reading' }
CSLReferenceReader >> readAllFrom: aString [

	| data |
	data := [ STONJSON fromString: aString ]
		        on: STONReaderError
		        do: [ :error | CSLError signalProblem: 'The references are not valid JSON: ' , error messageText ].
	^ self readAll: (data isDictionary
			   ifTrue: [ { data } ]
			   ifFalse: [ data ])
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
