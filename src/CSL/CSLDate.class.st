"
I am the value of a date variable of a reference: one date, or a range with a start and an end. A range without a known end is open. I can be uncertain (""circa""), and I can be only a text, such as ""in press"".

	CSLDate fromString: '1999-12-25'
	CSLDate fromString: '2004-10-01/2004-10-14'
	(CSLDate fromString: '1550~') isUncertain. "">>> true""
"
Class {
	#name : 'CSLDate',
	#superclass : 'Object',
	#instVars : [
		'start',
		'end',
		'literal',
		'circa'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'instance creation' }
CSLDate class >> from: aDatePoint [

	^ self from: aDatePoint to: nil
]

{ #category : 'instance creation' }
CSLDate class >> from: aDatePoint to: anotherDatePoint [

	^ self new
		  start: aDatePoint;
		  end: anotherDatePoint;
		  yourself
]

{ #category : 'instance creation' }
CSLDate class >> fromDictionary: aDictionary [
	"Read one date of CSL-JSON. Date parts win over a raw text, and this over a literal one. A value that is null counts as missing."

	| date points season |
	points := self pointsFrom: ((aDictionary at: 'date-parts' ifAbsent: [ nil ]) ifNil: [ #(  ) ]).
	date := self new.
	(points isNotEmpty and: [ points first isNotNil ]) ifTrue: [
			date start: points first.
			points size > 1 ifTrue: [ date end: (points second ifNil: [ #open ]) ] ].
	date start ifNil: [ (aDictionary at: 'raw' ifAbsent: [ nil ]) ifNotNil: [ :text | date := self fromString: text asString ] ].
	date start ifNil: [ (aDictionary at: 'literal' ifAbsent: [ nil ]) ifNotNil: [ :text | date literal: text asString ] ].
	season := aDictionary at: 'season' ifAbsent: [ nil ].
	(season isNotNil and: [ date start isNotNil and: [ date start month isNil ] ]) ifTrue: [
		date start season: (CSLDateParser seasonNamed: season asString) ].
	(#( nil false 0 '' '0' 'false' ) includes: (aDictionary at: 'circa' ifAbsent: [ nil ])) ifFalse: [ date circa: true ].
	^ date
]

{ #category : 'instance creation' }
CSLDate class >> fromString: aString [

	^ CSLDateParser parse: aString
]

{ #category : 'instance creation' }
CSLDate class >> literal: aString [

	^ self new
		  literal: aString;
		  yourself
]

{ #category : 'private' }
CSLDate class >> pointsFrom: aCollection [
	"The collection is a list of date parts, or the parts of one date alone."

	(aCollection isEmpty or: [ aCollection anySatisfy: #isArray ]) ifFalse: [ ^ { (CSLDatePoint fromParts: aCollection) } ].
	^ aCollection collect: [ :each | each ifNotNil: [ CSLDatePoint fromParts: each ] ]
]

{ #category : 'instance creation' }
CSLDate class >> year: anInteger [

	^ self year: anInteger month: nil day: nil
]

{ #category : 'instance creation' }
CSLDate class >> year: aYear month: aMonth day: aDay [

	^ self from: (CSLDatePoint year: aYear month: aMonth day: aDay)
]

{ #category : 'comparing' }
CSLDate >> = anObject [

	^ self species = anObject species and: [
		  start = anObject start and: [ end = anObject end and: [ literal = anObject literal and: [ circa = anObject isUncertain ] ] ] ]
]

{ #category : 'accessing' }
CSLDate >> circa: aBoolean [

	circa := aBoolean
]

{ #category : 'accessing' }
CSLDate >> end [
	"Answer the end of the range, #open when the range has no known end, or nil when I am one date."

	^ end
]

{ #category : 'accessing' }
CSLDate >> end: aDatePoint [

	end := aDatePoint
]

{ #category : 'comparing' }
CSLDate >> hash [

	^ (start hash bitXor: end hash) bitXor: literal hash
]

{ #category : 'initialization' }
CSLDate >> initialize [

	super initialize.
	circa := false
]

{ #category : 'testing' }
CSLDate >> isEmpty [

	^ start isNil and: [ literal isEmptyOrNil ]
]

{ #category : 'testing' }
CSLDate >> isLiteral [

	^ start isNil
]

{ #category : 'testing' }
CSLDate >> isNotEmpty [

	^ self isEmpty not
]

{ #category : 'testing' }
CSLDate >> isOpenRange [

	^ end = #open
]

{ #category : 'testing' }
CSLDate >> isRange [

	^ end isNotNil and: [ end ~= start ]
]

{ #category : 'testing' }
CSLDate >> isUncertain [

	^ circa
]

{ #category : 'accessing' }
CSLDate >> literal [

	^ literal
]

{ #category : 'accessing' }
CSLDate >> literal: aString [

	literal := aString
]

{ #category : 'printing' }
CSLDate >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	aStream print: (self isLiteral
			 ifTrue: [ literal ]
			 ifFalse: [ start ]).
	self isOpenRange ifTrue: [ aStream << '/' ].
	(self isRange and: [ self isOpenRange not ]) ifTrue: [
			aStream
				<< '/';
				print: end ].
	circa ifTrue: [ aStream << '~' ].
	aStream nextPut: $)
]

{ #category : 'converting' }
CSLDate >> sortTextWith: someNames [
	"Answer digits that sort like the date, with zeros for the parts that are not named. The names are year, month and day. When I am only a text, answer this text, which comes after all digits."

	self isLiteral ifTrue: [ ^ literal ifNil: [ '' ] ].
	^ (start sortTextWith: someNames) , ((self isRange and: [ self isOpenRange not ])
		   ifTrue: [ end sortTextWith: someNames ]
		   ifFalse: [ '' ])
]

{ #category : 'accessing' }
CSLDate >> start [

	^ start
]

{ #category : 'accessing' }
CSLDate >> start: aDatePoint [

	start := aDatePoint
]
