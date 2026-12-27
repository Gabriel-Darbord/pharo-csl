"
I read a date from a text. I know the form of ISO 8601 with its ranges, the marks ? and ~ of an uncertain date, and English names of months and seasons. A text that I do not understand becomes a literal date, so that nothing of it is lost.

	CSLDateParser parse: '1999-12'
	CSLDateParser parse: 'December 25, 1999'
	CSLDateParser parse: 'Spring 1999 - Summer 2001'
	(CSLDateParser parse: 'in press') literal. "">>> 'in press'""
"
Class {
	#name : 'CSLDateParser',
	#superclass : 'Object',
	#instVars : [
		'source'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'names' }
CSLDateParser class >> monthNamed: aString [
	"Answer the number of the month whose English name begins with the text of three letters or more."

	| start index |
	start := (aString copyWithout: $.) asLowercase.
	start size < 3 ifTrue: [ ^ nil ].
	index := self monthNames findFirst: [ :each | each beginsWith: start ].
	^ index = 0 ifFalse: [ index ]
]

{ #category : 'names' }
CSLDateParser class >> monthNames [

	^ #( 'january' 'february' 'march' 'april' 'may' 'june' 'july' 'august' 'september' 'october' 'november' 'december' )
]

{ #category : 'names' }
CSLDateParser class >> numberOf: aString in: names [

	| index |
	index := names findFirst: [ :each | each includes: aString ].
	^ index = 0
		  ifTrue: [ nil ]
		  ifFalse: [ index ]
]

{ #category : 'parsing' }
CSLDateParser class >> parse: aString [

	^ self new parse: aString
]

{ #category : 'parsing' }
CSLDateParser class >> seasonNamed: aString [
	"Answer the number of a season that a number or an English name tells, or the text itself, which is then written as it is."

	| number |
	number := aString trimBoth asInteger ifNil: [ self numberOf: aString trimBoth asLowercase in: self seasonNames ].
	^ (number isNotNil and: [ number between: 1 and: 4 ])
		  ifTrue: [ number ]
		  ifFalse: [ aString ]
]

{ #category : 'names' }
CSLDateParser class >> seasonNames [

	^ #( #( 'spring' ) #( 'summer' ) #( 'autumn' 'fall' ) #( 'winter' ) )
]

{ #category : 'parsing' }
CSLDateParser >> halvesOf: aString [
	"Answer what stands before and after the only mark of a range, or nil."

	{
		'/'.
		' - '.
		CSLCharacters enDash asString.
		'-' } do: [ :each |
			| parts |
			parts := aString splitOn: each.
			parts size = 2 ifTrue: [ ^ parts ] ].
	^ nil
]

{ #category : 'parsing' }
CSLDateParser >> namedPointIn: aString [
	"Read a year with the English name of a month or of a season, and perhaps a day, in any order."

	| year month day season |
	(aString findTokens: ' ,') do: [ :each |
			(each allSatisfy: [ :char | char isDigit ])
				ifTrue: [
						each size > 2
							ifTrue: [ year := each asInteger ]
							ifFalse: [ day := each asInteger ] ]
				ifFalse: [
						(self class numberOf: each asLowercase in: self class seasonNames)
							ifNotNil: [ :number | season := number ]
							ifNil: [ month := (self class monthNamed: each) ifNil: [ ^ nil ] ] ] ].
	year ifNil: [ ^ nil ].
	^ season
		  ifNil: [ month ifNotNil: [ CSLDatePoint year: year month: month day: day ] ]
		  ifNotNil: [ CSLDatePoint year: year season: season ]
]

{ #category : 'parsing' }
CSLDateParser >> numericPointIn: aString [
	"Read YYYY, YYYY-MM or YYYY-MM-DD, with a sign before the year of an old date."

	| isNegative parts numbers |
	isNegative := aString beginsWith: '-'.
	parts := (isNegative
		          ifTrue: [ aString allButFirst ]
		          ifFalse: [ aString ]) splitOn: $-.
	(parts size <= 3 and: [ parts allSatisfy: [ :each | each isNotEmpty and: [ each allSatisfy: [ :char | char isDigit ] ] ] ])
		ifFalse: [ ^ nil ].
	(parts first size > 2 and: [ parts allButFirst allSatisfy: [ :each | each size <= 2 ] ]) ifFalse: [ ^ nil ].
	numbers := parts collect: [ :each | each asInteger ].
	isNegative ifTrue: [ numbers := { numbers first negated } , numbers allButFirst ].
	^ CSLDatePoint fromParts: numbers
]

{ #category : 'parsing' }
CSLDateParser >> parse: aString [
	"All kinds of spaces separate words, such as the one that breaks no line."

	| text isUncertain date |
	source := aString.
	text := (aString collect: [ :each |
			         ((CSLCharacters isSpace: each) or: [ each isSeparator ])
				         ifTrue: [ Character space ]
				         ifFalse: [ each ] ]) trimBoth.
	isUncertain := text anySatisfy: [ :each | '?~' includes: each ].
	text := (text reject: [ :each | '?~' includes: each ]) trimBoth.
	#( 'circa ' 'ca. ' 'c. ' ) do: [ :each |
			(text asLowercase beginsWith: each) ifTrue: [
					isUncertain := true.
					text := (text allButFirst: each size) trimBoth ] ].
	date := self rangeIn: text.
	date ifNil: [ ^ CSLDate literal: aString ].
	^ date
		  circa: isUncertain;
		  yourself
]

{ #category : 'parsing' }
CSLDateParser >> pointIn: aString [

	^ (self numericPointIn: aString) ifNil: [ self namedPointIn: aString ]
]

{ #category : 'parsing' }
CSLDateParser >> rangeIn: aString [
	"Answer a date without its mark of uncertainty, or nil when the text is no date."

	| parts start end |
	(self pointIn: aString) ifNotNil: [ :point | ^ CSLDate from: point ].
	parts := self halvesOf: aString.
	parts ifNil: [ ^ nil ].
	start := self pointIn: parts first trimBoth.
	start ifNil: [ ^ nil ].
	(#( '' '..' ) includes: parts second trimBoth) ifTrue: [ ^ CSLDate from: start to: #open ].
	end := self pointIn: parts second trimBoth.
	^ end ifNotNil: [ CSLDate from: start to: end ]
]
