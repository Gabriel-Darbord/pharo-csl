"
I write a tree of output as a string in a format. I first lay it out as a list of tokens, then I mend the punctuation where two pieces meet, and last I send each piece to the format.

- Two marks that meet become what a reader expects: one full stop instead of two, ""?"" instead of ""?."".
- Where the locale asks for it, a full stop or a comma after a closing quotation mark moves inside.
- Quotation marks inside quotation marks become the inner ones, and italic markup inside italic text becomes upright.

	CSLOutputWriter write: anOutput locale: aLocale format: CSLHTMLFormat new
"
Class {
	#name : 'CSLOutputWriter',
	#superclass : 'Object',
	#instVars : [
		'locale',
		'format',
		'tokens',
		'quoteDepth',
		'state'
	],
	#classInstVars : [
		'meetings'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'data' }
CSLOutputWriter class >> meetings [
	"What two marks become when they meet at the edge of two pieces: for each first mark, the second ones in the order : . ; ! ? ,"

	^ meetings ifNil: [
			  meetings := Dictionary new.
			  {
				  ($: -> #( ':' ':' ':;' '!' '?' ':,' )).
				  ($. -> #( '.:' '.' '.;' '.!' '.?' '.,' )).
				  ($; -> #( ';' ';' ';' '!' '?' ';,' )).
				  ($! -> #( '!' '!' '!;' '!' '!?' '!,' )).
				  ($? -> #( '?' '?' '?;' '?!' '?' '?,' )).
				  ($, -> #( ',:' ',.' ',;' ',!' ',?' ',' )) } do: [ :each |
				  ':.;!?,' with: each value do: [ :second :result | meetings at: (String with: each key with: second) put: result ] ].
			  meetings ]
]

{ #category : 'class initialization' }
CSLOutputWriter class >> reset [

	meetings := nil
]

{ #category : 'writing' }
CSLOutputWriter class >> write: anOutput locale: aLocale format: aFormat [

	^ self new
		  setLocale: aLocale format: aFormat;
		  write: anOutput
]

{ #category : 'writing' }
CSLOutputWriter >> enter: aToken [
	"Answer what the closing token needs to know."

	| before after |
	aToken isQuotes ifTrue: [ ^ quoteDepth := quoteDepth + 1 ].
	aToken kind = #decoration ifFalse: [ ^ nil ].
	before := state at: aToken value property ifAbsent: [ CSLDecoration normalOf: aToken value property ].
	after := aToken value valueAfter: before.
	state at: aToken value property put: after.
	^ before -> after
]

{ #category : 'punctuation' }
CSLOutputWriter >> mendAfter: aToken before: anotherToken isAfterQuote: isAfterQuote [
	"What the author wrote around a cite keeps its marks where they are."

	| left right meeting |
	left := aToken value.
	right := anotherToken value.
	[ left last = Character space and: [ right isNotEmpty and: [ right first = Character space ] ] ] whileTrue: [
		right := right allButFirst ].
	right ifEmpty: [ ^ anotherToken value: right ].
	meeting := self class meetings at: (String with: left last with: right first) ifAbsent: [ nil ].
	(meeting isNotNil and: [ meeting size = 1 ]) ifTrue: [
			aToken value: left allButLast , meeting.
			right := right allButFirst ].
	(isAfterQuote and: [ locale punctuationInQuote and: [ (aToken isLiteral and: [ anotherToken isLiteral ]) not ] ]) ifTrue: [
			[ right isNotEmpty and: [ '.,!?' includes: right first ] ] whileTrue: [
					aToken takeMark: right first.
					right := right allButFirst ] ].
	anotherToken value: right
]

{ #category : 'punctuation' }
CSLOutputWriter >> mendPunctuation [
	"Look at each text with the one before it. A block starts a new line, and an opening quotation mark stands between two texts, so nothing meets there. A mark that follows a quotation can move into it after it has met the next text."

	| previous quoted isAfterQuote |
	isAfterQuote := false.
	tokens do: [ :each |
			(each isDisplay or: [ each isQuotes and: [ each isOpening ] ]) ifTrue: [
					previous := quoted := nil.
					isAfterQuote := false ].
			(each isQuotes and: [ each isClosing ]) ifTrue: [ isAfterQuote := previous isNotNil ].
			each isText ifTrue: [
					previous ifNotNil: [ self mendAfter: previous before: each isAfterQuote: isAfterQuote ].
					quoted ifNotNil: [ self mendAfter: quoted before: previous isAfterQuote: true ].
					each value isEmpty ifFalse: [
							quoted := (isAfterQuote and: [ each value size = 1 ]) ifTrue: [ previous ].
							previous := each.
							isAfterQuote := false ] ] ]
]

{ #category : 'punctuation' }
CSLOutputWriter >> placeMovedMarks [
	"A mark that moved into a quotation stands right before the closing quotation mark, and does not get the decorations of the last word."

	| marks |
	marks := ''.
	tokens do: [ :each |
			each isText ifTrue: [ marks := marks , each removeMovedMarks ].
			(each isQuotes and: [ each isClosing ]) ifTrue: [
					each value: marks.
					marks := '' ] ]
]

{ #category : 'writing' }
CSLOutputWriter >> quote: aString depth: anInteger [

	| names |
	aString isEmpty ifTrue: [ ^ aString ].
	names := anInteger odd
		         ifTrue: [ #( 'open-quote' 'close-quote' ) ]
		         ifFalse: [ #( 'open-inner-quote' 'close-inner-quote' ) ].
	^ (format text: (locale term: names first)) , aString , (format text: (locale term: names second))
]

{ #category : 'initialization' }
CSLOutputWriter >> setLocale: aLocale format: aFormat [

	locale := aLocale.
	format := aFormat
]

{ #category : 'writing' }
CSLOutputWriter >> write: anOutput [

	tokens := OrderedCollection new.
	anOutput addTokensTo: tokens.
	self
		mendPunctuation;
		placeMovedMarks.
	^ self writeTokens
]

{ #category : 'writing' }
CSLOutputWriter >> write: aString leaving: aToken with: anObject [

	aToken isQuotes ifTrue: [
			quoteDepth := quoteDepth - 1.
			^ self quote: aString , (format text: aToken value) depth: anObject ].
	aToken kind = #decoration ifTrue: [
			state at: aToken value property put: anObject key.
			^ (anObject key = anObject value or: [ aString isEmpty ])
				  ifTrue: [ aString ]
				  ifFalse: [ format perform: anObject value with: aString ] ].
	aString isEmpty ifTrue: [ ^ aString ].
	^ aToken isDisplay
		  ifTrue: [ format block: aString display: aToken value ]
		  ifFalse: [ format link: aString to: aToken value ]
]

{ #category : 'writing' }
CSLOutputWriter >> writeTokens [

	| streams states |
	state := Dictionary new.
	quoteDepth := 0.
	streams := OrderedCollection with: (WriteStream on: String new).
	states := OrderedCollection new.
	tokens do: [ :each |
			each isText ifTrue: [ streams last nextPutAll: (format text: each value) ].
			each isOpening ifTrue: [
					streams addLast: (WriteStream on: String new).
					states addLast: (self enter: each) ].
			each isClosing ifTrue: [
					| content written |
					content := streams removeLast contents.
					written := self write: content leaving: each with: states removeLast.
					streams last nextPutAll: written ] ].
	^ streams first contents
]
