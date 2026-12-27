"
I am one step of the output when it is read from left to right: a text, or the start or the end of a decoration, of quotation marks, of a block or of a link. My kind is #text, or one of #decoration, #quotes, #display and #link, for which there are an opening and a closing token.

In this flat form a full stop and the full stop after it are neighbours, however deep the elements that wrote them.
"
Class {
	#name : 'CSLToken',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'value',
		'step',
		'isLiteral',
		'movedCount'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'instance creation' }
CSLToken class >> close: aKind value: anObject [

	^ self new
		  setStep: #close kind: aKind value: anObject;
		  yourself
]

{ #category : 'instance creation' }
CSLToken class >> open: aKind value: anObject [

	^ self new
		  setStep: #open kind: aKind value: anObject;
		  yourself
]

{ #category : 'instance creation' }
CSLToken class >> text: aString [

	^ self new
		  setStep: #text kind: #text value: aString;
		  yourself
]

{ #category : 'initialization' }
CSLToken >> initialize [

	super initialize.
	isLiteral := false.
	movedCount := 0
]

{ #category : 'testing' }
CSLToken >> isClosing [

	^ step = #close
]

{ #category : 'testing' }
CSLToken >> isDisplay [

	^ kind = #display
]

{ #category : 'testing' }
CSLToken >> isLiteral [
	"Whether my text is what the author of the document wrote around a cite."

	^ isLiteral
]

{ #category : 'accessing' }
CSLToken >> isLiteral: aBoolean [

	isLiteral := aBoolean
]

{ #category : 'testing' }
CSLToken >> isOpening [

	^ step = #open
]

{ #category : 'testing' }
CSLToken >> isQuotes [

	^ kind = #quotes
]

{ #category : 'testing' }
CSLToken >> isText [

	^ step = #text
]

{ #category : 'accessing' }
CSLToken >> kind [

	^ kind
]

{ #category : 'printing' }
CSLToken >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		<< step;
		space;
		<< kind;
		space;
		print: value;
		<< ')'
]

{ #category : 'punctuation' }
CSLToken >> removeMovedMarks [
	"Answer the marks that moved into the quotation, and leave me as I was before."

	| marks |
	marks := value last: movedCount.
	value := value allButLast: movedCount.
	movedCount := 0.
	^ marks
]

{ #category : 'initialization' }
CSLToken >> setStep: aStep kind: aKind value: anObject [

	step := aStep.
	kind := aKind.
	value := anObject
]

{ #category : 'punctuation' }
CSLToken >> takeMark: aCharacter [
	"The mark that follows a quotation moves into it, behind my text."

	value := value copyWith: aCharacter.
	movedCount := movedCount + 1
]

{ #category : 'accessing' }
CSLToken >> value [

	^ value
]

{ #category : 'accessing' }
CSLToken >> value: anObject [

	value := anObject
]
