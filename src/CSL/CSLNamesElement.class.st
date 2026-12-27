"
I am the element <names>, which writes the names of one or more variables. When there are none, I write my substitute.

	<names variable=""author""><name initialize-with="". ""/><substitute><names variable=""editor""/></substitute></names>
"
Class {
	#name : 'CSLNamesElement',
	#superclass : 'CSLElement',
	#instVars : [
		'variables',
		'nameElement',
		'etAlElement',
		'labelElement',
		'isLabelFirst',
		'substitute',
		'hasOwnChildren'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLNamesElement class >> isLeaf [

	^ false
]

{ #category : 'rules' }
CSLNamesElement class >> requiredAttributes [

	^ #( 'variable' )
]

{ #category : 'rules' }
CSLNamesElement class >> rules [

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self delimiterRules.
			  self displayRules.
			  { ('variable' -> (#list -> CSLVocabulary nameVariables)) } asDictionary }
]

{ #category : 'private' }
CSLNamesElement >> addLabelOf: anAssociation to: anOutput in: aContext [

	| label |
	labelElement ifNil: [ ^ anOutput ].
	aContext isSorting ifTrue: [ ^ anOutput ].
	label := (labelElement outputForRole: anAssociation key count: anAssociation value size in: aContext) ifNil: [ ^ anOutput ].
	^ CSLOutputGroup withAll: (isLabelFirst
			   ifTrue: [
					   {
						   label.
						   anOutput } ]
			   ifFalse: [
					   {
						   anOutput.
						   label } ])
]

{ #category : 'writing' }
CSLNamesElement >> contentIn: aContext [
	"Names that a cite must not repeat are written and then thrown away, so that the variables count as used."

	| output |
	output := (self listsIn: aContext)
		          ifEmpty: [ substitute ifNotNil: [ self substituteIn: aContext ] ]
		          ifNotEmpty: [ :lists | self outputOf: lists in: aContext ].
	output ifNil: [ ^ nil ].
	^ (aContext parentNames isNil and: [ aContext takeHiding ]) ifFalse: [ output ]
]

{ #category : 'accessing' }
CSLNamesElement >> etAlElement [

	^ etAlElement
]

{ #category : 'initialization' }
CSLNamesElement >> initialize [

	super initialize.
	isLabelFirst := false.
	hasOwnChildren := false
]

{ #category : 'testing' }
CSLNamesElement >> isLabelFirst [

	^ isLabelFirst
]

{ #category : 'accessing' }
CSLNamesElement >> labelElement [

	^ labelElement
]

{ #category : 'private' }
CSLNamesElement >> listsIn: aContext [
	"Answer pairs of a term and names. The same persons as editor and as translator are written once, when the language has a term for both."

	| lists |
	lists := OrderedCollection new.
	variables do: [ :each | (aContext namesOf: each) ifNotNil: [ :names | lists add: each -> names ] ].
	aContext parentNames ifNotNil: [ lists do: [ :each | aContext suppress: each key ] ].
	(lists size = 2 and: [
		 (variables copyWithout: 'translator') asArray = #( 'editor' ) and: [ lists first value = lists last value ] ]) ifFalse: [
		^ lists ].
	(labelElement isNotNil and: [ (aContext locale term: 'editortranslator') isEmpty ]) ifTrue: [ ^ lists ].
	^ { ('editortranslator' -> lists first value) }
]

{ #category : 'accessing' }
CSLNamesElement >> nameElement [

	^ nameElement
]

{ #category : 'private' }
CSLNamesElement >> outputOf: someLists in: aContext [
	"Names without children inside a substitute look like the names around it."

	| model options outputs |
	model := (hasOwnChildren or: [ aContext parentNames isNil ])
		         ifTrue: [ self ]
		         ifFalse: [ aContext parentNames ].
	options := aContext nameOptionsFor: model nameElement.
	options form = 'count' ifTrue: [ ^ self outputOfCount: someLists with: options in: aContext ].
	outputs := someLists collect: [ :each |
			           model
				           addLabelOf: each
				           to: (CSLNameWriter
						            write: each value
						            with: model
						            options: options
						            in: aContext)
				           in: aContext ].
	^ (CSLNamesOutput withAll: outputs)
		  names: (someLists flatCollect: [ :each | each value ]);
		  delimiter: (delimiter ifNil: [ options namesDelimiter ]);
		  role: #names;
		  yourself
]

{ #category : 'private' }
CSLNamesElement >> outputOfCount: someLists with: aNameOptions in: aContext [
	"Digits are filled up with zeros for sorting."

	| count |
	count := someLists inject: 0 into: [ :sum :each |
			         sum
			         +
			         (aNameOptions
				          shownCountOf: each value size
				          isSubsequent: aContext isSubsequent
				          added: (aContext addedNamesFor: aNameOptions)) ].
	^ CSLOutputText string: (count printPaddedWith: $0 to: (aContext isSorting
				    ifTrue: [ 6 ]
				    ifFalse: [ 1 ]))
]

{ #category : 'reading' }
CSLNamesElement >> readChild: anXMLElement in: aReader [
	"A label comes before the names only when it stands before an element <name>."

	anXMLElement name = 'name' ifTrue: [
			isLabelFirst := labelElement isNotNil.
			^ nameElement := aReader readElement: anXMLElement ofClass: CSLNameElement ].
	anXMLElement name = 'et-al' ifTrue: [ ^ etAlElement := aReader readElement: anXMLElement ofClass: CSLEtAlElement ].
	anXMLElement name = 'label' ifTrue: [
		^ labelElement := aReader readElement: anXMLElement ofClass: CSLLabelElement rules: CSLLabelElement nameRules ].
	anXMLElement name = 'substitute' ifTrue: [
		^ substitute := aReader readElement: anXMLElement ofClass: CSLSubstituteElement rules: Dictionary new ].
	aReader signalUnexpected: anXMLElement in: 'names'
]

{ #category : 'reading' }
CSLNamesElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	variables := (anXMLElement attributeAt: 'variable') substrings: ' '.
	anXMLElement elements do: [ :each | self readChild: each in: aReader ].
	hasOwnChildren := nameElement isNotNil or: [ etAlElement isNotNil or: [ labelElement isNotNil or: [ substitute isNotNil ] ] ].
	nameElement ifNil: [ nameElement := CSLNameElement new ].
	etAlElement ifNil: [ etAlElement := CSLEtAlElement new ]
]

{ #category : 'private' }
CSLNamesElement >> substituteIn: aContext [
	"A title in the place of the names plays their part when cites are grouped."

	| output |
	output := (aContext substituteFor: self with: [ substitute contentIn: aContext ]) ifNil: [ ^ nil ].
	(output firstWithRole: #names) ifNotNil: [ ^ output ].
	^ (CSLNamesOutput with: output)
		  role: #names;
		  yourself
]

{ #category : 'accessing' }
CSLNamesElement >> variables [

	^ variables
]

{ #category : 'enumerating' }
CSLNamesElement >> withAllDo: aBlock [

	super withAllDo: aBlock.
	substitute ifNotNil: [ substitute withAllDo: aBlock ]
]
