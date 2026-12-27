"
I tell every cite of a document whether its reference was cited before, right before (""ibid""), or in a near note, and in which note it was cited first.

I get the citations one after the other, with their cites in the order in which they are written:

	finder := CSLPositionFinder distance: 5.
	finder place: cites inNote: 1
"
Class {
	#name : 'CSLPositionFinder',
	#superclass : 'Object',
	#instVars : [
		'distance',
		'firstNotes',
		'lastNotes',
		'previousCites'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLPositionFinder class >> distance: anInteger [
	"Notes are near when their numbers differ by the integer at most."

	^ self new
		  distance: anInteger;
		  yourself
]

{ #category : 'accessing' }
CSLPositionFinder >> distance: anInteger [

	distance := anInteger
]

{ #category : 'initialization' }
CSLPositionFinder >> initialize [

	super initialize.
	distance := 5.
	firstNotes := Dictionary new.
	lastNotes := Dictionary new.
	previousCites := Dictionary new
]

{ #category : 'private' }
CSLPositionFinder >> place: aCite after: anotherCite inNote: anInteger [

	(lastNotes includesKey: aCite id)
		ifTrue: [
				aCite isPositionFixed ifFalse: [
						aCite
							position: (self positionOf: aCite after: anotherCite);
							firstNoteNumber: (firstNotes at: aCite id);
							isNearNote: anInteger - (lastNotes at: aCite id) <= distance ] ]
		ifFalse: [
				aCite isPositionFixed ifFalse: [
						aCite
							position: #first;
							firstNoteNumber: nil;
							isNearNote: false ].
				firstNotes at: aCite id put: anInteger ].
	lastNotes at: aCite id put: anInteger
]

{ #category : 'placing' }
CSLPositionFinder >> place: someCites inNote: anInteger [
	"A citation with several cites is no antecedent for the next one. The citations in the text, with the number 0, and those in notes do not follow each other."

	| before previous |
	before := previousCites at: anInteger = 0 ifAbsent: [ #(  ) ].
	previous := before size = 1 ifTrue: [ before first ].
	someCites do: [ :each |
			self place: each after: previous inNote: anInteger.
			previous := each ].
	someCites ifNotEmpty: [ previousCites at: anInteger = 0 put: someCites ]
]

{ #category : 'private' }
CSLPositionFinder >> positionOf: aCite after: anotherCite [

	(anotherCite isNil or: [ anotherCite id ~= aCite id ]) ifTrue: [ ^ #subsequent ].
	(aCite hasLocator not and: [ anotherCite hasLocator ]) ifTrue: [ ^ #subsequent ].
	^ (aCite hasLocator not or: [ aCite hasSameLocatorAs: anotherCite ])
		  ifTrue: [ #ibid ]
		  ifFalse: [ #ibidWithLocator ]
]
