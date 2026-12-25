"
I am one element of a style that writes something. My subclasses answer their output, or nil, to #contentIn:. I add what most elements share: the change of case, the decorations, the quotation marks, the texts before and after, and the block.

A subclass says in #rules which attributes its element may have, and reads them in #readFrom:in:.
"
Class {
	#name : 'CSLElement',
	#superclass : 'Object',
	#instVars : [
		'prefix',
		'suffix',
		'decorations',
		'display',
		'textCase',
		'stripsPeriods',
		'isQuoted',
		'delimiter'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLElement class >> affixRules [

	^ {
		  ('prefix' -> #text).
		  ('suffix' -> #text) } asDictionary
]

{ #category : 'rules' }
CSLElement class >> decorationRules [

	^ CSLDecoration attributes collect: [ :each | each keys ]
]

{ #category : 'rules' }
CSLElement class >> delimiterRules [

	^ { ('delimiter' -> #text) } asDictionary
]

{ #category : 'rules' }
CSLElement class >> displayRules [

	^ { ('display' -> #( 'block' 'left-margin' 'right-inline' 'indent' )) } asDictionary
]

{ #category : 'rules' }
CSLElement class >> isLeaf [
	"Whether the element has no elements inside it."

	^ true
]

{ #category : 'rules' }
CSLElement class >> join: aCollection [
	"Answer one dictionary with the rules of all the given ones."

	^ aCollection inject: Dictionary new into: [ :all :each |
			  all
				  addAll: each;
				  yourself ]
]

{ #category : 'rules' }
CSLElement class >> periodRules [

	^ { ('strip-periods' -> #boolean) } asDictionary
]

{ #category : 'rules' }
CSLElement class >> requiredAttributes [

	^ #(  )
]

{ #category : 'rules' }
CSLElement class >> rules [
	"Answer a dictionary from the name of each attribute that the element may have to what it allows: a list of values, or #text, #boolean, #integer, or a kind of variables."

	^ Dictionary new
]

{ #category : 'rules' }
CSLElement class >> termForms [

	^ #( 'long' 'short' 'verb' 'verb-short' 'symbol' )
]

{ #category : 'rules' }
CSLElement class >> textCaseRules [

	^ { ('text-case' -> #( 'lowercase' 'uppercase' 'capitalize-first' 'capitalize-all' 'title' 'sentence' )) } asDictionary
]

{ #category : 'rules' }
CSLElement class >> textRules [
	"What every <text> may have."

	^ self join: {
			  self affixRules.
			  self displayRules.
			  self decorationRules.
			  { ('quotes' -> #boolean) } asDictionary.
			  self periodRules.
			  self textCaseRules }
]

{ #category : 'writing' }
CSLElement >> addOutputTo: aCollection in: aContext [

	(self outputIn: aContext) ifNotNil: [ :output | aCollection add: output ]
]

{ #category : 'writing' }
CSLElement >> contentIn: aContext [
	"Answer what I write without the decorations and the texts around it, or nil."

	^ self subclassResponsibility
]

{ #category : 'writing' }
CSLElement >> decorate: anOutput in: aContext [
	"The decorations and the quotation marks do not hold for the prefix and the suffix."

	stripsPeriods ifTrue: [ anOutput textsDo: [ :each | each string: (each string copyWithout: $.) ] ].
	(textCase isNil or: [ textCase = 'title' and: [ aContext isEnglish not ] ]) ifFalse: [
		CSLTextCase apply: textCase to: anOutput language: (aContext reference at: 'language') ].
	(decorations isEmpty and: [ isQuoted not ]) ifTrue: [ ^ anOutput ].
	^ (CSLOutputGroup with: anOutput)
		  decorations: decorations;
		  isQuoted: isQuoted;
		  yourself
]

{ #category : 'accessing' }
CSLElement >> decorations [

	^ decorations
]

{ #category : 'accessing' }
CSLElement >> delimiter [

	^ delimiter
]

{ #category : 'writing' }
CSLElement >> enclose: anOutput [

	^ self enclose: anOutput with: prefix
]

{ #category : 'writing' }
CSLElement >> enclose: anOutput with: aPrefix [

	| output |
	output := anOutput.
	(aPrefix isEmptyOrNil and: [ suffix isEmptyOrNil ]) ifFalse: [
			output := CSLOutputGroup withAll: {
					          (CSLOutputText string: (aPrefix ifNil: [ '' ])).
					          anOutput.
					          (CSLOutputText string: (suffix ifNil: [ '' ])) } ].
	display ifNotNil: [
			output := (CSLOutputGroup with: output)
				          display: display;
				          yourself ].
	^ output
]

{ #category : 'initialization' }
CSLElement >> initialize [

	super initialize.
	decorations := #(  ).
	stripsPeriods := false.
	isQuoted := false
]

{ #category : 'private' }
CSLElement >> isPage: aVariable in: aContext [

	^ aVariable = 'page' or: [ aVariable = 'locator' and: [ aContext cite label = 'page' ] ]
]

{ #category : 'private' }
CSLElement >> lettersBefore: aString [

	| index |
	index := aString findFirst: [ :each | each isLetter not ].
	^ index = 0
		  ifTrue: [ aString ]
		  ifFalse: [ aString first: index - 1 ]
]

{ #category : 'writing' }
CSLElement >> outputIn: aContext [
	"Answer what I write, with everything around it, or nil."

	^ self wrap: (self contentIn: aContext) in: aContext
]

{ #category : 'testing' }
CSLElement >> placesYearSuffix [
	"Whether I write the variable year-suffix."

	^ false
]

{ #category : 'accessing' }
CSLElement >> prefix [

	^ prefix
]

{ #category : 'writing' }
CSLElement >> rangeFrom: aString to: anotherString variable: aVariable in: aContext with: aBlock [
	"Answer nil when the two numbers have different letters before them: these are two names, as in N110-P5, and not a range."

	| range last mark |
	range := CSLPageRange from: aString to: anotherString.
	(range isNil and: [ (CSLPageRange prefixOf: aString) isNotNil and: [ (CSLPageRange prefixOf: anotherString) isNotNil ] ])
		ifTrue: [ ^ nil ].
	last := (range isNil or: [ aContext style pageRangeFormat isNil or: [ (self isPage: aVariable in: aContext) not ] ])
		        ifTrue: [ aBlock value: anotherString ]
		        ifFalse: [ range lastIn: aContext style pageRangeFormat ].
	mark := aContext locale term: 'page-range-delimiter'.
	^ (aBlock value: aString) , (mark ifEmpty: [ CSLCharacters enDash asString ]) , last
]

{ #category : 'reading' }
CSLElement >> readFrom: anXMLElement in: aReader [
	"Take the attributes over. The reader has checked them."

	prefix := anXMLElement attributeAt: 'prefix'.
	suffix := anXMLElement attributeAt: 'suffix'.
	delimiter := anXMLElement attributeAt: 'delimiter'.
	display := anXMLElement attributeAt: 'display'.
	textCase := anXMLElement attributeAt: 'text-case'.
	stripsPeriods := (anXMLElement attributeAt: 'strip-periods') = 'true'.
	isQuoted := (anXMLElement attributeAt: 'quotes') = 'true'.
	decorations := #( 'font-weight' 'font-style' 'font-variant' 'text-decoration' 'vertical-align' )
		               select: [ :each | anXMLElement hasAttribute: each ]
		               thenCollect: [ :each | CSLDecoration attribute: each value: (anXMLElement attributeAt: each) ]
]

{ #category : 'accessing' }
CSLElement >> stripsPeriods [

	^ stripsPeriods
]

{ #category : 'accessing' }
CSLElement >> suffix [

	^ suffix
]

{ #category : 'accessing' }
CSLElement >> textCase [

	^ textCase
]

{ #category : 'writing' }
CSLElement >> textOfNumber: aNumber variable: aVariable in: aContext with: aBlock [
	"Write the parts of the number with the block, and its marks in the way of the language. For sorting, answer digits of the same length."

	(aContext isSorting and: [ aNumber integerValue isNotNil ]) ifTrue: [ ^ aNumber integerValue printPaddedWith: $0 to: 10 ].
	aNumber isPlural ifFalse: [
			^ aNumber isNumeric
				  ifTrue: [ aBlock value: aNumber parts first ]
				  ifFalse: [ aNumber textWithoutEscapes ] ].
	^ aNumber
		  writeWith: aBlock
		  range: [ :from :to |
				  self
					  rangeFrom: from
					  to: to
					  variable: aVariable
					  in: aContext
					  with: aBlock ]
		  ampersand: (aContext locale termNamed: 'and' symbolIfNone: '&')
]

{ #category : 'enumerating' }
CSLElement >> withAllDo: aBlock [
	"Evaluate the block with me, with the elements inside me, and with those of the macros that I call."

	aBlock value: self
]

{ #category : 'writing' }
CSLElement >> wrap: anOutput in: aContext [

	(anOutput isNil or: [ anOutput isBlank ]) ifTrue: [ ^ nil ].
	^ self enclose: (self decorate: anOutput in: aContext)
]
