"
I put the cites of one citation together. I group the ones with the same names, leave out what repeats, join numbers and year letters to ranges, and put the delimiters between them: ""(Doe 2000a,b; Smith 1998)"" or ""[1-3, 7]"".

	CSLCitationWriter outputOf: citation in: document
"
Class {
	#name : 'CSLCitationWriter',
	#superclass : 'Object',
	#instVars : [
		'document',
		'citation',
		'area'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLCitationWriter class >> outputOf: aCitation in: aDocument [

	^ self new
		  setCitation: aCitation document: aDocument;
		  output
]

{ #category : 'accessing' }
CSLCitationWriter >> afterCollapseDelimiter [

	^ (area attributeAt: 'after-collapse-delimiter') ifNil: [ self layoutDelimiter ]
]

{ #category : 'collapsing' }
CSLCitationWriter >> canJoin: aPiece to: anotherPiece [
	"Whether two cites differ only in the letter after the year."

	^ aPiece isPlain and: [
			  anotherPiece isPlain and: [
					  aPiece letterOutput isNotNil and: [
						  anotherPiece letterOutput isNotNil and: [ (self textWithoutLetterOf: aPiece) = (self textWithoutLetterOf: anotherPiece) ] ] ] ]
]

{ #category : 'accessing' }
CSLCitationWriter >> collapse [
	"Answer 'citation-number', 'year', 'year-suffix', 'year-suffix-ranged' or nil."

	^ area attributeAt: 'collapse'
]

{ #category : 'collapsing' }
CSLCitationWriter >> collapseGroup: aGroup [
	"Leave the names out after the first cite, then join the letters of equal years."

	aGroup allButFirst do: [ :each | each output: (self pieceOf: each cite hidesNames: true) output ].
	aGroup removeAllSuchThat: [ :each | each fullOutput isBlank ].
	^ self collapsesLetters
		  ifTrue: [ self collapseLettersOf: aGroup ]
		  ifFalse: [ aGroup ]
]

{ #category : 'collapsing' }
CSLCitationWriter >> collapseLettersOf: aGroup [

	| result run |
	result := OrderedCollection new.
	run := OrderedCollection new.
	aGroup do: [ :each |
			(run isEmpty or: [ (self canJoin: each to: run last) not ]) ifTrue: [
					self joinLettersOf: run.
					run := OrderedCollection new.
					result add: each ].
			run add: each ].
	self joinLettersOf: run.
	^ result
]

{ #category : 'collapsing' }
CSLCitationWriter >> collapseNumbersOf: someGroups [

	| ranges |
	ranges := self
		          rangesOf: (someGroups flatCollect: [ :each | each ])
		          following: [ :each :previous | each isPlainNumber and: [ previous isPlainNumber and: [ each follows: previous ] ] ].
	^ ranges collect: [ :each |
			  each first output: (self rangeOutputOf: (each collect: [ :piece | piece output ])).
			  each ]
]

{ #category : 'testing' }
CSLCitationWriter >> collapsesLetters [

	^ self collapsesNames and: [ self collapse ~= 'year' and: [ area isTrue: 'disambiguate-add-year-suffix' ] ]
]

{ #category : 'testing' }
CSLCitationWriter >> collapsesNames [

	^ self collapse isNotNil and: [ self collapsesNumbers not ]
]

{ #category : 'testing' }
CSLCitationWriter >> collapsesNumbers [

	^ self collapse = 'citation-number'
]

{ #category : 'testing' }
CSLCitationWriter >> collapsesToRanges [

	^ self collapse = 'year-suffix-ranged'
]

{ #category : 'joining' }
CSLCitationWriter >> delimiterAfterGroup: aGroup [

	^ (self collapse isNotNil and: [ aGroup size > 1 ])
		  ifTrue: [ self afterCollapseDelimiter ]
		  ifFalse: [ self layoutDelimiter ]
]

{ #category : 'joining' }
CSLCitationWriter >> delimiterFrom: aPiece to: anotherPiece orElse: aBlock [
	"The author of the document can write marks of their own between two cites. The block answers the delimiter of the style."

	anotherPiece cite startsWithMark ifTrue: [ ^ '' ].
	aPiece cite endsWithComma ifTrue: [ ^ ' ' ].
	^ aBlock value
]

{ #category : 'joining' }
CSLCitationWriter >> delimiterInGroupAfter: aPiece [
	"A style can ask for a stronger mark after a locator with after-collapse-delimiter, as in '(Doe 1999, 328; 2000, 475)'."

	^ (self collapsesNames and: [ aPiece cite hasLocator ])
		  ifTrue: [ (area attributeAt: 'after-collapse-delimiter') ifNil: [ self groupDelimiter ] ]
		  ifFalse: [ self groupDelimiter ]
]

{ #category : 'accessing' }
CSLCitationWriter >> groupDelimiter [

	^ (area attributeAt: 'cite-group-delimiter') ifNil: [ ', ' ]
]

{ #category : 'groups' }
CSLCitationWriter >> groups [
	"Answer the pieces in collections with the same names. A group stands where its first cite was."

	| groups |
	(self collapsesNames or: [ (area attributeAt: 'cite-group-delimiter') isNotNil ]) ifFalse: [
		^ self pieces collect: [ :each | OrderedCollection with: each ] ].
	groups := OrderedCollection new.
	self pieces do: [ :each |
			(groups detect: [ :group | self is: each in: group following: groups last ] ifNone: [ groups add: OrderedCollection new ])
				add: each ].
	^ groups
]

{ #category : 'groups' }
CSLCitationWriter >> is: aPiece in: aGroup following: aLastGroup [
	"Two cites without names have nothing in common, unless they are neighbours that differ only in the letter after the year."

	aPiece namesText = aGroup first namesText ifFalse: [ ^ false ].
	^ aPiece namesText isNotEmpty or: [
		  aGroup == aLastGroup and: [ (self textWithoutLetterOf: aPiece) = (self textWithoutLetterOf: aGroup last) ] ]
]

{ #category : 'joining' }
CSLCitationWriter >> joinGroups: someGroups [
	"In a group of numbers the first piece holds the whole range."

	| outputs previous previousGroup |
	outputs := OrderedCollection new.
	someGroups do: [ :group |
			(self collapsesNumbers
				 ifTrue: [ group first: 1 ]
				 ifFalse: [ group ]) do: [ :each |
					previous ifNotNil: [
							outputs add: (CSLOutputText string: (self delimiterFrom: previous to: each orElse: [
											  previousGroup == group
												  ifTrue: [ self delimiterInGroupAfter: previous ]
												  ifFalse: [ self delimiterAfterGroup: previousGroup ] ])) ].
					outputs add: each fullOutput.
					previous := each.
					previousGroup := group ] ].
	^ outputs
]

{ #category : 'collapsing' }
CSLCitationWriter >> joinLettersOf: aRun [
	"Put the letters of the other cites after the letter of the first one."

	| parts letter |
	aRun size < 2 ifTrue: [ ^ self ].
	parts := self collapsesToRanges
		         ifTrue: [
			         self
				         rangesOf: aRun
				         following: [ :each :previous | each entry expansion yearSuffix = (previous entry expansion yearSuffix + 1) ] ]
		         ifFalse: [ aRun collect: [ :each | { each } ] ].
	letter := aRun first letterOutput.
	aRun first output
		replace: letter
		with:
			((CSLOutputGroup withAll: (parts collect: [ :each | self rangeOutputOf: (each collect: [ :piece | piece letterOutput ]) ]))
				 delimiter: self letterDelimiter;
				 yourself)
]

{ #category : 'accessing' }
CSLCitationWriter >> layoutDelimiter [

	^ area layout delimiter ifNil: [ '' ]
]

{ #category : 'accessing' }
CSLCitationWriter >> letterDelimiter [

	^ (area attributeAt: 'year-suffix-delimiter') ifNil: [
		  (area attributeAt: 'cite-group-delimiter') ifNil: [ self layoutDelimiter ] ]
]

{ #category : 'writing' }
CSLCitationWriter >> output [

	| groups outputs |
	groups := self groups.
	self collapsesNames ifTrue: [ groups := groups collect: [ :each | self collapseGroup: each ] ].
	self collapsesNumbers ifTrue: [ groups := self collapseNumbersOf: groups ].
	outputs := self joinGroups: groups.
	^ area layout wrap: (CSLOutputGroup withAll: outputs) in: document newCitationContext
]

{ #category : 'pieces' }
CSLCitationWriter >> pieceOf: aCite hidesNames: aBoolean [

	| context entry |
	entry := document entryAt: aCite id.
	context := document citationContextFor: entry cite: aCite.
	aBoolean ifTrue: [ context hidesNames: true ].
	^ CSLCitePiece cite: aCite entry: entry output: ((area layout contentIn: context) ifNil: [ CSLOutputGroup new children: #(  ) ])
]

{ #category : 'pieces' }
CSLCitationWriter >> pieces [

	| pieces |
	pieces := (document citesOf: citation)
		          collect: [ :each | self pieceOf: each hidesNames: false ]
		          thenReject: [ :each | each fullOutput isBlank ].
	document style isNoteStyle ifTrue: [
			pieces withIndexDo: [ :each :index |
				(each startsWithTerm and: [ self startsSentence: each cite at: index ]) ifTrue: [ each capitalize ] ] ].
	^ pieces
]

{ #category : 'collapsing' }
CSLCitationWriter >> rangeOutputOf: someOutputs [

	someOutputs size = 1 ifTrue: [ ^ someOutputs first ].
	^ CSLOutputGroup withAll: {
			  someOutputs first.
			  (CSLOutputText string: CSLCharacters enDash asString).
			  someOutputs last }
]

{ #category : 'collapsing' }
CSLCitationWriter >> rangesOf: somePieces following: aBlock [
	"Answer collections of neighbours. A range has at least three members, because two are written as well with a delimiter."

	| runs |
	runs := OrderedCollection new.
	somePieces do: [ :each |
			(runs isNotEmpty and: [ aBlock value: each value: runs last last ])
				ifTrue: [ runs last add: each ]
				ifFalse: [ runs add: (OrderedCollection with: each) ] ].
	^ runs flatCollect: [ :each |
			  each size > 2
				  ifTrue: [ { each } ]
				  ifFalse: [ each collect: [ :piece | { piece } ] ] ]
]

{ #category : 'initialization' }
CSLCitationWriter >> setCitation: aCitation document: aDocument [

	citation := aCitation.
	document := aDocument.
	area := aDocument style citation
]

{ #category : 'pieces' }
CSLCitationWriter >> startsSentence: aCite at: anInteger [
	"Whether the first word that the style writes for the cite starts a sentence in the note."

	^ (aCite prefix ifNil: [ '' ]) trimBoth isEmpty
		  ifTrue: [ anInteger = 1 ]
		  ifFalse: [ aCite endsSentenceBeforeMe ]
]

{ #category : 'collapsing' }
CSLCitationWriter >> textWithoutLetterOf: aPiece [

	| entry context |
	entry := aPiece entry copy.
	entry expansion: (entry expansion copy yearSuffix: nil).
	context := (document citationContextFor: entry cite: aPiece cite) hidesNames: true.
	^ (area layout contentIn: context) ifNil: [ '' ] ifNotNil: [ :output | output asPlainString ]
]
