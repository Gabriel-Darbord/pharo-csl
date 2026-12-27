"
I name the characters of typography that are hard to tell apart in source code.

	CSLCharacters enDash. "">>> $–""
"
Class {
	#name : 'CSLCharacters',
	#superclass : 'Object',
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'characters' }
CSLCharacters class >> apostrophe [
	"The right single quotation mark, which is also the apostrophe."

	^ Character value: 16r2019
]

{ #category : 'characters' }
CSLCharacters class >> closeQuote [

	^ Character value: 16r201D
]

{ #category : 'characters' }
CSLCharacters class >> ellipsis [

	^ Character value: 16r2026
]

{ #category : 'characters' }
CSLCharacters class >> emDash [

	^ Character value: 16r2014
]

{ #category : 'characters' }
CSLCharacters class >> enDash [

	^ Character value: 16r2013
]

{ #category : 'testing' }
CSLCharacters class >> isPunctuation: aCharacter [
	"Whether the character is a mark and no letter, digit or space. Accents that stand alone belong to letters."

	| code |
	code := aCharacter codePoint.
	code < 256 ifTrue: [ ^ aCharacter isAlphaNumeric not and: [ (self isSpace: aCharacter) not ] ].
	^ (code between: 16r2010 and: 16r2027) or: [ (code between: 16r2030 and: 16r205E) or: [ code between: 16r3001 and: 16r3011 ] ]
]

{ #category : 'testing' }
CSLCharacters class >> isSpace: aCharacter [
	"Whether the character is a space of any width."

	| code |
	code := aCharacter codePoint.
	^ code < 128
		  ifTrue: [ aCharacter isSeparator ]
		  ifFalse: [
		  code = 16rA0 or: [ (code between: 16r2000 and: 16r200A) or: [ code = 16r202F or: [ code = 16r205F or: [ code = 16r3000 ] ] ] ] ]
]

{ #category : 'characters' }
CSLCharacters class >> narrowNoBreakSpace [

	^ Character value: 16r202F
]

{ #category : 'characters' }
CSLCharacters class >> noBreakSpace [

	^ Character value: 16rA0
]

{ #category : 'characters' }
CSLCharacters class >> openQuote [

	^ Character value: 16r201C
]

{ #category : 'characters' }
CSLCharacters class >> openSingleQuote [

	^ Character value: 16r2018
]
