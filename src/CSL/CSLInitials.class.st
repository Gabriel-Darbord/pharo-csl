"
I write a given name with initials. The mark is the attribute initialize-with. When I do not shorten words, I only give the initials that are already there the mark.

	(CSLInitials new mark: '. ') write: 'John Ronald R'  ""J. R. R.""

A word with a small first letter, such as ""de"", is no name and stays.
"
Class {
	#name : 'CSLInitials',
	#superclass : 'Object',
	#instVars : [
		'mark',
		'shortensWords',
		'keepsHyphen',
		'stream'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'private' }
CSLInitials >> addFullWord: aString [

	self trimEnd.
	stream
		space;
		nextPutAll: aString;
		space
]

{ #category : 'private' }
CSLInitials >> addInitialOf: aString [
	"Among words in full and without a mark, an abbreviation such as 'Yu.' needs a space to stay apart from the text before it."

	| initial |
	initial := self initialOf: aString.
	(shortensWords not and: [ mark isEmpty and: [ initial size > 1 and: [ stream contents isNotEmpty ] ] ]) ifTrue: [
			self trimEnd.
			stream space ].
	stream
		nextPutAll: initial;
		nextPutAll: mark
]

{ #category : 'private' }
CSLInitials >> addMarkedWord: aString opening: aTag [
	"The word has a tag in its middle, as in '<b>John</b>-Quiggly'."

	| end |
	end := aString indexOf: $>.
	self addWord: (aString copyUpTo: $<) opening: aTag closing: (aString copyFrom: (aString indexOf: $<) to: end).
	(aString size > end and: [ (aString at: end + 1) = $- ]) ifFalse: [ ^ self addWord: (aString allButFirst: end) ].
	self joinWithHyphen.
	self addWord: (aString allButFirst: end + 1)
]

{ #category : 'private' }
CSLInitials >> addWord: aString [

	| opening closing word |
	opening := self tagsBefore: aString.
	word := aString allButFirst: opening size.
	closing := (word includes: $<)
		           ifTrue: [ self closingTagsOf: word ]
		           ifFalse: [ '' ].
	(closing isEmpty or: [ word endsWith: closing ]) ifFalse: [ ^ self addMarkedWord: word opening: opening ].
	self addWord: (word allButLast: closing size) opening: opening closing: closing
]

{ #category : 'private' }
CSLInitials >> addWord: aString opening: anOpeningTag closing: aClosingTag [

	| parts |
	parts := (aString substrings: '-') reject: #isEmpty.
	parts ifEmpty: [ ^ self ].
	(self isKept: parts first) ifTrue: [ ^ self addFullWord: anOpeningTag , aString , aClosingTag ].
	stream nextPutAll: anOpeningTag.
	parts doWithIndex: [ :each :index |
			(index = 1 or: [ (self firstLetterOf: each) isUppercase ]) ifTrue: [
					index > 1 ifTrue: [ self joinWithHyphen ].
					self addInitialOf: each ] ].
	aClosingTag ifNotEmpty: [
			self trimEnd.
			stream
				nextPutAll: aClosingTag;
				nextPutAll: (mark copyFrom: mark trimRight size + 1 to: mark size) ]
]

{ #category : 'private' }
CSLInitials >> closingTagsOf: aString [

	| start |
	start := aString indexOf: $<.
	^ aString last = $>
		  ifTrue: [ aString allButFirst: start - 1 ]
		  ifFalse: [ aString copyFrom: start to: (aString indexOf: $>) ]
]

{ #category : 'private' }
CSLInitials >> firstLetterOf: aString [

	^ aString detect: #isLetter ifNone: [ aString first ]
]

{ #category : 'private' }
CSLInitials >> initialOf: aString [
	"A word with a full stop is an abbreviation, such as 'Ph.'. Several capitals before small letters are one sound, as in 'TSerendorjiin'. An accent of its own belongs to the letter."

	| size |
	aString last = $. ifTrue: [ ^ aString allButLast ].
	size := (aString findFirst: [ :each | each isUppercase not ]) - 1.
	size > 1 ifTrue: [ ^ (aString first: 1) , (aString copyFrom: 2 to: size) asLowercase ].
	size := 1.
	[ size < aString size and: [ (aString at: size + 1) codePoint between: 16r300 and: 16r36F ] ] whileTrue: [ size := size + 1 ].
	^ aString first: size
]

{ #category : 'initialization' }
CSLInitials >> initialize [

	super initialize.
	mark := '.'.
	shortensWords := true.
	keepsHyphen := true
]

{ #category : 'testing' }
CSLInitials >> isKept: aString [
	"Whether the word is written in full."

	| letter |
	letter := self firstLetterOf: aString.
	(letter isNil or: [ letter isLowercase ]) ifTrue: [ ^ true ].
	^ shortensWords not and: [ aString last ~= $. and: [ aString size > 1 ] ]
]

{ #category : 'private' }
CSLInitials >> joinWithHyphen [

	self trimEnd.
	keepsHyphen
		ifTrue: [ stream nextPut: $- ]
		ifFalse: [ stream nextPutAll: (mark copyFrom: mark trimRight size + 1 to: mark size) ]
]

{ #category : 'accessing' }
CSLInitials >> keepsHyphen: aBoolean [
	"Whether Jean-Luc becomes J.-L. and not J.L."

	keepsHyphen := aBoolean
]

{ #category : 'accessing' }
CSLInitials >> mark: aString [

	mark := aString
]

{ #category : 'accessing' }
CSLInitials >> shortensWords: aBoolean [

	shortensWords := aBoolean
]

{ #category : 'private' }
CSLInitials >> tagsBefore: aString [

	| end |
	end := 0.
	[ end < aString size and: [ (aString at: end + 1) = $< and: [ (aString indexOf: $> startingAt: end + 1) > 0 ] ] ] whileTrue: [
		end := aString indexOf: $> startingAt: end + 1 ].
	^ aString first: end
]

{ #category : 'private' }
CSLInitials >> trimEnd [

	| text |
	text := stream contents trimRight.
	stream := WriteStream on: String new.
	stream nextPutAll: text
]

{ #category : 'private' }
CSLInitials >> wordsOf: aString [
	"A full stop ends a word, as in 'J.R.R.'. A tag such as <b> has no spaces, and a full stop before a closing tag or a hyphen does not end the word."

	| words word characters |
	words := OrderedCollection new.
	word := WriteStream on: String new.
	characters := aString readStream.
	[ characters atEnd ] whileFalse: [
			| character |
			character := characters next.
			character isSeparator ifFalse: [ word nextPut: character ].
			(character isSeparator or: [ character = $. and: [ characters atEnd not and: [ characters peek isLetter ] ] ]) ifTrue: [
					words add: word contents.
					word := WriteStream on: String new ] ].
	words add: word contents.
	^ words reject: #isEmpty
]

{ #category : 'writing' }
CSLInitials >> write: aString [

	stream := WriteStream on: String new.
	(self wordsOf: aString) do: [ :each | self addWord: each ].
	^ stream contents trimBoth
]
