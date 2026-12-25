"
I am one date of a reference, as precise as its source: a year, a year and a month or a season, or a full day. The parts that are not known are nil. A year before Christ is negative.

	CSLDatePoint year: 1999 month: 12 day: nil
	(CSLDatePoint fromParts: #( 1999 21 )) season. "">>> 1""
"
Class {
	#name : 'CSLDatePoint',
	#superclass : 'Magnitude',
	#instVars : [
		'year',
		'month',
		'day',
		'season'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'instance creation' }
CSLDatePoint class >> fromParts: aCollection [
	"Read one list of date parts of CSL-JSON, whose parts are numbers or strings. Answer nil when there is no year."

	| numbers |
	numbers := aCollection collect: [ :each |
			           each isNumber
				           ifTrue: [ each asInteger ]
				           ifFalse: [ each ifNotNil: [ each asString trimBoth asInteger ] ] ].
	(numbers isEmpty or: [ numbers first isNil or: [ numbers first = 0 ] ]) ifTrue: [ ^ nil ].
	^ self year: numbers first month: (numbers at: 2 ifAbsent: [ nil ]) day: (numbers at: 3 ifAbsent: [ nil ])
]

{ #category : 'instance creation' }
CSLDatePoint class >> year: aYear month: aMonth day: aDay [

	^ self new
		  setYear: aYear month: aMonth day: aDay;
		  yourself
]

{ #category : 'instance creation' }
CSLDatePoint class >> year: aYear season: aSeason [

	^ self new
		  setYear: aYear month: nil day: nil;
		  season: aSeason;
		  yourself
]

{ #category : 'comparing' }
CSLDatePoint >> < aDatePoint [
	"A part that is not known comes before every known one."

	self sortParts with: aDatePoint sortParts do: [ :mine :other | mine = other ifFalse: [ ^ mine < other ] ].
	^ false
]

{ #category : 'comparing' }
CSLDatePoint >> = anObject [

	^ self species = anObject species and: [ self parts = anObject parts ]
]

{ #category : 'accessing' }
CSLDatePoint >> day [

	^ day
]

{ #category : 'comparing' }
CSLDatePoint >> hash [

	^ self parts hash
]

{ #category : 'accessing' }
CSLDatePoint >> month [

	^ month
]

{ #category : 'accessing' }
CSLDatePoint >> parts [

	^ {
		  year.
		  month.
		  day.
		  season }
]

{ #category : 'printing' }
CSLDatePoint >> printOn: aStream [

	aStream print: year.
	season ifNotNil: [
			aStream
				<< '-season';
				print: season ].
	month ifNotNil: [
			aStream
				<< '-';
				print: month ].
	day ifNotNil: [
			aStream
				<< '-';
				print: day ]
]

{ #category : 'accessing' }
CSLDatePoint >> season [
	"Answer 1 for spring, 2 for summer, 3 for autumn, 4 for winter, or nil."

	^ season
]

{ #category : 'accessing' }
CSLDatePoint >> season: anInteger [

	season := anInteger
]

{ #category : 'initialization' }
CSLDatePoint >> setYear: aYear month: aMonth day: aDay [
	"The numbers 13 to 24 in the place of a month are seasons: 13, 17 and 21 are spring."

	year := aYear.
	aMonth ifNil: [ ^ self ].
	(aMonth between: 1 and: 12) ifTrue: [
			month := aMonth.
			(aDay isNotNil and: [ aDay between: 1 and: 31 ]) ifTrue: [ day := aDay ] ].
	(aMonth between: 13 and: 24) ifTrue: [ season := aMonth - 13 \\ 4 + 1 ]
]

{ #category : 'comparing' }
CSLDatePoint >> sortParts [
	"A season comes between the months around its middle."

	^ {
		  year.
		  (month ifNil: [
				   (season isNotNil and: [ season isNumber ])
					   ifTrue: [ season * 3 + 1 ]
					   ifFalse: [ 0 ] ]).
		  (day ifNil: [ 0 ]) }
]

{ #category : 'converting' }
CSLDatePoint >> sortTextWith: someNames [
	"Years before Christ are negative, so all years are moved up. A season counts for nothing, because it comes at another time in the southern half of the world."

	^ String streamContents: [ :stream |
			  stream nextPutAll: (year + 10000 printPaddedWith: $0 to: 5).
			  #( 'month' 'day' )
				  with: {
						  month.
						  day }
				  do: [ :name :value |
						  stream nextPutAll: (((someNames includes: name)
								    ifTrue: [ value ifNil: [ 0 ] ]
								    ifFalse: [ 0 ]) printPaddedWith: $0 to: 2) ] ]
]

{ #category : 'accessing' }
CSLDatePoint >> year [

	^ year
]
