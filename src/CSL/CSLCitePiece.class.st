"
I am one cite with its entry and its output, while a citation is put together. The writer of the citation groups me by my names and may join my output with the one of my neighbours.

	CSLCitePiece cite: cite entry: entry output: output
"
Class {
	#name : 'CSLCitePiece',
	#superclass : 'Object',
	#instVars : [
		'cite',
		'entry',
		'output',
		'namesText'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLCitePiece class >> cite: aCite entry: anEntry output: anOutput [

	^ self new
		  setCite: aCite entry: anEntry output: anOutput;
		  yourself
]

{ #category : 'accessing' }
CSLCitePiece >> capitalize [
	"Give the first word a capital."

	| text |
	text := output firstText ifNil: [ ^ self ].
	text string: text string capitalized
]

{ #category : 'accessing' }
CSLCitePiece >> cite [

	^ cite
]

{ #category : 'accessing' }
CSLCitePiece >> entry [

	^ entry
]

{ #category : 'testing' }
CSLCitePiece >> follows: aPiece [
	"Whether my number is the next one."

	^ entry number = (aPiece entry number + 1)
]

{ #category : 'accessing' }
CSLCitePiece >> fullOutput [
	"Answer the output with the texts that the author of the document puts around the cite."

	cite hasAffixes ifFalse: [ ^ output ].
	^ CSLOutputGroup withAll: {
			  (CSLRichTextParser parseAffix: cite prefix).
			  output.
			  (CSLRichTextParser parseAffix: cite suffix) }
]

{ #category : 'testing' }
CSLCitePiece >> isPlain [
	"Whether nothing keeps me from being joined with a neighbour."

	^ (cite hasLocator or: [ cite hasAffixes ]) not
]

{ #category : 'testing' }
CSLCitePiece >> isPlainNumber [
	"Whether I show a number, and nothing keeps me from being joined with a neighbour."

	^ self isPlain and: [ (output firstWithRole: #citationNumber) isNotNil ]
]

{ #category : 'accessing' }
CSLCitePiece >> letterOutput [
	"Answer the piece that shows the letter after the year, or nil. A year without a letter has an empty piece."

	^ (output allWithRole: #yearSuffix) detect: [ :each | each isBlank not ] ifNone: [ nil ]
]

{ #category : 'accessing' }
CSLCitePiece >> namesText [
	"Answer the text of the names, or of what stands in their place. It is empty when nothing does."

	^ namesText
]

{ #category : 'accessing' }
CSLCitePiece >> output [

	^ output
]

{ #category : 'accessing' }
CSLCitePiece >> output: anOutput [
	"My names stay what they were, also when the new output hides them."

	output := anOutput
]

{ #category : 'initialization' }
CSLCitePiece >> setCite: aCite entry: anEntry output: anOutput [

	cite := aCite.
	entry := anEntry.
	output := anOutput.
	namesText := (output firstWithRole: #names) ifNil: [ '' ] ifNotNil: [ :names | names asPlainString ]
]

{ #category : 'testing' }
CSLCitePiece >> startsWithTerm [

	^ output firstText ifNil: [ false ] ifNotNil: [ :text | text role = #term ]
]
