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
