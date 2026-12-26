"
I write the entries of a bibliography one after the other. I replace names that stand in the entry before too, when the style asks for it, and I put the first field of an entry in the margin.

	CSLBibliographyWriter outputsIn: document
"
Class {
	#name : 'CSLBibliographyWriter',
	#superclass : 'Object',
	#instVars : [
		'document',
		'area',
		'previousNames'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLBibliographyWriter class >> outputsIn: aDocument [
	"Answer one output for each entry of the document, or nil for an entry with nothing to write."

	^ self new
		  document: aDocument;
		  outputs
]

{ #category : 'writing' }
CSLBibliographyWriter >> align: somePieces [
	"The first field stands in the margin, and everything else next to it."

	| margin |
	(area attributeAt: 'second-field-align') ifNil: [ ^ somePieces ].
	margin := (CSLOutputGroup with: somePieces first)
		          display: 'left-margin';
		          yourself.
	somePieces size = 1 ifTrue: [ ^ { margin } ].
	^ {
		  margin.
		  ((CSLOutputGroup withAll: somePieces allButFirst)
			   display: 'right-inline';
			   yourself) }
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> countOfSame: someNames as: otherNames [

	| count |
	count := 0.
	[ count < (someNames size min: otherNames size) and: [ (someNames at: count + 1) = (otherNames at: count + 1) ] ] whileTrue: [
		count := count + 1 ].
	^ count
]

{ #category : 'accessing' }
CSLBibliographyWriter >> document: aDocument [

	document := aDocument.
	area := aDocument style bibliography
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> newSubstitute [

	^ CSLOutputText string: self substitute
]

{ #category : 'writing' }
CSLBibliographyWriter >> outputOf: anEntry [

	| context pieces |
	context := document bibliographyContextFor: anEntry.
	pieces := (area layout outputsIn: context) reject: #isBlank.
	pieces ifEmpty: [ ^ nil ].
	self replaceNamesOf: pieces.
	^ area layout wrapBlocks: (self align: pieces) in: context
]

{ #category : 'writing' }
CSLBibliographyWriter >> outputs [

	^ document entries collect: [ :each | self outputOf: each ]
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> replace: aNamesOutput after: aPrevious [
	"The previous names are a collection of names, a text that stands in their place, or nil."

	| names |
	aPrevious ifNil: [ ^ self ].
	names := aNamesOutput names ifEmpty: [ aNamesOutput asPlainString ].
	names isString = aPrevious isString ifFalse: [ ^ self ].
	names isString
		ifTrue: [ names = aPrevious ifTrue: [ aNamesOutput children: { self newSubstitute } ] ]
		ifFalse: [ self replace: aNamesOutput count: (self countOfSame: names as: aPrevious) isSame: names asArray = aPrevious asArray ]
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> replace: aNamesOutput count: anInteger isSame: aBoolean [
	"The integer says how many names are the same from the start."

	| rule count pieces |
	rule := self substituteRule.
	pieces := rule = 'complete-all'
		          ifTrue: [ aNamesOutput allWithRole: #nameList ]
		          ifFalse: [ aNamesOutput persons ].
	count := (rule beginsWith: 'complete')
		         ifTrue: [
				         aBoolean
					         ifTrue: [ pieces size ]
					         ifFalse: [ 0 ] ]
		         ifFalse: [
				         anInteger min: (rule = 'partial-first'
						          ifTrue: [ 1 ]
						          ifFalse: [ pieces size ]) ].
	(pieces first: count) do: [ :each | each children: { self newSubstitute } ]
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> replaceNamesOf: somePieces [
	"Compare the names, not the texts, because 'et al.' can stand for different persons."

	| output names |
	self substitute ifNil: [ ^ self ].
	output := CSLOutputGroup withAll: somePieces.
	names := output firstWithRole: #names.
	names ifNil: [ ^ previousNames := nil ].
	self replace: names after: previousNames.
	previousNames := names names ifEmpty: [ names asPlainString ]
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> substitute [
	"Answer the text that stands for repeated names, or nil."

	^ area attributeAt: 'subsequent-author-substitute'
]

{ #category : 'repeated names' }
CSLBibliographyWriter >> substituteRule [

	^ (area attributeAt: 'subsequent-author-substitute-rule') ifNil: [ 'complete-all' ]
]
