"
I am one text of a document that citeproc-js writes in another way than this library. My place is 'c12' for the twelfth citation and '12' for the twelfth entry of the bibliography. My cause is a word that the page comparison/README.md explains.

	(comparison differencesIn: 'apa') first cause
"
Class {
	#name : 'CSLDifference',
	#superclass : 'Object',
	#instVars : [
		'place',
		'expected',
		'written',
		'cause'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLDifference class >> place: aPlace expected: anHTMLText written: anotherHTMLText [

	^ self new
		  setPlace: aPlace expected: anHTMLText written: anotherHTMLText;
		  yourself
]

{ #category : 'instance creation' }
CSLDifference class >> viewSets [
	"Answer the sets of one, two or three views, the small ones first."

	| views sets |
	views := CSLHTMLText views.
	sets := OrderedCollection new.
	1 to: 3 do: [ :size | views asArray combinations: size atATimeDo: [ :each | sets add: each copy ] ].
	^ sets
]

{ #category : 'accessing' }
CSLDifference >> cause [

	^ cause
]

{ #category : 'accessing' }
CSLDifference >> cause: aString [

	cause := aString
]

{ #category : 'accessing' }
CSLDifference >> expected [

	^ expected
]

{ #category : 'causes' }
CSLDifference >> findCauseIn: someViewSets [
	"Take the smallest set of properties without which the texts are equal. Only the cites of a citation may change places."

	someViewSets do: [ :views |
			((self isInCitation or: [ views noneSatisfy: [ :each | each key = 'order' ] ]) and: [ self isEqualWithout: views ]) ifTrue: [
				^ cause := '+' join: (views collect: [ :each | each key ]) ] ]
]

{ #category : 'causes' }
CSLDifference >> isEqualWithout: someViews [

	| one other |
	one := expected.
	other := written.
	someViews do: [ :each |
			one := each value value: one.
			other := each value value: other ].
	^ one = other
]

{ #category : 'testing' }
CSLDifference >> isInCitation [

	^ place beginsWith: 'c'
]

{ #category : 'accessing' }
CSLDifference >> place [

	^ place
]

{ #category : 'printing' }
CSLDifference >> printOn: aStream [

	super printOn: aStream.
	aStream
		space;
		nextPutAll: place;
		space;
		print: cause;
		cr;
		nextPutAll: expected characters;
		cr;
		nextPutAll: written characters
]

{ #category : 'initialization' }
CSLDifference >> setPlace: aPlace expected: anHTMLText written: anotherHTMLText [

	place := aPlace.
	expected := anHTMLText.
	written := anotherHTMLText
]

{ #category : 'accessing' }
CSLDifference >> written [

	^ written
]
