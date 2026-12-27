Class {
	#name : 'CSLReferenceReaderTest',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-References',
	#package : 'CSL-Tests',
	#tag : 'References'
}

{ #category : 'asserting' }
CSLReferenceReaderTest >> assertProblemOf: aVariable with: aString is: aProblem [

	self
		should: [ self readValue: aString of: aVariable ]
		raise: CSLError
		withExceptionDo: [ :error | self assert: error problem equals: aProblem ]
]

{ #category : 'tests' }
CSLReferenceReaderTest >> read: aString [

	^ (CSLReferenceReader readAllFrom: aString) first
]

{ #category : 'fixture' }
CSLReferenceReaderTest >> readValue: aString of: aVariable [
	"Read the reference ""a"" with one variable, whose value is given in JSON."

	^ self read: (String streamContents: [ :stream | stream << '[{"id":"a","' << aVariable << '":' << aString << '}]' ])
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testADateOfOnlyOneList [

	#( '{"date-parts":[2020,5]}' '{"date-parts":["2020","5"]}' '{"date-parts":[[2020,5]]}' ) do: [ :date |
		self assert: ((self readValue: date of: 'issued') at: 'issued') equals: (CSLDate fromString: '2020-05') ]
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testAReferenceNeedsAnId [

	self should: [ self read: '[{"type":"book"}]' ] raise: CSLError
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testAWrongValueInsideADateOrAName [

	#( '{"date-parts":"2020"}' '{"date-parts":[[[2020]]]}' '{"date-parts":[{}]}' '{"date-parts":[["soon"]]}'
	   '{"date-parts":[[2020]],"season":{}}' '{"raw":[]}' ) do: [ :date |
		self assertProblemOf: 'issued' with: date is: 'Reference "a": the variable "issued" must be a date' ].
	#( '[{"family":5}]' '[{"family":"Doe","suffix":3}]' '[{"literal":[]}]' '[null]' ) do: [ :names |
		self assertProblemOf: 'author' with: names is: 'Reference "a": the variable "author" must be a list of names' ]
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testAWrongValueNamesTheReferenceAndTheVariable [

	self
		should: [ self read: '[{"id":"a","author":"Doe"}]' ]
		raise: CSLError
		withExceptionDo: [ :error | self assert: error problem equals: 'Reference "a": the variable "author" must be a list of names' ].
	self
		should: [ self read: '[{"id":"a","issued":[1]}]' ]
		raise: CSLError
		withExceptionDo: [ :error | self assert: error problem equals: 'Reference "a": the variable "issued" must be a date' ]
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testBrokenJSONIsAnError [

	self should: [ self read: '[{"id":' ] raise: CSLError
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testEmptyValuesAreNoValues [

	| reference |
	reference := self read: '[{"id":"a","title":"","author":[],"issued":{"date-parts":[]},"page":null,"custom":{"a":1}}]'.
	self assertEmpty: reference variables
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testNullInsideADateOrANameIsNoValue [

	| reference |
	reference := self read:
		             '[{"id":"a","author":[{"literal":null,"family":"Doe","given":""}],"issued":{"raw":null,"literal":null},"accessed":{"date-parts":[null]},"submitted":{"date-parts":[[null]]}}]'.
	self assert: reference variables keys asArray equals: #( 'author' ).
	self assert: (reference at: 'author') first family equals: 'Doe'.
	self assert: (reference at: 'author') first given equals: nil
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testOlderNamesOfVariables [

	| reference |
	reference := self read: '[{"id":"a","shortTitle":"T","journalAbbreviation":"J.","event":"E"}]'.
	self assert: (reference at: 'title-short') equals: 'T'.
	self assert: (reference at: 'container-title-short') equals: 'J.'.
	self assert: (reference at: 'event-title') equals: 'E'
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testReadsEachKindOfVariable [

	| reference |
	reference := self read:
		             '[{"id":7,"type":"book","title":"A Book","volume":3,"author":[{"family":"Doe","given":"Jane"}],"issued":{"date-parts":[[2024]]}}]'.
	self assert: reference id equals: '7'.
	self assert: reference type equals: 'book'.
	self assert: (reference at: 'title') equals: 'A Book'.
	self assert: (reference at: 'volume') equals: '3'.
	self assert: (reference at: 'author') equals: { (CSLName family: 'Doe' given: 'Jane') }.
	self assert: (reference at: 'issued') equals: (CSLDate year: 2024)
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testTheReferencesAreAListOfObjects [

	#( 'null' '5' '"a"' '[1]' '[null]' '[[]]' '[{"id":null}]' '[{"id":[1]}]' '[{"id":"a","type":5}]' ) do: [ :source |
		self should: [ CSLReferenceReader readAllFrom: source ] raise: CSLError ].
	self assert: (self read: '{"id":7}') id equals: '7'
]

{ #category : 'tests' }
CSLReferenceReaderTest >> testVariablesInTheNoteAreReadOnlyOnDemand [

	| json reference |
	json := '[{"id":"a","title":"T","note":"original-date: 1850\nreviewed-author: Hall || W.C.\ntitle: Other\nhello: x"}]'.
	self deny: ((self read: json) includes: 'original-date').
	reference := (CSLReferenceReader new
		              readsNoteVariables: true;
		              readAllFrom: json) first.
	self assert: (reference at: 'original-date') equals: (CSLDate year: 1850).
	self assert: (reference at: 'reviewed-author') equals: { (CSLName family: 'Hall' given: 'W.C.') }.
	self assert: (reference at: 'title') equals: 'T'.
	self deny: (reference includes: 'hello')
]
