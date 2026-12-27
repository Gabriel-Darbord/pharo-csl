"
I hold the attributes that say how a list of names is written. A style can set them on the whole style, on its citation or bibliography, and on one <name> element: the closest one wins.
"
Class {
	#name : 'CSLNameOptions',
	#superclass : 'Object',
	#instVars : [
		'attributes',
		'etAlMin',
		'etAlUseFirst',
		'subsequentMin',
		'subsequentUseFirst',
		'useLast'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'instance creation' }
CSLNameOptions class >> attributeNames [
	"The attributes that a style, its citation and its bibliography hand down to every list of names."

	^ #( 'and' 'delimiter-precedes-et-al' 'delimiter-precedes-last' 'et-al-min' 'et-al-use-first' 'et-al-subsequent-min'
	     'et-al-subsequent-use-first' 'et-al-use-last' 'initialize' 'initialize-with' 'name-as-sort-order' 'sort-separator'
	     'name-delimiter' 'name-form' 'names-delimiter' )
]

{ #category : 'instance creation' }
CSLNameOptions class >> forms [

	^ #( 'long' 'short' 'count' )
]

{ #category : 'instance creation' }
CSLNameOptions class >> inheritedRules [

	^ self rules
		  at: 'names-delimiter' put: #text;
		  at: 'name-delimiter' put: #text;
		  at: 'name-form' put: self forms;
		  yourself
]

{ #category : 'instance creation' }
CSLNameOptions class >> rules [

	| precedes |
	precedes := #( 'contextual' 'always' 'never' 'after-inverted-name' ).
	^ {
		  ('and' -> #( 'text' 'symbol' )).
		  ('delimiter-precedes-et-al' -> precedes).
		  ('delimiter-precedes-last' -> precedes).
		  ('et-al-min' -> #integer).
		  ('et-al-use-first' -> #integer).
		  ('et-al-subsequent-min' -> #integer).
		  ('et-al-subsequent-use-first' -> #integer).
		  ('et-al-use-last' -> #boolean).
		  ('initialize' -> #boolean).
		  ('initialize-with' -> #text).
		  ('name-as-sort-order' -> #( 'first' 'all' )).
		  ('sort-separator' -> #text) } asDictionary
]

{ #category : 'instance creation' }
CSLNameOptions class >> withAll: someDictionaries [
	"Each dictionary has names and values of attributes. A later one wins."

	^ self new
		  setAttributes: (someDictionaries inject: Dictionary new into: [ :all :each |
						   all
							   addAll: each;
							   yourself ]);
		  yourself
]

{ #category : 'accessing' }
CSLNameOptions >> conjunction [
	"Answer 'text', 'symbol' or nil: what stands before the last name."

	^ attributes at: 'and' ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLNameOptions >> delimiter [

	^ attributes at: 'name-delimiter' ifAbsent: [ ', ' ]
]

{ #category : 'accessing' }
CSLNameOptions >> form [

	^ attributes at: 'name-form' ifAbsent: [ 'long' ]
]

{ #category : 'accessing' }
CSLNameOptions >> initialMark [
	"Answer what follows each initial, or nil when given names are written in full."

	^ attributes at: 'initialize-with' ifAbsent: [ nil ]
]

{ #category : 'private' }
CSLNameOptions >> integerAt: aString [

	^ (attributes at: aString ifAbsent: [ ^ nil ]) asInteger
]

{ #category : 'testing' }
CSLNameOptions >> isInvertedAt: anInteger [
	"Whether the family name comes first in the name at this place of the list."

	| order |
	order := attributes at: 'name-as-sort-order' ifAbsent: [ ^ false ].
	^ order = 'all' or: [ anInteger = 1 ]
]

{ #category : 'accessing' }
CSLNameOptions >> namesDelimiter [

	^ attributes at: 'names-delimiter' ifAbsent: [ nil ]
]

{ #category : 'initialization' }
CSLNameOptions >> setAttributes: aDictionary [

	attributes := aDictionary.
	etAlMin := self integerAt: 'et-al-min'.
	etAlUseFirst := self integerAt: 'et-al-use-first'.
	subsequentMin := self integerAt: 'et-al-subsequent-min'.
	subsequentUseFirst := self integerAt: 'et-al-subsequent-use-first'.
	useLast := (attributes at: 'et-al-use-last' ifAbsent: [ 'false' ]) = 'true'
]

{ #category : 'testing' }
CSLNameOptions >> shortensGivenNames [

	^ (attributes at: 'initialize' ifAbsent: [ 'true' ]) = 'true'
]

{ #category : 'accessing' }
CSLNameOptions >> shownCountOf: aCount isSubsequent: aBoolean added: anInteger [
	"Answer how many names of a list are written."

	| min first |
	min := (aBoolean ifTrue: [ subsequentMin ]) ifNil: [ etAlMin ].
	first := (aBoolean ifTrue: [ subsequentUseFirst ]) ifNil: [ etAlUseFirst ].
	(min isNil or: [ first isNil or: [ aCount < min ] ]) ifTrue: [ ^ aCount ].
	^ first + anInteger min: aCount
]

{ #category : 'accessing' }
CSLNameOptions >> sortSeparator [

	^ attributes at: 'sort-separator' ifAbsent: [ ', ' ]
]

{ #category : 'accessing' }
CSLNameOptions >> useFirst [
	"Answer how many names are shown when the list is cut, or nil when it never is."

	^ etAlUseFirst
]

{ #category : 'testing' }
CSLNameOptions >> usesDelimiterAfter: anInteger before: aName isInverted: aBoolean [
	"The name is 'last' or 'et-al', and the number says how many names come before it. The boolean says whether the one right before has its family name first."

	| rule |
	rule := attributes at: 'delimiter-precedes-' , aName ifAbsent: [ 'contextual' ].
	rule = 'contextual' ifTrue: [ ^ anInteger > 1 ].
	rule = 'after-inverted-name' ifTrue: [ ^ aBoolean ].
	^ rule = 'always'
]

{ #category : 'testing' }
CSLNameOptions >> writesLastOf: aCount after: aShownCount [
	"Whether the last name follows the shortened list. At least two names must be missing."

	^ useLast and: [ aCount - aShownCount >= 2 ]
]
