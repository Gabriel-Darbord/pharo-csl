Class {
	#name : 'CSLTextCaseTest',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLTextCaseTest >> testCapitalize [

	self assert: (self write: 'one two' as: 'capitalize-first') equals: 'One two'.
	self assert: (self write: 'one two' as: 'capitalize-all') equals: 'One Two'
]

{ #category : 'tests' }
CSLTextCaseTest >> testSentence [

	self assert: (self write: 'the History of Pharo' as: 'sentence') equals: 'The History of Pharo'.
	self assert: (self write: 'THE HISTORY' as: 'sentence') equals: 'The history'
]

{ #category : 'tests' }
CSLTextCaseTest >> testTextWithNoCaseStays [

	self assert: (self write: 'the <span class="nocase">sTRANGE</span> word' as: 'uppercase') equals: 'THE sTRANGE WORD'
]

{ #category : 'tests' }
CSLTextCaseTest >> testTitle [

	self assert: (self write: 'a history of the iPad' as: 'title') equals: 'A History of the iPad'.
	self assert: (self write: 'first: the end of' as: 'title') equals: 'First: The End Of'
]

{ #category : 'tests' }
CSLTextCaseTest >> testTitleKeepsCompoundsAndSigns [
	"The d of d'artagnan is a word that stays small."

	self
		assert: (self write: 'one d''artagnan & co' as: 'title')
		equals: ('One d{1}Artagnan & Co' format: { CSLCharacters apostrophe }).
	self assert: (self write: 'an in-depth look' as: 'title') equals: 'An In-Depth Look'
]

{ #category : 'tests' }
CSLTextCaseTest >> testUpperAndLower [

	self assert: (self write: 'One' as: 'uppercase') equals: 'ONE'.
	self assert: (self write: 'One' as: 'lowercase') equals: 'one'
]

{ #category : 'tests' }
CSLTextCaseTest >> write: aString as: aCase [

	| output |
	output := CSLRichTextParser parse: aString.
	CSLTextCase apply: aCase to: output language: 'en'.
	^ output asPlainString
]
