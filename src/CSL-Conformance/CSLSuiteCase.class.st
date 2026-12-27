"
I am one file of the official test suite of CSL (https://github.com/citation-style-language/test-suite). Its sections give a style, references and citations, and the text that they must become.

	(CSLSuiteCase fromFile: file) resultWith: CSLLibrary default
"
Class {
	#name : 'CSLSuiteCase',
	#superclass : 'Object',
	#instVars : [
		'name',
		'sections',
		'document',
		'citations'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLSuiteCase class >> fromFile: aFileReference [

	^ self name: aFileReference basenameWithoutExtension contents: aFileReference contents
]

{ #category : 'instance creation' }
CSLSuiteCase class >> name: aString contents: aText [

	^ self new
		  setName: aString contents: aText;
		  yourself
]

{ #category : 'private' }
CSLSuiteCase >> citeFrom: aDictionary [

	| cite |
	cite := CSLCite id: (aDictionary at: 'id') asString.
	aDictionary at: 'locator' ifPresent: [ :value | cite locator: value asString ].
	aDictionary at: 'label' ifPresent: [ :value | cite label: value ].
	aDictionary at: 'prefix' ifPresent: [ :value | cite prefix: value ].
	aDictionary at: 'suffix' ifPresent: [ :value | cite suffix: value ].
	aDictionary at: 'suppress-author' ifPresent: [ :value | cite hidesAuthor: value = true ].
	aDictionary at: 'near-note' ifPresent: [ :value | cite isNearNote: value = true ].
	aDictionary at: 'first-reference-note-number' ifPresent: [ :value | cite firstNoteNumber: value ].
	aDictionary
		at: 'position'
		ifPresent: [ :value | cite position: (#( #first #subsequent #ibid #ibidWithLocator ) at: value asInteger + 1) ].
	^ cite
]

{ #category : 'private' }
CSLSuiteCase >> citeItems [
	"Without a list of citations, one citation names all references in the order of the bibliography. These citations do not know each other, so their positions are the ones that the test gives."

	| lists |
	lists := (self jsonAt: 'CITATION-ITEMS') ifNil: [ { (document entries collect: [ :each | { ('id' -> each id) } asDictionary ]) } ].
	lists do: [ :each |
			| cites |
			cites := each collect: [ :item | self citeFrom: item ].
			cites do: [ :cite | cite fixPosition: cite position ].
			document add: (CSLCitation withAll: cites) ]
]

{ #category : 'accessing' }
CSLSuiteCase >> expected [

	^ sections at: 'RESULT'
]

{ #category : 'private' }
CSLSuiteCase >> includedIds [
	"The last list of BIBENTRIES is the state that the test looks at."

	^ (self jsonAt: 'BIBENTRIES') ifNil: [ self inputIds ] ifNotNil: [ :lists | lists last collect: [ :each | each asString ] ]
]

{ #category : 'accessing' }
CSLSuiteCase >> input [
	"A few references have no id. Their place in the list plays its part."

	| input |
	input := self jsonAt: 'INPUT'.
	input withIndexDo: [ :each :index | each at: 'id' ifAbsentPut: [ 'item-' , index asString ] ].
	^ input
]

{ #category : 'accessing' }
CSLSuiteCase >> inputIds [
	"Two references with the same id are one."

	^ (self input collect: [ :each | (each at: 'id') asString ] as: OrderedCollection) removeDuplicates
]

{ #category : 'accessing' }
CSLSuiteCase >> jsonAt: aString [

	^ sections at: aString ifPresent: [ :text | STONJSON fromString: text ] ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLSuiteCase >> mode [
	"Answer 'citation' or 'bibliography'."

	^ (sections at: 'MODE') trimBoth
]

{ #category : 'accessing' }
CSLSuiteCase >> name [

	^ name
]

{ #category : 'private' }
CSLSuiteCase >> resultOfSteps [
	"Each step sets one citation between the ones before and after it. The result marks what the last step changed."

	| steps current changed |
	steps := self jsonAt: 'CITATIONS'.
	steps allButLast do: [ :each | self runStep: each ].
	changed := document citationsChangedBy: [ current := self runStep: steps last ].
	self mode = 'bibliography' ifTrue: [ ^ document bibliography ].
	^ String lf join: (document citations withIndexCollect: [ :each :index |
				   '{1}[{2}] {3}' format: {
						   ((each == current or: [ changed includes: each ])
							    ifTrue: [ '>>' ]
							    ifFalse: [ '..' ]).
						   (index - 1).
						   (document textOf: each) } ])
]

{ #category : 'running' }
CSLSuiteCase >> resultWith: aLibrary [

	| style |
	style := CSLStyle fromString: (sections at: 'CSL').
	document := CSLSuiteDocument style: style locale: (aLibrary localeFor: style defaultLanguage).
	document
		format: CSLHTMLFormat new;
		isLinking: false;
		addReferences: ((CSLReferenceReader new
				  readsNoteVariables: true;
				  yourself) readAll: self input).
	citations := Dictionary new.
	(sections includesKey: 'CITATIONS') ifTrue: [ ^ self resultOfSteps ].
	document include: self includedIds.
	self citeItems.
	^ self mode = 'bibliography'
		  ifTrue: [ document bibliography ]
		  ifFalse: [ String lf join: document citationTexts ]
]

{ #category : 'private' }
CSLSuiteCase >> runStep: anArray [
	"The array has a citation, and pairs of an id and a note number for the ones before it and after it. After the step the document has these citations and no other one."

	| description id citation order |
	description := anArray first.
	id := description at: 'citationID' ifAbsent: [ 'step-' , citations size asString ].
	citation := CSLCitation withAll: ((description at: 'citationItems') collect: [ :each | self citeFrom: each ]).
	citation noteNumber: ((description at: 'properties' ifAbsent: [ Dictionary new ]) at: 'noteIndex' ifAbsent: [ 0 ]).
	citations at: id put: citation.
	order := anArray second , { {
		         id.
		         citation noteNumber } } , anArray third.
	document citations do: [ :each | document remove: each ].
	order do: [ :pair | document add: ((citations at: pair first) noteNumber: pair second) ].
	^ citation
]

{ #category : 'initialization' }
CSLSuiteCase >> setName: aString contents: aText [
	"A section stands between the lines '>>=== NAME ===>>' and '<<=== NAME ===<<'."

	| current lines |
	name := aString.
	sections := Dictionary new.
	aText lines do: [ :line |
			current
				ifNil: [
						(line beginsWith: '>>=') ifTrue: [
								current := line select: [ :each | each isLetter or: [ each = $- ] ].
								lines := OrderedCollection new ] ]
				ifNotNil: [
						(line beginsWith: '<<=')
							ifTrue: [
									sections at: current put: (String lf join: lines).
									current := nil ]
							ifFalse: [ lines add: line ] ] ]
]
