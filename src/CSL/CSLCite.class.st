"
I point to one reference inside a citation, as in ""see Doe 2024, p. 12"": the id of the reference, perhaps a locator with its label, and a text before and after. The label is one of the locators of CSL, such as 'page' or 'chapter'.

The document tells me my position, which is #first, #subsequent, #ibid or #ibidWithLocator, and whether the cite before mine of the same reference is in a note near by.

	(CSLCite id: 'doe2024')
		locator: '12-15';
		prefix: 'see '
"
Class {
	#name : 'CSLCite',
	#superclass : 'Object',
	#instVars : [
		'id',
		'locator',
		'label',
		'prefix',
		'suffix',
		'hidesAuthor',
		'position',
		'isNearNote',
		'firstNoteNumber',
		'isPositionFixed'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLCite class >> id: aString [

	^ self new
		  id: aString;
		  yourself
]

{ #category : 'testing' }
CSLCite >> endsSentenceBeforeMe [
	"Whether the text before me ends with a sentence. A single word with a full stop is taken as an abbreviation, such as 'Cf.'."

	| text |
	text := (prefix ifNil: [ '' ]) trimBoth: [ :each |
		        each isSeparator or: [ each = $" or: [ each = CSLCharacters closeQuote or: [ each = CSLCharacters openQuote ] ] ] ].
	^ text isNotEmpty and: [ ('.!?' includes: text last) and: [ text includes: Character space ] ]
]

{ #category : 'testing' }
CSLCite >> endsWithComma [

	^ suffix isEmptyOrNil not and: [ suffix trimRight endsWith: ',' ]
]

{ #category : 'accessing' }
CSLCite >> firstNoteNumber [
	"Answer the number of the note where the reference is cited first, or nil."

	^ firstNoteNumber
]

{ #category : 'accessing' }
CSLCite >> firstNoteNumber: anInteger [

	firstNoteNumber := anInteger
]

{ #category : 'position' }
CSLCite >> fixPosition: aSymbol [
	"Set the position by hand. A document does not change it then."

	position := aSymbol.
	isPositionFixed := true
]

{ #category : 'testing' }
CSLCite >> hasAffixes [

	^ prefix isEmptyOrNil not or: [ suffix isEmptyOrNil not ]
]

{ #category : 'testing' }
CSLCite >> hasLabelInLocator [
	"Whether the locator has no label but starts with an abbreviated word, as in 'vol. 1, fol. 186'. The word is the label then."

	| word |
	label ifNotNil: [ ^ false ].
	word := (locator ifNil: [ '' ]) copyUpTo: Character space.
	^ word size > 1 and: [ word last = $. and: [ word allButLast allSatisfy: #isLetter ] ]
]

{ #category : 'testing' }
CSLCite >> hasLocator [

	^ locator isEmptyOrNil not
]

{ #category : 'testing' }
CSLCite >> hasSameLocatorAs: aCite [

	^ locator = aCite locator and: [ self label = aCite label ]
]

{ #category : 'testing' }
CSLCite >> hidesAuthor [

	^ hidesAuthor
]

{ #category : 'accessing' }
CSLCite >> hidesAuthor: aBoolean [
	"Leave the names out, as in 'Doe says (2024)'."

	hidesAuthor := aBoolean
]

{ #category : 'accessing' }
CSLCite >> id [

	^ id
]

{ #category : 'accessing' }
CSLCite >> id: aString [

	id := aString
]

{ #category : 'initialization' }
CSLCite >> initialize [

	super initialize.
	hidesAuthor := false.
	position := #first.
	isNearNote := false.
	isPositionFixed := false
]

{ #category : 'testing' }
CSLCite >> isNearNote [

	^ isNearNote
]

{ #category : 'accessing' }
CSLCite >> isNearNote: aBoolean [

	isNearNote := aBoolean
]

{ #category : 'position' }
CSLCite >> isPositionFixed [

	^ isPositionFixed
]

{ #category : 'testing' }
CSLCite >> isSubsequent [

	^ position ~= #first
]

{ #category : 'accessing' }
CSLCite >> label [
	"Answer the kind of locator, which is a page when nobody said otherwise."

	^ label ifNil: [ 'page' ]
]

{ #category : 'accessing' }
CSLCite >> label: aString [
	"The name of the kind of locator in CSL. 'sub verbo' is an older name of 'sub-verbo'."

	label := aString = 'sub verbo'
		         ifTrue: [ 'sub-verbo' ]
		         ifFalse: [ aString ]
]

{ #category : 'accessing' }
CSLCite >> locator [

	^ locator
]

{ #category : 'accessing' }
CSLCite >> locator: aString [

	locator := aString
]

{ #category : 'testing' }
CSLCite >> matchesPosition: aString [
	"The string is one value of the position attribute. An ibid cite is also a subsequent one, and one with a locator is also ibid."

	aString = 'first' ifTrue: [ ^ position = #first ].
	aString = 'subsequent' ifTrue: [ ^ self isSubsequent ].
	aString = 'ibid' ifTrue: [ ^ #( ibid ibidWithLocator ) includes: position ].
	aString = 'ibid-with-locator' ifTrue: [ ^ position = #ibidWithLocator ].
	^ aString = 'near-note' and: [ isNearNote ]
]

{ #category : 'accessing' }
CSLCite >> position [

	^ position
]

{ #category : 'accessing' }
CSLCite >> position: aSymbol [

	position := aSymbol
]

{ #category : 'accessing' }
CSLCite >> prefix [

	^ prefix
]

{ #category : 'accessing' }
CSLCite >> prefix: aString [

	prefix := aString
]

{ #category : 'printing' }
CSLCite >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: id;
		<< ')'
]

{ #category : 'testing' }
CSLCite >> startsWithMark [
	"Whether the text before me starts with a punctuation mark, so that no delimiter is needed."

	^ prefix isEmptyOrNil not and: [ prefix trimLeft isNotEmpty and: [ ',.;:!?' includes: prefix trimLeft first ] ]
]

{ #category : 'accessing' }
CSLCite >> suffix [

	^ suffix
]

{ #category : 'accessing' }
CSLCite >> suffix: aString [

	suffix := aString
]
