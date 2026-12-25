"
I am a range of pages, whose last page I can write in the forms of the page-range-format attribute: expanded, minimal, minimal-two, chicago (or chicago-15) and chicago-16. The two pages may share a prefix of letters.

	(CSLPageRange from: '321' to: '328') lastIn: 'minimal'. "">>> '8'""
	(CSLPageRange from: '321' to: '8') lastIn: 'chicago'. "">>> '28'""
"
Class {
	#name : 'CSLPageRange',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'first',
		'last'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'instance creation' }
CSLPageRange class >> from: aString to: anotherString [
	"Answer nil when the texts are not two page numbers with the same prefix."

	| prefix |
	prefix := self prefixOf: aString.
	(prefix isNotNil and: [ prefix = (self prefixOf: anotherString) ]) ifFalse: [ ^ nil ].
	^ self new
		  setPrefix: prefix first: (aString allButFirst: prefix size) last: (anotherString allButFirst: prefix size);
		  yourself
]

{ #category : 'private' }
CSLPageRange class >> prefixOf: aString [
	"Answer what stands before the last digits, as N in N110 and 8n in 8n1564, or nil when the text does not end with a digit."

	| size |
	size := aString findLast: [ :each | each isDigit not ].
	(size = aString size or: [ (aString allSatisfy: #isAlphaNumeric) not ]) ifTrue: [ ^ nil ].
	^ aString first: size
]

{ #category : 'private' }
CSLPageRange >> changedDigits [
	"Answer how many digits at the end of the last page differ from the first page."

	| index |
	index := (1 to: first size) detect: [ :each | (first at: each) ~= (last at: each) ] ifNone: [ first size ].
	^ first size - index + 1
]

{ #category : 'writing' }
CSLPageRange >> lastIn: aFormat [
	"Answer the last page in one of the values of page-range-format."

	aFormat = 'expanded' ifTrue: [ ^ prefix , last ].
	first size = last size ifFalse: [ ^ prefix , last ].
	aFormat = 'minimal' ifTrue: [ ^ self lastWithDigits: 1 ].
	aFormat = 'minimal-two' ifTrue: [ ^ self lastWithDigits: 2 ].
	^ self lastInChicago: aFormat
]

{ #category : 'private' }
CSLPageRange >> lastInChicago: aFormat [
	"After a number below 100 or a multiple of 100, write all the digits. After 101 to 109, 201 to 209 and so on, write only what changes. Otherwise write two digits or more. The 15th edition of the manual writes all four digits when three of them change."

	| number |
	number := first asInteger.
	(number < 100 or: [ number \\ 100 = 0 ]) ifTrue: [ ^ prefix , last ].
	(aFormat ~= 'chicago-16' and: [ first size = 4 and: [ self changedDigits >= 3 ] ]) ifTrue: [ ^ prefix , last ].
	^ self lastWithDigits: (number \\ 100 < 10
			   ifTrue: [ 1 ]
			   ifFalse: [ 2 ])
]

{ #category : 'private' }
CSLPageRange >> lastWithDigits: anInteger [

	^ last last: ((self changedDigits max: anInteger) min: last size)
]

{ #category : 'initialization' }
CSLPageRange >> setPrefix: aPrefix first: aString last: anotherString [
	"A last page that is written short, as in 321-8, is completed."

	prefix := aPrefix.
	first := aString.
	last := anotherString size < aString size
		        ifTrue: [ (aString first: aString size - anotherString size) , anotherString ]
		        ifFalse: [ anotherString ]
]
