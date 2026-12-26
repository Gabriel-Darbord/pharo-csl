"
I put a mistake into one method of the library for a moment, to see that a check finds it.

	CSLPlantedFault doubledFullStop whilePlantedDo: [ data suite failures ]

I change the method without a trace in the changes of the image, and put the right one back in any case.
"
Class {
	#name : 'CSLPlantedFault',
	#superclass : 'Object',
	#instVars : [
		'name',
		'method',
		'rightText',
		'wrongText'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'faults' }
CSLPlantedFault class >> all [

	^ {
		  self yearLettersInWrongOrder.
		  self doubledFullStop.
		  self etAlOneNameTooEarly }
]

{ #category : 'faults' }
CSLPlantedFault class >> doubledFullStop [

	^ self
		  named: 'a doubled full stop'
		  in: CSLOutputWriter >> #mendAfter:before:isAfterQuote:
		  replace: 'meeting isNotNil and:'
		  by: '(meeting isNotNil and: [ meeting ~= ''.'' ]) and:'
]

{ #category : 'faults' }
CSLPlantedFault class >> etAlOneNameTooEarly [

	^ self
		  named: 'an et-al one name too early'
		  in: CSLNameOptions >> #shownCountOf:isSubsequent:added:
		  replace: 'aCount < min'
		  by: 'aCount + 1 < min'
]

{ #category : 'faults' }
CSLPlantedFault class >> named: aString in: aMethod replace: aText by: anotherText [

	^ self new
		  setName: aString
		  method: aMethod
		  replace: aText
		  by: anotherText;
		  yourself
]

{ #category : 'faults' }
CSLPlantedFault class >> yearLettersInWrongOrder [

	^ self
		  named: 'a year letter in the wrong order'
		  in: CSLDisambiguator >> #run
		  replace: 'yearSuffix: index'
		  by: 'yearSuffix: set size + 1 - index'
]

{ #category : 'accessing' }
CSLPlantedFault >> install: aMethod [

	method methodClass addSelectorSilently: method selector withMethod: aMethod
]

{ #category : 'accessing' }
CSLPlantedFault >> name [

	^ name
]

{ #category : 'accessing' }
CSLPlantedFault >> setName: aString method: aMethod replace: aText by: anotherText [

	name := aString.
	method := aMethod.
	rightText := aText.
	wrongText := anotherText
]

{ #category : 'accessing' }
CSLPlantedFault >> whilePlantedDo: aBlock [

	^ [
		  self install: self wrongMethod.
		  aBlock value ] ensure: [ self install: method ]
]

{ #category : 'accessing' }
CSLPlantedFault >> wrongMethod [

	| source |
	source := method sourceCode copyReplaceAll: rightText with: wrongText.
	self assert: source ~= method sourceCode.
	^ method methodClass compiler compile: source
]
