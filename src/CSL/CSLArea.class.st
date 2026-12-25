"
I am one of the two parts of a style that write: <citation> or <bibliography>. I have the layout, the keys to sort by, and the options of my element.
"
Class {
	#name : 'CSLArea',
	#superclass : 'Object',
	#instVars : [
		'layout',
		'sortKeys',
		'attributes',
		'placesYearSuffix',
		'nameOptions'
	],
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'accessing' }
CSLArea >> attributeAt: aString [

	^ attributes at: aString ifAbsent: [ nil ]
]

{ #category : 'accessing' }
CSLArea >> attributes: aDictionary [

	attributes := aDictionary
]

{ #category : 'initialization' }
CSLArea >> findYearSuffix [

	layout withAllDo: [ :each | each placesYearSuffix ifTrue: [ placesYearSuffix := true ] ]
]

{ #category : 'initialization' }
CSLArea >> initialize [

	super initialize.
	attributes := Dictionary new.
	sortKeys := #(  ).
	placesYearSuffix := false.
	nameOptions := IdentityDictionary new
]

{ #category : 'testing' }
CSLArea >> isTrue: aString [
	"Whether the attribute with the name is set to true."

	^ (self attributeAt: aString) = 'true'
]

{ #category : 'accessing' }
CSLArea >> layout [

	^ layout
]

{ #category : 'accessing' }
CSLArea >> layout: aLayout [

	layout := aLayout
]

{ #category : 'accessing' }
CSLArea >> nameAttributes [

	^ attributes
]

{ #category : 'accessing' }
CSLArea >> optionsOf: aNameElement ifAbsentPut: aBlock [

	^ nameOptions at: aNameElement ifAbsentPut: aBlock
]

{ #category : 'testing' }
CSLArea >> placesYearSuffix [
	"Whether the layout writes the year letter by itself. Otherwise it follows the first year."

	^ placesYearSuffix
]

{ #category : 'accessing' }
CSLArea >> sortKeys [

	^ sortKeys
]

{ #category : 'accessing' }
CSLArea >> sortKeys: aCollection [

	sortKeys := aCollection
]
