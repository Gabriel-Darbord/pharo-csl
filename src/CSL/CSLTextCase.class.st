"
I change the case of the texts in a tree of output, as the text-case attribute of a style asks. I look at all the texts as one, because a word can be half in italic, and I leave alone the texts that keep their case.

In title case each small word gets a large first letter, except the stop words of CSL, such as ""of"", which stay small unless they come first, last or after a colon. A word that already has a large letter stays as it is.

	| output |
	output := CSLOutputText string: 'a history of the iPad'.
	CSLTextCase apply: 'title' to: output language: 'en'.
	output asPlainString. "">>> 'A History of the iPad'""
"
Class {
	#name : 'CSLTextCase',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'kept',
		'language'
	],
	#classInstVars : [
		'stopWords'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'applying' }
CSLTextCase class >> apply: aName to: anOutput language: aString [
	"The name is a value of text-case. Title case is for English only: the caller checks this."

	self new
		setLanguage: aString;
		apply: aName to: anOutput
]

{ #category : 'class initialization' }
CSLTextCase class >> reset [

	stopWords := nil
]

{ #category : 'data' }
CSLTextCase class >> stopWords [
	"The stop words of one word in the CSL schema."

	^ stopWords ifNil: [
			  stopWords := #( 'a' 'across' 'afore' 'after' 'against' 'along' 'alongside' 'amid' 'amidst' 'among' 'amongst' 'an' 'and' 'anenst'
			                  'apropos' 'apud' 'around' 'as' 'aside' 'astride' 'at' 'athwart' 'atop' 'barring' 'before' 'behind' 'below'
			                  'beneath' 'beside' 'besides' 'between' 'beyond' 'but' 'by' 'c' 'ca' 'circa' 'd''' 'de' 'despite' 'down'
			                  'during' 'et' 'except' 'for' 'forenenst' 'from' 'given' 'in' 'inside' 'into' 'lest' 'like' 'modulo' 'near'
			                  'next' 'nor' 'notwithstanding' 'of' 'off' 'on' 'onto' 'or' 'out' 'over' 'per' 'plus' 'pro' 'qua' 'sans'
			                  'since' 'so' 'than' 'the' 'through' 'throughout' 'thru' 'thruout' 'till' 'to' 'toward' 'towards' 'under'
			                  'underneath' 'until' 'unto' 'up' 'upon' 'v.' 'van' 'versus' 'via' 'vis-a-vis' 'von' 'vs.' 'whereas' 'with'
			                  'within' 'without' 'yet' ) asSet.
			  stopWords ]
]

{ #category : 'private' }
CSLTextCase >> addWordFrom: aStart to: anEnd to: aCollection [
	"The start is nil when only marks stand between two spaces. What starts with a sign, such as &, is no word that can change."

	aStart ifNil: [ ^ self ].
	(characters at: aStart) isAlphaNumeric ifTrue: [ aCollection add: (self withoutLastMarks: (aStart to: anEnd)) ]
]

{ #category : 'applying' }
CSLTextCase >> apply: aName to: anOutput [

	| start |
	self readTextsOf: anOutput.
	characters ifEmpty: [ ^ self ].
	aName = 'lowercase' ifTrue: [ self lowercase ].
	aName = 'uppercase' ifTrue: [ self uppercase ].
	aName = 'capitalize-first' ifTrue: [ self capitalizeFirst ].
	aName = 'capitalize-all' ifTrue: [ self capitalizeAll ].
	aName = 'sentence' ifTrue: [ self sentenceCase ].
	aName = 'title' ifTrue: [ self titleCase ].
	start := 1.
	anOutput textsDo: [ :each |
			| size |
			size := each string size.
			each string: (characters copyFrom: start to: start + size - 1).
			start := start + size ]
]

{ #category : 'private' }
CSLTextCase >> at: anInteger put: aCharacter [
	"The string becomes a wide one when the character needs it."

	(characters at: anInteger) = aCharacter ifFalse: [ characters at: anInteger put: aCharacter ]
]

{ #category : 'cases' }
CSLTextCase >> capitalize: anInterval isEdge: isEdge [

	| word |
	word := characters copyFrom: anInterval first to: anInterval last.
	((self isStopWord: word) and: [ (self isBeforeHyphen: anInterval) not ]) ifTrue: [
			isEdge ifTrue: [ ^ self raise: anInterval first ].
			(self isAfterSentence: anInterval) ifTrue: [ ^ self ].
			^ word allButFirst = word allButFirst asLowercase ifTrue: [ self lower: anInterval first ] ].
	(word size > 1 and: [ self isSmall: anInterval ]) ifTrue: [ self raise: anInterval first ]
]

{ #category : 'cases' }
CSLTextCase >> capitalizeAll [

	self wordIntervals do: [ :each | (self isSmall: each) ifTrue: [ self raise: each first ] ]
]

{ #category : 'cases' }
CSLTextCase >> capitalizeFirst [

	self wordIntervals ifNotEmpty: [ :words | (self isSmall: words first) ifTrue: [ self raise: words first first ] ]
]

{ #category : 'testing' }
CSLTextCase >> isAfterColon: anInterval [

	^ self lastMarkBefore: anInterval isOneOf: ':?!'
]

{ #category : 'testing' }
CSLTextCase >> isAfterSentence: anInterval [

	^ self lastMarkBefore: anInterval isOneOf: '.'
]

{ #category : 'testing' }
CSLTextCase >> isApostrophe: aCharacter [

	^ aCharacter = $' or: [ aCharacter = $` or: [ aCharacter = CSLCharacters apostrophe ] ]
]

{ #category : 'testing' }
CSLTextCase >> isBeforeHyphen: anInterval [
	"Whether the word starts a compound, as in 'pro-environmental'."

	^ (characters at: anInterval last + 1 ifAbsent: [ nil ]) = $- and: [
		  (characters at: anInterval first - 1 ifAbsent: [ nil ]) ~= $- ]
]

{ #category : 'testing' }
CSLTextCase >> isSmall: anInterval [
	"Whether the word has no large letter, and none of its letters keeps its case."

	^ anInterval noneSatisfy: [ :index | (kept at: index) or: [ (characters at: index) isUppercase ] ]
]

{ #category : 'testing' }
CSLTextCase >> isSpace: aCharacter [

	^ CSLCharacters isSpace: aCharacter
]

{ #category : 'testing' }
CSLTextCase >> isStopWord: aString [

	^ self class stopWords includes: aString asLowercase
]

{ #category : 'testing' }
CSLTextCase >> isWordEdge: aCharacter [
	"Whether the character stands between two words. The parts of a compound with a hyphen are words of their own."

	^ (self isSpace: aCharacter) or: [
		  aCharacter = $/ or: [ aCharacter = $- or: [ aCharacter codePoint between: 16r2010 and: 16r2015 ] ] ]
]

{ #category : 'testing' }
CSLTextCase >> lastMarkBefore: anInterval isOneOf: aString [
	"Whether one of the marks and a space stand before the word."

	| index |
	index := anInterval first - 1.
	[ index > 0 and: [ (self isSpace: (characters at: index)) not and: [ (characters at: index) isAlphaNumeric not ] ] ] whileTrue: [
		index := index - 1 ].
	[ index > 0 and: [ self isSpace: (characters at: index) ] ] whileTrue: [ index := index - 1 ].
	^ index > 0 and: [ index < (anInterval first - 1) and: [ aString includes: (characters at: index) ] ]
]

{ #category : 'private' }
CSLTextCase >> lower: anInteger [

	(kept at: anInteger) ifFalse: [ self at: anInteger put: (characters at: anInteger) asLowercase ]
]

{ #category : 'cases' }
CSLTextCase >> lowercase [

	1 to: characters size do: [ :index | self lower: index ]
]

{ #category : 'testing' }
CSLTextCase >> opensWord: aCharacter [
	"Whether the character can stand before the first letter of a word, such as a parenthesis or a quotation mark."

	^ (self isApostrophe: aCharacter) or: [
			  ('([{"<*#~.,:;!?' includes: aCharacter) or: [
				  #( 16r00A1 16r00AB 16r00BB 16r00BF 16r2018 16r201A 16r201C 16r201D 16r201E 16r2039 ) includes: aCharacter codePoint ] ]
]

{ #category : 'private' }
CSLTextCase >> raise: anInteger [

	(kept at: anInteger) ifFalse: [ self at: anInteger put: (self upper: (characters at: anInteger)) ]
]

{ #category : 'private' }
CSLTextCase >> readTextsOf: anOutput [

	kept := OrderedCollection new.
	characters := String streamContents: [ :stream |
			              anOutput textsDo: [ :each |
					              stream nextPutAll: each string.
					              each string size timesRepeat: [ kept add: each keepsCase ] ] ]
]

{ #category : 'cases' }
CSLTextCase >> sentenceCase [
	"A text in large letters gets small ones, but for the first. In any other text only the first word changes."

	| first |
	first := self wordIntervals ifEmpty: [ ^ self ] ifNotEmpty: [ :words | words first ].
	(characters noneSatisfy: #isLowercase) ifTrue: [ first first + 1 to: characters size do: [ :index | self lower: index ] ].
	(self isSmall: first) ifTrue: [ self raise: first first ]
]

{ #category : 'initialization' }
CSLTextCase >> setLanguage: aString [

	language := aString
]

{ #category : 'cases' }
CSLTextCase >> titleCase [

	| words isUppercase |
	words := self wordIntervals.
	isUppercase := words size > 1 and: [ characters noneSatisfy: [ :each | each isLowercase ] ].
	words withIndexDo: [ :word :index |
			isUppercase ifTrue: [ word first + 1 to: word last do: [ :each | self lower: each ] ].
			self capitalize: word isEdge: (index = 1 or: [ index = words size or: [ self isAfterColon: word ] ]) ]
]

{ #category : 'private' }
CSLTextCase >> upper: aCharacter [
	"Turkish and Azerbaijani have a dot on the large i too."

	(aCharacter = $i and: [ language isNotNil and: [ #( 'tr' 'az' ) includes: (language copyUpTo: $-) ] ]) ifTrue: [
		^ Character value: 16r130 ].
	aCharacter codePoint = 16r131 ifTrue: [ ^ $I ].
	^ aCharacter asUppercase
]

{ #category : 'cases' }
CSLTextCase >> uppercase [

	1 to: characters size do: [ :index | self raise: index ]
]

{ #category : 'private' }
CSLTextCase >> withoutLastMarks: anInterval [
	"A full stop after 'v.' and 'vs.' belongs to the word, one at the end of a sentence does not."

	| last |
	last := anInterval last.
	(self isStopWord: (characters copyFrom: anInterval first to: last)) ifTrue: [ ^ anInterval ].
	[ last > anInterval first and: [ (characters at: last) isAlphaNumeric not ] ] whileTrue: [ last := last - 1 ].
	^ anInterval first to: last
]

{ #category : 'private' }
CSLTextCase >> wordIntervals [
	"Answer the interval of each word. A word starts with a letter or a digit, behind its opening marks. The article of French and Italian, as in d'Artagnan, is a word of its own."

	| words start |
	words := OrderedCollection new.
	start := nil.
	characters withIndexDo: [ :each :index |
			(self isWordEdge: each)
				ifTrue: [
						self addWordFrom: start to: index - 1 to: words.
						start := nil ]
				ifFalse: [
						(start isNil and: [ (self opensWord: each) not ]) ifTrue: [ start := index ].
						(start = (index - 1) and: [ (self isApostrophe: each) and: [ (characters at: start) = $d ] ]) ifTrue: [
								self addWordFrom: start to: index to: words.
								start := nil ] ] ].
	self addWordFrom: start to: characters size to: words.
	^ words
]
