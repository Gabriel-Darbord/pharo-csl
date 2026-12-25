Class {
	#name : 'CSLDateTest',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-References',
	#package : 'CSL-Tests',
	#tag : 'References'
}

{ #category : 'tests' }
CSLDateTest >> point: aCollection [

	^ CSLDatePoint fromParts: aCollection
]

{ #category : 'tests' }
CSLDateTest >> testAnEndOfZeroIsOpen [

	self assert: (CSLDate fromDictionary: { ('date-parts' -> #( #( 2000 ) #( 0 0 0 ) )) } asDictionary) isOpenRange
]

{ #category : 'tests' }
CSLDateTest >> testKeepsATextThatIsNoDate [

	| date |
	date := CSLDate fromString: 'in press'.
	self assert: date isLiteral.
	self assert: date literal equals: 'in press'
]

{ #category : 'tests' }
CSLDateTest >> testNumbersOfSeasonsInThePlaceOfTheMonth [

	self assert: (self point: #( 1999 21 )) season equals: 1.
	self assert: (self point: #( 1999 16 )) season equals: 4.
	self assert: (self point: #( 1999 21 )) month isNil
]

{ #category : 'tests' }
CSLDateTest >> testPointsAreCompared [

	self assert: (self point: #( 1999 )) < (self point: #( 1999 1 )).
	self assert: (self point: #( -50 )) < (self point: #( 20 )).
	self assert: (self point: #( 1999 3 1 )) < (self point: #( 1999 21 )).
	self deny: (self point: #( 1999 5 )) < (self point: #( 1999 5 ))
]

{ #category : 'tests' }
CSLDateTest >> testReadsEnglishNames [

	self assert: (CSLDate fromString: 'December 25, 1999') equals: (CSLDate year: 1999 month: 12 day: 25).
	self assert: (CSLDate fromString: '25 Dec. 1999') equals: (CSLDate year: 1999 month: 12 day: 25).
	self
		assert: (CSLDate fromString: 'Spring 1999 - Summer 2001')
		equals: (CSLDate from: (CSLDatePoint year: 1999 season: 1) to: (CSLDatePoint year: 2001 season: 2))
]

{ #category : 'tests' }
CSLDateTest >> testReadsISODates [

	self assert: (CSLDate fromString: '1999-12-25') equals: (CSLDate year: 1999 month: 12 day: 25).
	self assert: (CSLDate fromString: '1999-12') equals: (CSLDate year: 1999 month: 12 day: nil).
	self assert: (CSLDate fromString: '1999') equals: (CSLDate year: 1999).
	self assert: (CSLDate fromString: '-0044-03-15') equals: (CSLDate year: -44 month: 3 day: 15)
]

{ #category : 'tests' }
CSLDateTest >> testReadsRanges [

	self
		assert: (CSLDate fromString: '2004-10-01/2004-10-14')
		equals: (CSLDate from: (self point: #( 2004 10 1 )) to: (self point: #( 2004 10 14 ))).
	self assert: (CSLDate fromString: '1999-2001') equals: (CSLDate from: (self point: #( 1999 )) to: (self point: #( 2001 ))).
	self assert: (CSLDate fromString: '2001/') isOpenRange
]

{ #category : 'tests' }
CSLDateTest >> testReadsTheKeysOfJSON [

	| date |
	date := CSLDate fromDictionary: {
			        ('date-parts' -> #( #( '2000' 5 1 ) #( 2001 ) )).
			        ('circa' -> 1) } asDictionary.
	self assert: date start equals: (self point: #( 2000 5 1 )).
	self assert: date end equals: (self point: #( 2001 )).
	self assert: date isUncertain.
	date := CSLDate fromDictionary: {
			        ('date-parts' -> #( #( 2000 ) )).
			        ('season' -> '2') } asDictionary.
	self assert: date start equals: (CSLDatePoint year: 2000 season: 2).
	self assert: (CSLDate fromDictionary: { ('literal' -> 'soon') } asDictionary) literal equals: 'soon'.
	self assert: (CSLDate fromDictionary: { ('raw' -> '1999-12') } asDictionary) equals: (CSLDate fromString: '1999-12')
]

{ #category : 'tests' }
CSLDateTest >> testReadsUncertainDates [

	#( '1550?' '1550~' 'circa 1550' 'ca. 1550' ) do: [ :each |
			| date |
			date := CSLDate fromString: each.
			self assert: date start equals: (self point: #( 1550 )).
			self assert: date isUncertain ].
	self deny: (CSLDate fromString: '1550') isUncertain
]
