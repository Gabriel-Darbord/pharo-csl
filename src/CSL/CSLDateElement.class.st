"
I am the element <date>. With a form I take the order of the parts from the language and can change how each part looks. Without a form my own parts say everything. In a locale I am such a form.

	<date variable=""issued"" form=""text"" date-parts=""year-month""/>
"
Class {
	#name : 'CSLDateElement',
	#superclass : 'CSLElement',
	#instVars : [
		'variable',
		'form',
		'partNames',
		'parts'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLDateElement class >> isLeaf [

	^ false
]

{ #category : 'rules' }
CSLDateElement class >> localeRules [
	"What a date of a language may have."

	^ self join: {
			  self delimiterRules.
			  self decorationRules.
			  self textCaseRules.
			  { ('form' -> #( 'text' 'numeric' )) } asDictionary }
]

{ #category : 'rules' }
CSLDateElement class >> requiredAttributes [

	^ #( 'variable' )
]

{ #category : 'rules' }
CSLDateElement class >> rules [

	^ self localeRules
		  addAll: self affixRules;
		  addAll: self displayRules;
		  at: 'variable' put: CSLVocabulary dateVariables;
		  at: 'date-parts' put: #( 'year-month-day' 'year-month' 'year' );
		  yourself
]

{ #category : 'writing' }
CSLDateElement >> contentIn: aContext [

	| date output |
	date := aContext dateOf: variable.
	output := date ifNotNil: [ self outputFor: date in: aContext ].
	aContext note: variable hasValue: output isNotNil.
	^ output
]

{ #category : 'accessing' }
CSLDateElement >> form [

	^ form
]

{ #category : 'private' }
CSLDateElement >> namesThatDifferFrom: start to: end [
	"Answer the largest part that differs and the smaller ones."

	start year = end year ifFalse: [ ^ #( 'year' 'month' 'day' ) ].
	(start month = end month and: [ start season = end season ]) ifFalse: [ ^ #( 'month' 'day' ) ].
	^ #( 'day' )
]

{ #category : 'private' }
CSLDateElement >> outputFor: aDate in: aContext [

	| pattern shown output |
	pattern := form ifNil: [ self ] ifNotNil: [ (aContext locale dateWithForm: form) ifNil: [ ^ nil ] ].
	shown := self partsFrom: pattern.
	aContext isSorting ifTrue: [ ^ CSLOutputText string: (self sortTextOf: aDate with: shown) ].
	aDate isLiteral ifTrue: [ ^ self outputForLiteral: aDate literal in: aContext ].
	output := (aDate isRange and: [ aDate isOpenRange not ])
		          ifTrue: [
				          self
					          outputFrom: aDate start
					          to: aDate end
					          with: shown
					          delimiter: pattern delimiter
					          in: aContext ]
		          ifFalse: [
				          self
					          outputForPoint: aDate start
					          with: shown
					          delimiter: pattern delimiter
					          in: aContext ].
	output isBlank ifTrue: [ ^ nil ].
	aDate isOpenRange ifTrue: [
			output := CSLOutputGroup withAll: {
					          output.
					          (CSLOutputText string: shown last rangeDelimiter) } ].
	^ pattern == self
		  ifTrue: [ output ]
		  ifFalse: [ pattern decorate: output in: aContext ]
]

{ #category : 'private' }
CSLDateElement >> outputForLiteral: aString in: aContext [

	^ CSLOutputGroup withAll: {
			  (CSLRichTextParser parse: aString).
			  (CSLOutputText string: (aContext takeYearSuffix ifNil: [ '' ]) role: #yearSuffix) }
]

{ #category : 'private' }
CSLDateElement >> outputForPoint: aDatePoint afterRangeWith: someParts delimiter: aString in: aContext [

	| shown |
	shown := someParts select: [ :each | each isIn: aDatePoint ].
	^ (CSLOutputGroup withAll: (shown collectWithIndex: [ :each :index |
						    each
							    outputFor: aDatePoint
							    in: aContext
							    isBeforeRange: false
							    isAfterRange: index = 1 ]))
		  delimiter: aString;
		  yourself
]

{ #category : 'private' }
CSLDateElement >> outputForPoint: aDatePoint beforeRangeWith: someParts delimiter: aString in: aContext [

	| shown |
	shown := someParts select: [ :each | each isIn: aDatePoint ].
	^ (CSLOutputGroup withAll: (shown collectWithIndex: [ :each :index |
						    each
							    outputFor: aDatePoint
							    in: aContext
							    isBeforeRange: index = shown size
							    isAfterRange: false ]))
		  delimiter: aString;
		  yourself
]

{ #category : 'private' }
CSLDateElement >> outputForPoint: aDatePoint with: someParts delimiter: aString in: aContext [

	^ (CSLOutputGroup withAll: (someParts
				    collect: [ :each |
						    each
							    outputFor: aDatePoint
							    in: aContext
							    isBeforeRange: false
							    isAfterRange: false ]
				    thenReject: #isNil))
		  delimiter: aString;
		  yourself
]

{ #category : 'private' }
CSLDateElement >> outputFrom: start to: end with: someParts delimiter: aString in: aContext [
	"Write the parts that differ twice, with the mark of the range between them, and the others once: 1-4 May 2008."

	| names changed first last |
	names := self namesThatDifferFrom: start to: end.
	changed := (1 to: someParts size) select: [ :index |
		           (names includes: (someParts at: index) name) and: [
			           ((someParts at: index) isIn: start) or: [ (someParts at: index) isIn: end ] ] ].
	changed ifEmpty: [
			^ self
				  outputForPoint: end
				  with: someParts
				  delimiter: aString
				  in: aContext ].
	first := changed first.
	last := changed last.
	^ (CSLOutputGroup withAll: {
				   (self
					    outputForPoint: start
					    with: (someParts first: first - 1)
					    delimiter: aString
					    in: aContext).
				   (CSLOutputGroup withAll: {
							    (self
								     outputForPoint: start
								     beforeRangeWith: (someParts copyFrom: first to: last)
								     delimiter: aString
								     in: aContext).
							    (CSLOutputText string: (self rangeDelimiterOf: (someParts copyFrom: first to: last))).
							    (self
								     outputForPoint: end
								     afterRangeWith: (someParts copyFrom: first to: last)
								     delimiter: aString
								     in: aContext) }).
				   (self
					    outputForPoint: end
					    with: (someParts allButFirst: last)
					    delimiter: aString
					    in: aContext) })
		  delimiter: aString;
		  yourself
]

{ #category : 'accessing' }
CSLDateElement >> parts [

	^ parts
]

{ #category : 'private' }
CSLDateElement >> partsFrom: aDateElement [
	"Answer the parts to write. With a form of the language, my own parts change how its parts look."

	aDateElement == self ifTrue: [ ^ parts ].
	^ aDateElement parts
		  select: [ :each | partNames includes: each name ]
		  thenCollect: [ :each | parts detect: [ :own | own name = each name ] ifFound: [ :own | each changedBy: own ] ifNone: [ each ] ]
]

{ #category : 'private' }
CSLDateElement >> rangeDelimiterOf: someParts [
	"The largest part that differs has the mark."

	#( 'year' 'month' 'day' ) do: [ :name |
		someParts detect: [ :each | each name = name ] ifFound: [ :part | ^ part rangeDelimiter ] ].
	^ CSLCharacters enDash asString
]

{ #category : 'reading' }
CSLDateElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	variable := anXMLElement attributeAt: 'variable'.
	form := anXMLElement attributeAt: 'form'.
	partNames := (anXMLElement attributeAt: 'date-parts' ifAbsent: [ 'year-month-day' ]) substrings: '-'.
	parts := anXMLElement elements collect: [ :each | aReader readElement: each ofClass: CSLDatePartElement ]
]

{ #category : 'private' }
CSLDateElement >> sortTextOf: aDate with: someParts [

	^ aDate isLiteral
		  ifTrue: [ aDate literal ]
		  ifFalse: [ aDate sortTextWith: (someParts collect: #name) ]
]

{ #category : 'enumerating' }
CSLDateElement >> withAllDo: aBlock [

	super withAllDo: aBlock.
	parts do: [ :each | each withAllDo: aBlock ]
]
