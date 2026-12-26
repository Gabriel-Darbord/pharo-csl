"
I write the list of the names of one variable: which of them are shown, in which order the parts of each one stand, how much of the given names is written, and what goes between them, such as ""and"" or ""et al."".
"
Class {
	#name : 'CSLNameWriter',
	#superclass : 'Object',
	#instVars : [
		'names',
		'context',
		'nameElement',
		'etAlElement',
		'options'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'instance creation' }
CSLNameWriter class >> sortTextOf: someNames options: aNameOptions in: aContext [
	"Answer a text that sorts like the names when a sort key asks for a variable."

	^ (self
		   write: someNames
		   with: nil
		   options: aNameOptions
		   in: aContext) asPlainString
]

{ #category : 'instance creation' }
CSLNameWriter class >> write: someNames with: aNamesElement options: aNameOptions in: aContext [

	^ self new
		  setNames: someNames
		  element: aNamesElement
		  options: aNameOptions
		  context: aContext;
		  output
]

{ #category : 'private' }
CSLNameWriter >> addEndTo: outputs after: aCount [
	"The list is cut after so many names: write the last one, or et al."

	| term |
	(options writesLastOf: names size after: aCount) ifTrue: [
			outputs
				add: (context isSorting
						 ifTrue: [ self textBefore: names size of: aCount ]
						 ifFalse: [ self ellipsis ]);
				add: (self outputAt: names size).
			^ self ].
	context isSorting ifTrue: [ ^ self ].
	term := (etAlElement outputIn: context) ifNil: [ ^ self ].
	outputs
		add: (CSLOutputText string: ((self usesDelimiterAfter: aCount before: 'et-al')
						  ifTrue: [ options delimiter ]
						  ifFalse: [ self spaceBefore: term asPlainString ]));
		add: term
]

{ #category : 'private' }
CSLNameWriter >> around: outputs [

	^ CSLOutputGroup with: (nameElement enclose: (CSLOutputGroup withAll: outputs))
]

{ #category : 'private' }
CSLNameWriter >> ellipsis [
	"What stands for the names between the first ones and the last one."

	^ CSLOutputText string:
		  (String streamContents: [ :stream | stream << options delimiter << CSLCharacters ellipsis asString << ' ' ])
]

{ #category : 'private' }
CSLNameWriter >> format: aPartName texts: someStrings [
	"Write each text with the decorations and the text case of a part of the name."

	| part outputs |
	part := nameElement partNamed: aPartName.
	outputs := self outputsOf: someStrings.
	part ifNotNil: [ outputs := outputs collect: [ :each | part decorate: each in: context ] ].
	^ self join: outputs
]

{ #category : 'private' }
CSLNameWriter >> givenOf: aName [
	"Answer the given name as it is shown, or nil. A level of 1 shows initials where the style asks for them, and 2 shows the whole name. A person with one name only has it in full."

	| level |
	aName family isEmptyOrNil ifTrue: [ ^ aName given ].
	level := context expansion levelOf: aName.
	(aName given isEmptyOrNil or: [ level = 0 and: [ options form = 'short' ] ]) ifTrue: [ ^ nil ].
	(level >= 2 or: [ options initialMark isNil or: [ aName isLatinLike not ] ]) ifTrue: [ ^ aName given ].
	^ CSLInitials new
		  mark: options initialMark;
		  shortensWords: options shortensGivenNames;
		  keepsHyphen: context style keepsHyphenOfInitials;
		  write: aName given
]

{ #category : 'private' }
CSLNameWriter >> invertedOutputOf: aName given: aString [
	"A particle that stands after the given name still looks like the family name."

	| isDemoted |
	isDemoted := context style demotion = 'display-and-sort'.
	^ (CSLOutputGroup withAll: {
				   (self part: 'family' around: (self format: 'family' texts: {
									     (isDemoted ifFalse: [ aName nonDroppingParticle ]).
									     aName family })).
				   (self part: 'given' around: (self join: {
									     (self format: 'given' texts: {
												      aString.
												      aName droppingParticle }).
									     (self format: 'family' texts: { (isDemoted ifTrue: [ aName nonDroppingParticle ]) }) })).
				   (CSLRichTextParser parse: (aName suffix ifNil: [ '' ])) })
		  delimiter: options sortSeparator;
		  yourself
]

{ #category : 'testing' }
CSLNameWriter >> isJoined: aString [

	| last |
	last := aString last.
	(CSLCharacters isSpace: last) ifTrue: [ ^ true ].
	^ last = CSLCharacters apostrophe or: [ last = $' or: [ last = $- and: [ aString first isLowercase ] ] ]
]

{ #category : 'private' }
CSLNameWriter >> join: someOutputs [
	"Put a space between the texts, but none after a particle that ends with an apostrophe or a hyphen."

	| shown outputs |
	shown := someOutputs reject: #isBlank.
	shown size = 1 ifTrue: [ ^ shown first ].
	outputs := OrderedCollection new.
	shown
		do: [ :each | outputs add: each ]
		separatedBy: [ (self isJoined: outputs last asPlainString) ifFalse: [ outputs add: (CSLOutputText string: ' ') ] ].
	^ CSLOutputGroup withAll: outputs
]

{ #category : 'writing' }
CSLNameWriter >> output [

	| count outputs |
	count := options shownCountOf: names size isSubsequent: context isSubsequent added: (context addedNamesFor: options).
	count = 0 ifTrue: [
			^ CSLOutputGroup new
				  children: #(  );
				  role: #nameList;
				  yourself ].
	outputs := OrderedCollection new.
	1 to: count do: [ :index |
			index > 1 ifTrue: [ outputs add: (self textBefore: index of: count) ].
			outputs add: (self outputAt: index) ].
	count < names size ifTrue: [ self addEndTo: outputs after: count ].
	^ (self around: outputs)
		  role: #nameList;
		  yourself
]

{ #category : 'private' }
CSLNameWriter >> outputAt: anInteger [
	"The decorations of the element <name> hold for each name, and not for what stands between the names."

	| name output |
	name := names at: anInteger.
	output := context isSorting
		          ifTrue: [ self sortOutputOf: name ]
		          ifFalse: [
				          name isLiteral
					          ifTrue: [ self part: 'family' around: (self format: 'family' texts: { name literal }) ]
					          ifFalse: [ self outputOf: name at: anInteger ] ].
	^ (CSLNamesOutput with: (nameElement decorate: output in: context))
		  names: { name };
		  role: #person;
		  yourself
]

{ #category : 'private' }
CSLNameWriter >> outputOf: aName at: anInteger [

	| given |
	given := self givenOf: aName.
	aName hasStaticOrdering ifTrue: [ ^ self staticOutputOf: aName given: given ].
	(given isNil and: [ options form = 'short' ]) ifTrue: [
			^ self part: 'family' around: (self format: 'family' texts: {
						   aName nonDroppingParticle.
						   aName family }) ].
	^ (options isInvertedAt: anInteger)
		  ifTrue: [ self invertedOutputOf: aName given: given ]
		  ifFalse: [ self plainOutputOf: aName given: given ]
]

{ #category : 'private' }
CSLNameWriter >> outputsOf: someStrings [

	^ someStrings reject: #isEmptyOrNil thenCollect: [ :each | CSLRichTextParser parse: each ]
]

{ #category : 'private' }
CSLNameWriter >> part: aPartName around: anOutput [

	anOutput isBlank ifTrue: [ ^ anOutput ].
	^ (nameElement partNamed: aPartName) ifNil: [ anOutput ] ifNotNil: [ :part | part enclose: anOutput ]
]

{ #category : 'private' }
CSLNameWriter >> plainOutputOf: aName given: aString [
	"The text around the family name encloses the particles too, but the dropping one looks like the given name."

	| family |
	family := self join: {
			          (self format: 'given' texts: { aName droppingParticle }).
			          (self format: 'family' texts: {
					           aName nonDroppingParticle.
					           aName family }) }.
	aName suffix isEmptyOrNil ifFalse: [
			family := (CSLOutputGroup withAll: {
						           family.
						           (CSLRichTextParser parse: aName suffix) })
				          delimiter: (aName hasCommaSuffix
						           ifTrue: [ ', ' ]
						           ifFalse: [ ' ' ]);
				          yourself ].
	^ self join: {
			  (self part: 'given' around: (self format: 'given' texts: { aString })).
			  (self part: 'family' around: family) }
]

{ #category : 'initialization' }
CSLNameWriter >> setNames: someNames element: aNamesElement options: aNameOptions context: aContext [

	names := someNames.
	nameElement := aNamesElement ifNil: [ CSLNameElement new ] ifNotNil: [ aNamesElement nameElement ].
	etAlElement := aNamesElement ifNil: [ CSLEtAlElement new ] ifNotNil: [ aNamesElement etAlElement ].
	options := aNameOptions.
	context := aContext
]

{ #category : 'private' }
CSLNameWriter >> sortOutputOf: aName [
	"The parts are separated by a character that sorts before every letter, also when a part is missing."

	| parts |
	aName isLiteral ifTrue: [ ^ CSLRichTextParser parse: aName literal ].
	parts := context style demotion = 'never'
		         ifTrue: [
				         {
					         {
						         aName nonDroppingParticle.
						         aName family }.
					         { aName droppingParticle } } ]
		         ifFalse: [
				         {
					         { aName family }.
					         {
						         aName droppingParticle.
						         aName nonDroppingParticle } } ].
	options form = 'short' ifFalse: [
			parts := parts , {
				         { (self givenOf: aName) }.
				         { aName suffix } } ].
	^ CSLOutputText string:
		  ((String with: Character tab) join: (parts collect: [ :each | (self join: (self outputsOf: each)) asPlainString ])) trimRight
]

{ #category : 'private' }
CSLNameWriter >> spaceBefore: aString [
	"Answer a space, or an empty text before a Chinese or Japanese term."

	^ (aString isNotEmpty and: [ aString first codePoint between: 16r2E80 and: 16r9FFF ])
		  ifTrue: [ '' ]
		  ifFalse: [ ' ' ]
]

{ #category : 'private' }
CSLNameWriter >> staticOutputOf: aName given: aString [
	"The family name comes first and no comma follows it."

	^ (CSLOutputGroup withAll: {
				   (self part: 'family' around: (self format: 'family' texts: {
									     aName nonDroppingParticle.
									     aName family })).
				   (self part: 'given' around: (self format: 'given' texts: { aString })) })
		  delimiter: (aName isLatinLike ifTrue: [ ' ' ]);
		  yourself
]

{ #category : 'private' }
CSLNameWriter >> textBefore: anInteger of: aCount [
	"Answer what stands before the name at this place, in a list that shows so many names."

	| delimiter conjunction |
	context isSorting ifTrue: [ ^ CSLOutputText string: (String with: Character tab) ].
	delimiter := options delimiter.
	(anInteger < aCount or: [ aCount < names size or: [ options conjunction isNil ] ]) ifTrue: [ ^ CSLOutputText string: delimiter ].
	conjunction := options conjunction = 'symbol'
		               ifTrue: [ context locale termNamed: 'and' symbolIfNone: '&' ]
		               ifFalse: [ context locale term: 'and' ].
	(conjunction isNotEmpty and: [ CSLCharacters isSpace: conjunction last ]) ifFalse: [
		conjunction := (self spaceBefore: conjunction) , conjunction , (self spaceBefore: conjunction) ].
	(self usesDelimiterAfter: anInteger - 1 before: 'last') ifFalse: [ ^ CSLOutputText string: conjunction ].
	^ CSLOutputText string: delimiter , conjunction trimLeft
]

{ #category : 'testing' }
CSLNameWriter >> usesDelimiterAfter: aCount before: aName [
	"The name of an organization is never inverted."

	^ options
		  usesDelimiterAfter: aCount
		  before: aName
		  isInverted: ((names at: aCount) isLiteral not and: [ options isInvertedAt: aCount ])
]
