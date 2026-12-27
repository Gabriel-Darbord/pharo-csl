"
I read the markup that CSL-JSON allows inside a text, such as a title, and answer a tree of output:
- <i>, <b>, <sup>, <sub>, <sc> (or a span with the style font-variant:small-caps);
- <span class=""nocase"">, whose text keeps its case, and <span class=""nodecor"">, whose text has no decoration;
- quotation marks, straight or curly in the English way, which become those of the language, the inner ones where they stand inside others. A single one that has no partner is an apostrophe.
A tag without its partner is written as it is.
	(CSLRichTextParser parse: 'The <i>Homo ""sapiens""</i>') asPlainString. "">>> 'The Homo sapiens'""
"
Class {
	#name : 'CSLRichTextParser',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position',
		'frames',
		'isAffix'
	],
	#classInstVars : [
		'tags'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'testing' }
CSLRichTextParser class >> isSpecial: aCharacter [
	"Whether the character can start a tag, or be a quotation mark."

	| code |
	code := aCharacter codePoint.
	^ code < 128
		  ifTrue: [ '<"''' includes: aCharacter ]
		  ifFalse: [ #( 16r2018 16r2019 16r201C 16r201D ) includes: code ]
]

{ #category : 'parsing' }
CSLRichTextParser class >> parse: aString [

	^ (aString anySatisfy: [ :each | self isSpecial: each ])
		  ifTrue: [ self new parse: aString ]
		  ifFalse: [ CSLOutputText string: aString ]
]

{ #category : 'parsing' }
CSLRichTextParser class >> parseAffix: aString [
	"Answer the output of a text that the author of a document wrote around a cite. The string can be nil."

	| output |
	output := self new
		          isAffix: true;
		          parse: (aString ifNil: [ '' ]).
	output textsDo: [ :each | each isLiteral: true ].
	^ output
]

{ #category : 'class initialization' }
CSLRichTextParser class >> reset [

	tags := nil
]

{ #category : 'data' }
CSLRichTextParser class >> tags [
	"The tags that I know, with the tag that closes each."

	^ tags ifNil: [
			  tags := {
				          ('<i>' -> '</i>').
				          ('<b>' -> '</b>').
				          ('<sup>' -> '</sup>').
				          ('<sub>' -> '</sub>').
				          ('<sc>' -> '</sc>').
				          ('<span class="nocase">' -> '</span>').
				          ('<span class="nodecor">' -> '</span>').
				          ('<span style="font-variant:small-caps;">' -> '</span>').
				          ('<span style="font-variant: small-caps;">' -> '</span>') } ]
]

{ #category : 'parsing' }
CSLRichTextParser >> addText: aString [

	frames last add: (CSLOutputText string: aString)
]

{ #category : 'parsing' }
CSLRichTextParser >> addTextTo: anInteger [

	self addText: (source copyFrom: position to: anInteger).
	position := anInteger + 1
]

{ #category : 'parsing' }
CSLRichTextParser >> canClose: before after: after [

	^ (after isNil or: [ after isAlphaNumeric not ]) and: [ before isNotNil and: [ (self isSpace: before) not ] ]
]

{ #category : 'parsing' }
CSLRichTextParser >> canOpen: before after: after [

	^ (before isNil or: [ (self isSpace: before) or: [ before isAlphaNumeric not and: [ (')]}.,;:!?' includes: before) not ] ] ])
		  and: [ after isNotNil and: [ (self isSpace: after) not ] ]
]

{ #category : 'parsing' }
CSLRichTextParser >> characterAfter [
	"Answer the character at the position, without looking at tags, or nil at the end."

	| index |
	index := position.
	[ index <= source size and: [ (source at: index) = $< ] ] whileTrue: [
			| end |
			end := source indexOf: $> startingAt: index ifAbsent: [ ^ $< ].
			index := end + 1 ].
	^ source at: index ifAbsent: [ nil ]
]

{ #category : 'parsing' }
CSLRichTextParser >> characterBefore [
	"Answer the character before the position, without looking at tags, or nil at the start."

	| index |
	index := position - 1.
	[ index > 0 and: [ (source at: index) = $> ] ] whileTrue: [
			| start |
			start := source lastIndexOf: $< startingAt: index ifAbsent: [ ^ $> ].
			index := start - 1 ].
	^ source at: index ifAbsent: [ nil ]
]

{ #category : 'parsing' }
CSLRichTextParser >> closeLast [

	| closed |
	closed := frames removeLast closed.
	frames last add: closed
]

{ #category : 'parsing' }
CSLRichTextParser >> closeTag: aMark [

	(frames anySatisfy: [ :each | each mark = aMark ]) ifFalse: [ ^ self addText: aMark ].
	[ frames last mark = aMark ] whileFalse: [ self dissolveLast ].
	self closeLast
]

{ #category : 'parsing' }
CSLRichTextParser >> dissolveLast [

	| pieces |
	pieces := frames removeLast dissolved.
	pieces do: [ :each | frames last add: each ]
]

{ #category : 'parsing' }
CSLRichTextParser >> hasOpen: aMark [
	"Whether the quotation mark is open inside the innermost tag."

	frames reverseDo: [ :each |
			each mark = aMark ifTrue: [ ^ true ].
			each isQuote ifFalse: [ ^ false ] ].
	^ false
]

{ #category : 'initialization' }
CSLRichTextParser >> initialize [

	super initialize.
	isAffix := false
]

{ #category : 'accessing' }
CSLRichTextParser >> isAffix: aBoolean [
	"Whether the text comes from the author of a document and not from a reference. Its curly quotation marks stay as they are."

	isAffix := aBoolean
]

{ #category : 'parsing' }
CSLRichTextParser >> isSpace: aCharacter [

	^ CSLCharacters isSpace: aCharacter
]

{ #category : 'parsing' }
CSLRichTextParser >> open: aMark source: aString [

	frames addLast: (CSLRichTextFrame new
			 setMark: aMark source: aString;
			 yourself)
]

{ #category : 'parsing' }
CSLRichTextParser >> openQuote: aCharacter closedBy: anotherCharacter [

	position := position + 1.
	self open: anotherCharacter asString source: aCharacter asString
]

{ #category : 'parsing' }
CSLRichTextParser >> parse: aString [

	source := aString.
	position := 1.
	frames := OrderedCollection with: CSLRichTextFrame new.
	[ position <= source size ] whileTrue: [ self step ].
	[ frames size > 1 ] whileTrue: [ self dissolveLast ].
	^ CSLOutputGroup withAll: frames first children
]

{ #category : 'parsing' }
CSLRichTextParser >> readQuote: aMark closedBy: aClosingMark [
	"The first mark is nil for a character that only closes. Two marks without a text between them are no quotation."

	| before after |
	before := self characterBefore.
	position := position + 1.
	after := self characterAfter.
	((self canClose: before after: after) and: [ (self hasOpen: aClosingMark) and: [ frames last isEmptyQuote not ] ]) ifTrue: [
			[ frames last mark = aClosingMark ] whileFalse: [ self dissolveLast ].
			^ self closeLast ].
	(aMark isNotNil and: [ self canOpen: before after: after ]) ifTrue: [ ^ self open: aClosingMark source: aMark ].
	self addText: (aMark = ''''
			 ifTrue: [ CSLCharacters apostrophe asString ]
			 ifFalse: [ aClosingMark ])
]

{ #category : 'parsing' }
CSLRichTextParser >> readTag [
	"A tag that closes nothing is a text."

	self class tags do: [ :each |
			(source includesSubstring: each key at: position) ifTrue: [
					position := position + each key size.
					^ self open: each value source: each key ].
			(source includesSubstring: each value at: position) ifTrue: [
					position := position + each value size.
					^ self closeTag: each value ] ].
	self addTextTo: position
]

{ #category : 'parsing' }
CSLRichTextParser >> readText [

	| end |
	end := position to: source size do: [ :index |
	       (self class isSpecial: (source at: index)) ifTrue: [ ^ self addTextTo: index - 1 ] ].
	self addTextTo: source size
]

{ #category : 'parsing' }
CSLRichTextParser >> step [

	| character |
	character := source at: position.
	character = $< ifTrue: [ ^ self readTag ].
	('"''' includes: character) ifTrue: [ ^ self readQuote: character asString closedBy: character asString ].
	(isAffix and: [ self class isSpecial: character ]) ifTrue: [ ^ self addTextTo: position ].
	character = CSLCharacters openQuote ifTrue: [ ^ self openQuote: character closedBy: CSLCharacters closeQuote ].
	character = CSLCharacters openSingleQuote ifTrue: [ ^ self openQuote: character closedBy: CSLCharacters apostrophe ].
	(character = CSLCharacters closeQuote or: [ character = CSLCharacters apostrophe ]) ifTrue: [
		^ self readQuote: nil closedBy: character asString ].
	self readText
]
