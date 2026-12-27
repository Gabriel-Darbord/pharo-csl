"
I split the names of a BibTeX field by its rules: ' and ' separates people, and a name has the form 'First von Last', 'von Last, First' or 'von Last, Jr, First'. What stands in braces is not split, so {ACM Group} is one name. I answer the names in the CSL-JSON form.

	CSLBibTeXNames read: 'Ludwig van Beethoven and {ACM Group}'

Citezen splits names too, but it loses a part of a name with two commas, and the braces.
"
Class {
	#name : 'CSLBibTeXNames',
	#superclass : 'Object',
	#category : 'CSL-Citezen',
	#package : 'CSL-Citezen'
}

{ #category : 'reading' }
CSLBibTeXNames class >> read: aString [

	^ self new read: aString
]

{ #category : 'private' }
CSLBibTeXNames >> family: aFamily given: aGiven suffix: aSuffix [
	"The particles stay in the family name here. The reader of CSL-JSON takes them off."

	| name |
	name := { ('family' -> (CSLLaTeXReader read: aFamily)) } asDictionary.
	aGiven ifNotEmpty: [ name at: 'given' put: (CSLLaTeXReader read: aGiven) ].
	aSuffix ifNotNil: [ name at: 'suffix' put: (CSLLaTeXReader read: aSuffix) ].
	^ name
]

{ #category : 'private' }
CSLBibTeXNames >> isSmall: aWord [

	^ aWord isNotEmpty and: [ aWord first isLowercase ]
]

{ #category : 'private' }
CSLBibTeXNames >> nameFrom: someWords [

	| parts |
	(someWords size = 1 and: [ (someWords first beginsWith: '{') and: [ (someWords first beginsWith: '{\') not ] ]) ifTrue: [
		^ { ('literal' -> (CSLLaTeXReader read: someWords first)) } asDictionary ].
	someWords asArray = #( 'others' ) ifTrue: [ ^ { ('literal' -> 'others') } asDictionary ].
	parts := self split: (String space join: someWords) at: [ :each | each = $, ].
	parts size = 1 ifTrue: [ ^ self nameWithoutComma: someWords ].
	^ self family: parts first given: parts last suffix: (parts size > 2 ifTrue: [ parts second ])
]

{ #category : 'private' }
CSLBibTeXNames >> nameWithoutComma: someWords [
	"The family name starts at the first word with a small letter, or is the last word."

	| start |
	start := someWords findFirst: [ :each | self isSmall: each ].
	start = 0 ifTrue: [ start := someWords size ].
	^ self
		  family: (String space join: (someWords copyFrom: start to: someWords size))
		  given: (String space join: (someWords first: start - 1))
		  suffix: nil
]

{ #category : 'reading' }
CSLBibTeXNames >> read: aString [

	| people |
	people := OrderedCollection with: OrderedCollection new.
	(self split: aString at: [ :each | each isSeparator ]) do: [ :word |
			word asLowercase = 'and'
				ifTrue: [ people add: OrderedCollection new ]
				ifFalse: [ people last add: word ] ].
	^ (people reject: #isEmpty) collect: [ :words | self nameFrom: words ] as: Array
]

{ #category : 'private' }
CSLBibTeXNames >> split: aString at: aBlock [
	"Answer the parts between the characters that the block accepts, but not inside braces."

	| parts depth part |
	parts := OrderedCollection new.
	part := String new writeStream.
	depth := 0.
	aString do: [ :each |
			each = ${ ifTrue: [ depth := depth + 1 ].
			each = $} ifTrue: [ depth := depth - 1 ].
			(depth = 0 and: [ aBlock value: each ])
				ifTrue: [
						parts add: part contents.
						part := String new writeStream ]
				ifFalse: [ part nextPut: each ] ].
	parts add: part contents.
	^ (parts collect: [ :each | each trimBoth ]) reject: #isEmpty
]
