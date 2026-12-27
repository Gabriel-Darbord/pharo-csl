"
I am a text in HTML as a reader sees it: characters, each with its look. Two texts with other tags can look the same, and then they are equal.

	(CSLHTMLText from: '<i>a</i><i>b</i>') = (CSLHTMLText from: '<i>ab</i>'). ""true""

My protocol ""views"" answers copies of me without one property, such as the case of the letters. With them CSLComparison finds out how two texts differ.
"
Class {
	#name : 'CSLHTMLText',
	#superclass : 'Object',
	#instVars : [
		'characters',
		'looks',
		'look',
		'frames'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLHTMLText class >> from: aString [

	^ self new
		  read: aString;
		  yourself
]

{ #category : 'accessing' }
CSLHTMLText class >> views [
	"Answer the name of each property that can differ, with a block that answers a text without it. The encoded characters come first, for the others change them."

	^ {
		  ('address' -> [ :text | text withoutEncodedCharacters ]).
		  ('case' -> [ :text | text withoutCase ]).
		  ('marks' -> [ :text | text withoutMarks ]).
		  ('quotes' -> [ :text | text withoutQuotes ]).
		  ('look' -> [ :text | text withoutLook ]).
		  ('spaces' -> [ :text | text withoutSpaces ]).
		  ('order' -> [ :text | text withoutOrder ]) }
]

{ #category : 'comparing' }
CSLHTMLText >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self species = anObject species and: [ characters = anObject characters and: [ looks = anObject looks ] ]
]

{ #category : 'reading' }
CSLHTMLText >> add: aCharacter look: anArray [

	characters add: aCharacter.
	looks add: anArray
]

{ #category : 'reading' }
CSLHTMLText >> addEdge: aString [
	"The edge of a block is a character that no text has."

	(characters isNotEmpty and: [ characters last = Character space ]) ifTrue: [
			characters removeLast.
			looks removeLast ].
	self add: Character null look: { aString }
]

{ #category : 'reading' }
CSLHTMLText >> characterFrom: aStream [
	"A character can have a number, as in &#38;, or a name, as in &amp;. A sign that stands alone is itself."

	| start name |
	start := aStream position.
	name := aStream upTo: $;.
	(name beginsWith: '#') ifTrue: [ ^ Character value: name allButFirst asInteger ].
	#( 'amp' $& 'lt' $< 'gt' $> 'quot' $" ) pairsDo: [ :each :character | each = name ifTrue: [ ^ character ] ].
	aStream position: start.
	^ $&
]

{ #category : 'accessing' }
CSLHTMLText >> characters [

	^ characters
]

{ #category : 'reading' }
CSLHTMLText >> closeTag [

	| frame |
	frame := frames removeLast.
	look := frame value.
	((frame key beginsWith: 'div') and: [ characters isNotEmpty ]) ifTrue: [ self addEdge: '' ]
]

{ #category : 'reading' }
CSLHTMLText >> endsWithEdge [

	^ characters last = Character null
]

{ #category : 'comparing' }
CSLHTMLText >> hash [

	^ characters hash
]

{ #category : 'initialization' }
CSLHTMLText >> initialize [

	super initialize.
	characters := OrderedCollection new.
	looks := OrderedCollection new.
	look := #(  ).
	frames := OrderedCollection new
]

{ #category : 'reading' }
CSLHTMLText >> lookIn: aTag [
	"Answer the look inside the tag: an array with the value of each property, sorted."

	^ (self propertiesOf: aTag) inject: look into: [ :result :each |
			  | property |
			  property := each copyUpTo: $:.
			  ((result reject: [ :one | (one copyUpTo: $:) = property ])
			   , ((#( 'normal' 'none' 'baseline' ) includes: (each copyAfter: $:))
					    ifTrue: [ #(  ) ]
					    ifFalse: [ { each } ])) sorted ]
]

{ #category : 'accessing' }
CSLHTMLText >> looks [

	^ looks
]

{ #category : 'reading' }
CSLHTMLText >> opensEntry [

	^ frames last key includesSubstring: '"csl-entry"'
]

{ #category : 'reading' }
CSLHTMLText >> propertiesOf: aTag [
	"citeproc-js writes the look 'baseline' without the name of its property. An attribute such as a class says nothing about the look."

	#( 'i' 'font-style:italic' 'em' 'font-style:oblique' 'b' 'font-weight:bold' 'sup' 'vertical-align:sup' 'sub' 'vertical-align:sub' )
		pairsDo: [ :name :property | name = aTag ifTrue: [ ^ { property } ] ].
	(aTag includesSubstring: '"baseline"') ifTrue: [ ^ #( 'vertical-align:baseline' ) ].
	^ (((aTag copyAfter: $") copyUpToLast: $") substrings: ';')
		  collect: [ :each | each copyWithout: Character space ]
		  thenSelect: [ :each | each includes: $: ]
]

{ #category : 'reading' }
CSLHTMLText >> read: aString [

	| source |
	source := aString readStream.
	[ source atEnd ] whileFalse: [
			| character |
			character := source next.
			character = $<
				ifTrue: [ self readTag: (source upTo: $>) ]
				ifFalse: [
						self show: (character = $&
								 ifTrue: [ self characterFrom: source ]
								 ifFalse: [ character ]) ] ].
	self trim.
	characters := characters as: String.
	looks := looks asArray
]

{ #category : 'reading' }
CSLHTMLText >> readTag: aString [

	(aString beginsWith: '/') ifTrue: [ ^ self closeTag ].
	frames addLast: aString -> look.
	(aString beginsWith: 'div') ifTrue: [
			self opensEntry ifFalse: [ self addEdge: aString ].
			^ self ].
	look := self lookIn: aString
]

{ #category : 'views' }
CSLHTMLText >> reject: aBlock [
	"Answer a copy of me without some characters."

	| kept |
	kept := (1 to: characters size) reject: [ :index | aBlock value: (characters at: index) ].
	^ self class new
		  setCharacters: (kept collect: [ :index | characters at: index ] as: String)
		  looks: (kept collect: [ :index | looks at: index ] as: Array);
		  yourself
]

{ #category : 'initialization' }
CSLHTMLText >> setCharacters: aString looks: aCollection [

	characters := aString.
	looks := aCollection
]

{ #category : 'reading' }
CSLHTMLText >> show: aCharacter [
	"Spaces and the ends of lines are one space, and none at the edge of a block."

	aCharacter isSeparator ifFalse: [ ^ self add: aCharacter look: look ].
	(characters isEmpty or: [ characters last = Character space or: [ self endsWithEdge ] ]) ifFalse: [
		self add: Character space look: #(  ) ]
]

{ #category : 'views' }
CSLHTMLText >> smallLetterOf: aCharacter [
	"The large i with a dot of Turkish has no small letter of its own."

	^ aCharacter codePoint = 16r130
		  ifTrue: [ $i ]
		  ifFalse: [ aCharacter asLowercase ]
]

{ #category : 'reading' }
CSLHTMLText >> trim [

	[ characters isNotEmpty and: [ characters last = Character space or: [ self endsWithEdge ] ] ] whileTrue: [
			characters removeLast.
			looks removeLast ]
]

{ #category : 'views' }
CSLHTMLText >> withoutCase [

	^ self class new
		  setCharacters: (characters collect: [ :each | self smallLetterOf: each ]) looks: looks;
		  yourself
]

{ #category : 'views' }
CSLHTMLText >> withoutEncodedCharacters [
	"An address can have %3C in the place of <, and %3E in the place of >."

	| result encoded index |
	result := OrderedCollection new.
	encoded := OrderedCollection new.
	index := 1.
	[ index <= characters size ] whileTrue: [
			| triple |
			triple := characters copyFrom: index to: (index + 2 min: characters size).
			result add: (triple = '%3C'
					 ifTrue: [ $< ]
					 ifFalse: [
							 triple = '%3E'
								 ifTrue: [ $> ]
								 ifFalse: [ characters at: index ] ]).
			encoded add: (looks at: index).
			index := index + ((#( '%3C' '%3E' ) includes: triple)
				          ifTrue: [ 3 ]
				          ifFalse: [ 1 ]) ].
	^ self class new
		  setCharacters: (result as: String) looks: encoded asArray;
		  yourself
]

{ #category : 'views' }
CSLHTMLText >> withoutLook [

	^ self class new
		  setCharacters: characters looks: (Array new: looks size withAll: #(  ));
		  yourself
]

{ #category : 'views' }
CSLHTMLText >> withoutMarks [

	^ self reject: [ :each | '.,;: ' includes: each ]
]

{ #category : 'views' }
CSLHTMLText >> withoutOrder [
	"Answer the words in the order of the alphabet."

	| words |
	words := ((characters collect: [ :each |
			           (CSLCharacters isSpace: each)
				           ifTrue: [ Character space ]
				           ifFalse: [ each ] ]) reject: [ :each | '.,;:()[]' includes: each ]) substrings: ' '.
	^ self class new
		  setCharacters: (' ' join: words sort) looks: #(  );
		  yourself
]

{ #category : 'views' }
CSLHTMLText >> withoutQuotes [

	| marks |
	marks := #( 16r22 16r27 16r2018 16r2019 16r201A 16r201C 16r201D 16r201E 16r2039 16r203A 16rAB 16rBB ).
	^ self reject: [ :each | marks includes: each codePoint ]
]

{ #category : 'views' }
CSLHTMLText >> withoutSpaces [

	^ self reject: [ :each | CSLCharacters isSpace: each ]
]
