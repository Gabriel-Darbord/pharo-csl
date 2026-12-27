"
I read the text of a number variable, such as ""3"", ""2nd"", ""12-15, 18"" or ""Special Issue"". I know whether it is numeric in the sense of CSL, whether it is one number or several, and I write it with the delimiters of a language.

I split the text into parts, with the marks between them: a hyphen, a comma, an ampersand, or a word such as ""and"". A hyphen after a backslash is part of its text.

	(CSLNumber fromString: '12-15, 18') isPlural. "">>> true""
	(CSLNumber fromString: '2nd edition') isNumeric. "">>> false""
"
Class {
	#name : 'CSLNumber',
	#superclass : 'Object',
	#instVars : [
		'source',
		'parts',
		'marks'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'instance creation' }
CSLNumber class >> fromString: aString [

	^ self new
		  parse: aString;
		  yourself
]

{ #category : 'converting' }
CSLNumber class >> roman: anInteger [
	"Answer the number in small roman letters."

	^ anInteger printStringRoman asLowercase
]

{ #category : 'parsing' }
CSLNumber >> addPart: aString [
	"A part may hold two numbers with a word such as 'and' between them."

	| words |
	words := aString substrings: ' '.
	(words size = 3 and: [
			 (#( 'and' 'et' 'und' 'y' 'e' 'en' 'to' ) includes: words second) and: [
				 (self isNumberPart: words first) and: [ self isNumberPart: words third ] ] ])
		ifTrue: [
				parts
					add: words first;
					add: words third.
				marks add: words second ]
		ifFalse: [ parts add: aString trimBoth ]
]

{ #category : 'accessing' }
CSLNumber >> integerValue [
	"Answer the first number, or nil."

	| part |
	part := parts first.
	^ (self isNumberPart: part) ifTrue: [ (self withoutLetters: part) asInteger ]
]

{ #category : 'testing' }
CSLNumber >> isCounted: aString [

	^ (aString anySatisfy: #isDigit) or: [ self isRomanPart: aString ]
]

{ #category : 'testing' }
CSLNumber >> isMark: aCharacter [

	^ ('-,&' includes: aCharacter) or: [ aCharacter = CSLCharacters enDash ]
]

{ #category : 'testing' }
CSLNumber >> isNumberPart: aString [
	"Whether the text is a number, perhaps with letters before and after it, as in 'D2' or '2nd'."

	^ (aString anySatisfy: #isDigit) and: [
		  (aString allSatisfy: #isAlphaNumeric) and: [ (self withoutLetters: aString) allSatisfy: #isDigit ] ]
]

{ #category : 'testing' }
CSLNumber >> isNumeric [
	"Whether I hold only numbers, which can have letters around them, and marks between them."

	^ parts allSatisfy: [ :each | self isNumberPart: each ]
]

{ #category : 'testing' }
CSLNumber >> isPlural [
	"Whether I hold several numbers, arabic or roman."

	^ parts size > 1 and: [ parts allSatisfy: [ :each | self isCounted: each ] ]
]

{ #category : 'testing' }
CSLNumber >> isRangeAt: anInteger [

	^ anInteger <= marks size and: [
		  (marks at: anInteger) = '-' and: [ (self isCounted: (parts at: anInteger)) and: [ self isCounted: (parts at: anInteger + 1) ] ] ]
]

{ #category : 'testing' }
CSLNumber >> isRomanPart: aString [

	^ aString isNotEmpty and: [ aString asLowercase allSatisfy: [ :each | 'ivxlcdm' includes: each ] ]
]

{ #category : 'parsing' }
CSLNumber >> parse: aString [

	| stream part |
	source := aString.
	parts := OrderedCollection new.
	marks := OrderedCollection new.
	stream := aString readStream.
	part := WriteStream on: String new.
	[ stream atEnd ] whileFalse: [
			| character |
			character := stream next.
			(character = $\ and: [ stream peek = $- ])
				ifTrue: [ part nextPut: stream next ]
				ifFalse: [
						(self isMark: character)
							ifFalse: [ part nextPut: character ]
							ifTrue: [
									self addPart: part contents.
									marks add: (character = CSLCharacters enDash
											 ifTrue: [ $- ]
											 ifFalse: [ character ]) asString.
									part := WriteStream on: String new ] ] ].
	self addPart: part contents
]

{ #category : 'accessing' }
CSLNumber >> parts [

	^ parts
]

{ #category : 'accessing' }
CSLNumber >> source [

	^ source
]

{ #category : 'private' }
CSLNumber >> textOfMark: aMark ampersand: aString [

	aMark = '-' ifTrue: [ ^ aMark ].
	aMark = ',' ifTrue: [ ^ ', ' ].
	aMark = '&' ifTrue: [ ^ String streamContents: [ :stream | stream << ' ' << aString << ' ' ] ].
	^ String streamContents: [ :stream | stream << ' ' << aMark << ' ' ]
]

{ #category : 'accessing' }
CSLNumber >> textWithoutEscapes [

	^ source copyReplaceAll: '\-' with: '-'
]

{ #category : 'private' }
CSLNumber >> withoutLetters: aString [

	^ aString copyFrom: (aString findFirst: #isDigit) to: (aString findLast: #isDigit)
]

{ #category : 'writing' }
CSLNumber >> writeWith: aBlock range: aRangeBlock ampersand: aString [
	"Answer my text. The first block writes one part. The second one receives the two parts of a range and answers how both are written with their delimiter, or nil to leave the hyphen."

	| index |
	^ String streamContents: [ :stream |
			  index := 1.
			  [ index <= parts size ] whileTrue: [
					  | range |
					  range := (self isRangeAt: index) ifTrue: [ aRangeBlock value: (parts at: index) value: (parts at: index + 1) ].
					  range ifNil: [ stream nextPutAll: (aBlock value: (parts at: index)) ] ifNotNil: [
							  stream nextPutAll: range.
							  index := index + 1 ].
					  index <= marks size ifTrue: [ stream nextPutAll: (self textOfMark: (marks at: index) ampersand: aString) ].
					  index := index + 1 ] ]
]
