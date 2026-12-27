"
I visit the value of a field of Citezen and answer its text as the file has it, with braces and commands. I join the parts of a value such as {jan # "" 5""} and replace the names of @string by their texts. A name that nobody defined stands for itself.
"
Class {
	#name : 'CSLBibTeXValue',
	#superclass : 'Object',
	#instVars : [
		'output'
	],
	#category : 'CSL-Citezen',
	#package : 'CSL-Citezen'
}

{ #category : 'visiting' }
CSLBibTeXValue class >> sourceOf: aCZField [

	^ self new sourceOf: aCZField
]

{ #category : 'visiting' }
CSLBibTeXValue >> sourceOf: aCZField [

	^ String streamContents: [ :stream |
			  output := stream.
			  aCZField dispatchVisitor: self ]
]

{ #category : 'visiting' }
CSLBibTeXValue >> visitCompositeValue: aCZValue [

	aCZValue do: [ :each | each acceptVisitor: self ]
]

{ #category : 'visiting' }
CSLBibTeXValue >> visitInteger: aCZValue [

	output print: aCZValue notExpanded
]

{ #category : 'visiting' }
CSLBibTeXValue >> visitMacroReference: aCZValue [

	| field |
	field := aCZValue lookupMacroAt: aCZValue notExpanded asLowercase asSymbol.
	field isUndefined
		ifTrue: [ output nextPutAll: aCZValue notExpanded ]
		ifFalse: [ field dispatchVisitor: self ]
]

{ #category : 'visiting' }
CSLBibTeXValue >> visitPeople: aCZValue [
	"The parser can give the names of a field as a composite value."

	self visitString: aCZValue
]

{ #category : 'visiting' }
CSLBibTeXValue >> visitString: aCZValue [

	output nextPutAll: aCZValue notExpanded
]
