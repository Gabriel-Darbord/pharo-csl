"
I am the element <date-part>: the day, the month or the year of a date.
"
Class {
	#name : 'CSLDatePartElement',
	#superclass : 'CSLElement',
	#instVars : [
		'name',
		'form',
		'rangeDelimiter'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLDatePartElement class >> requiredAttributes [

	^ #( 'name' )
]

{ #category : 'rules' }
CSLDatePartElement class >> rules [

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self textCaseRules.
			  self periodRules.
			  {
				  ('name' -> #( 'day' 'month' 'year' )).
				  ('form' -> #( 'numeric' 'numeric-leading-zeros' 'ordinal' 'long' 'short' )).
				  ('range-delimiter' -> #text) } asDictionary }
]

{ #category : 'accessing' }
CSLDatePartElement >> changedBy: aDatePart [
	"Answer me with what the part of a style says about how I look. The affixes stay those of the language."

	^ self copy
		  takeFormOf: aDatePart;
		  yourself
]

{ #category : 'private' }
CSLDatePartElement >> contentWith: aString in: aContext isBeforeRange: aBoolean [
	"The letter that tells two works of one year apart follows the year, and the last year of a range."

	name = 'year' ifFalse: [ ^ CSLOutputText string: aString ].
	^ (CSLOutputGroup withAll: {
				   (CSLOutputText string: aString).
				   (CSLOutputText string: ((aBoolean ifFalse: [ aContext takeYearSuffix ]) ifNil: [ '' ]) role: #yearSuffix) })
		  role: #year;
		  yourself
]

{ #category : 'accessing' }
CSLDatePartElement >> definedRangeDelimiter [

	^ rangeDelimiter
]

{ #category : 'accessing' }
CSLDatePartElement >> form [

	^ form
]

{ #category : 'testing' }
CSLDatePartElement >> isIn: aDatePoint [
	"Whether the date has the part that I write."

	name = 'year' ifTrue: [ ^ true ].
	name = 'day' ifTrue: [ ^ aDatePoint day isNotNil ].
	^ aDatePoint month isNotNil or: [ aDatePoint season isNotNil ]
]

{ #category : 'accessing' }
CSLDatePartElement >> name [

	^ name
]

{ #category : 'writing' }
CSLDatePartElement >> outputFor: aDatePoint in: aContext isBeforeRange: isBefore isAfterRange: isAfter [
	"Answer the part of the date, or nil when the date does not have it. The text around it is left out on the side where the mark of a range stands."

	| text output |
	text := self textFor: aDatePoint in: aContext.
	text isEmptyOrNil ifTrue: [ ^ nil ].
	output := self decorate: (self contentWith: text in: aContext isBeforeRange: isBefore) in: aContext.
	^ CSLOutputGroup withAll: {
			  (CSLOutputText string: (isAfter
					    ifTrue: [ '' ]
					    ifFalse: [ prefix ifNil: [ '' ] ])).
			  output.
			  (CSLOutputText string: (isBefore
					    ifTrue: [ '' ]
					    ifFalse: [ suffix ifNil: [ '' ] ])) }
]

{ #category : 'accessing' }
CSLDatePartElement >> rangeDelimiter [

	^ rangeDelimiter ifNil: [ CSLCharacters enDash asString ]
]

{ #category : 'reading' }
CSLDatePartElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	name := anXMLElement attributeAt: 'name'.
	form := anXMLElement attributeAt: 'form'.
	rangeDelimiter := anXMLElement attributeAt: 'range-delimiter'
]

{ #category : 'private' }
CSLDatePartElement >> takeFormOf: aDatePart [

	aDatePart form ifNotNil: [ :value | form := value ].
	aDatePart definedRangeDelimiter ifNotNil: [ :value | rangeDelimiter := value ].
	aDatePart textCase ifNotNil: [ :value | textCase := value ].
	stripsPeriods := stripsPeriods or: [ aDatePart stripsPeriods ].
	decorations := (decorations reject: [ :each | aDatePart decorations anySatisfy: [ :other | other property = each property ] ])
	               , aDatePart decorations
]

{ #category : 'private' }
CSLDatePartElement >> termOfMonth: anInteger [

	^ 'month-' , (anInteger printPaddedWith: $0 to: 2)
]

{ #category : 'private' }
CSLDatePartElement >> textFor: aDatePoint in: aContext [

	name = 'year' ifTrue: [ ^ self textOfYear: aDatePoint year in: aContext ].
	name = 'month' ifTrue: [ ^ self textOfMonth: aDatePoint in: aContext ].
	^ aDatePoint day ifNotNil: [ :day | self textOfDay: day month: aDatePoint month in: aContext ]
]

{ #category : 'private' }
CSLDatePartElement >> textOfDay: anInteger month: aMonth in: aContext [

	form = 'numeric-leading-zeros' ifTrue: [ ^ anInteger printPaddedWith: $0 to: 2 ].
	(form ~= 'ordinal' or: [ anInteger > 1 and: [ aContext locale limitDayOrdinalsToDay1 ] ]) ifTrue: [ ^ anInteger asString ].
	^ anInteger asString , (aContext locale ordinal: anInteger gender: (aContext locale genderOf: (self termOfMonth: aMonth)))
]

{ #category : 'private' }
CSLDatePartElement >> textOfMonth: aDatePoint in: aContext [
	"A season takes the place of the month."

	aDatePoint month ifNil: [
		^ aDatePoint season ifNotNil: [ :season | aContext locale term: 'season-0' , season asString form: form plural: false ] ].
	form = 'numeric' ifTrue: [ ^ aDatePoint month asString ].
	form = 'numeric-leading-zeros' ifTrue: [ ^ aDatePoint month printPaddedWith: $0 to: 2 ].
	^ aContext locale term: (self termOfMonth: aDatePoint month) form: form plural: false
]

{ #category : 'private' }
CSLDatePartElement >> textOfYear: anInteger in: aContext [

	| text |
	text := anInteger abs asString.
	form = 'short' ifTrue: [ ^ text last: (2 min: text size) ].
	anInteger < 0 ifTrue: [ ^ text , (aContext locale term: 'bc') ].
	^ anInteger < 1000
		  ifTrue: [ text , (aContext locale term: 'ad') ]
		  ifFalse: [ text ]
]
