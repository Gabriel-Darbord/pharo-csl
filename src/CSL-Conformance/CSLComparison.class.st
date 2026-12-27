"
I write one document in many styles and compare it with what citeproc-js wrote. The directory comparison of the repository has the styles, the references, the citations of the document, and the known differences with their causes. Its page README.md says how to run citeproc-js.

	comparison := CSLComparison
		directory: 'comparison' asFileReference
		data: (CSLData in: 'csl-data' asFileReference).
	comparison differencesIn: 'apa'

The texts of citeproc-js are in the directory citeproc of the data, one file for each style.
"
Class {
	#name : 'CSLComparison',
	#superclass : 'Object',
	#instVars : [
		'data',
		'references',
		'citations',
		'styleNames',
		'library',
		'viewSets',
		'explainedLines'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLComparison class >> directory: aDirectory data: aData [

	^ self new
		  setDirectory: aDirectory data: aData;
		  yourself
]

{ #category : 'comparing' }
CSLComparison >> causeOf: aDifference withoutLanguage: anotherDifference [
	"Answer the cause that a program can see, or nil. The other difference is the one that is left when no reference is in Japanese, Chinese or Vietnamese, and nil when none is left."

	| cause |
	anotherDifference ifNil: [ ^ 'language' ].
	cause := self visibleCauseOf: anotherDifference.
	^ (cause isNil or: [ aDifference expected = anotherDifference expected ])
		  ifTrue: [ cause ]
		  ifFalse: [ 'language+' , cause ]
]

{ #category : 'causes' }
CSLComparison >> causesByPlaceIn: aStyleName [
	"Answer the causes that a person has found and written down, by the place of the text."

	| causes |
	causes := Dictionary new.
	(self explainedLinesFor: aStyleName) do: [ :line |
			| parts |
			parts := line substrings: ' '.
			(parts allButFirst: 3) do: [ :place | causes at: place put: parts second ] ].
	^ causes
]

{ #category : 'private' }
CSLComparison >> citationFrom: anArray [

	^ CSLCitation withAll: (anArray collect: [ :each |
				   | cite |
				   cite := CSLCite id: (each at: 'id').
				   each at: 'locator' ifPresent: [ :value | cite locator: value ].
				   each at: 'label' ifPresent: [ :value | cite label: value ].
				   each at: 'prefix' ifPresent: [ :value | cite prefix: value ].
				   each at: 'suffix' ifPresent: [ :value | cite suffix: value ].
				   cite ])
]

{ #category : 'comparing' }
CSLComparison >> differenceOf: aString from: anotherString at: anInteger [
	"Answer nil when the texts look the same."

	| written expected place |
	aString = anotherString ifTrue: [ ^ nil ].
	written := CSLHTMLText from: aString.
	expected := CSLHTMLText from: anotherString.
	written = expected ifTrue: [ ^ nil ].
	place := anInteger > citations size
		         ifTrue: [ (anInteger - citations size) asString ]
		         ifFalse: [ 'c' , anInteger asString ].
	^ CSLDifference place: place expected: expected written: written
]

{ #category : 'comparing' }
CSLComparison >> differencesIn: aStyleName [
	"Answer the texts that do not look the same, each with its cause."

	| texts expected differences causes |
	texts := self textsOf: (self documentIn: aStyleName).
	expected := self expectedTextsIn: aStyleName.
	self assert: texts size = expected first size.
	causes := self causesByPlaceIn: aStyleName.
	differences := OrderedCollection new.
	texts withIndexDo: [ :each :index |
			(self differenceOf: each from: (expected first at: index) at: index) ifNotNil: [ :difference |
					| other |
					other := self differenceOf: each from: (expected second at: index) at: index.
					difference cause:
						((self causeOf: difference withoutLanguage: other) ifNil: [ causes at: difference place ifAbsent: [ 'unexplained' ] ]).
					differences add: difference ] ].
	^ differences
]

{ #category : 'accessing' }
CSLComparison >> documentIn: aString [
	"Answer the document in the style with this name."

	| style document |
	style := library styleNamed: aString.
	document := CSLDocument style: style locale: (library localeFor: style defaultLanguage).
	document
		format: CSLHTMLFormat new;
		isLinking: false;
		addReferences: references.
	citations do: [ :each | document add: (self citationFrom: each) ].
	^ document
]

{ #category : 'accessing' }
CSLComparison >> expectedTextsIn: aStyleName [
	"Answer two lists of what citeproc-js wrote, in the order of my texts: the texts, and the same ones with references in another language in the place of Japanese, Chinese and Vietnamese."

	| texts |
	texts := STONJSON fromString: (data citeprocTextsFor: aStyleName) contents.
	^ {
		  texts.
		  (texts at: 'neutral') } collect: [ :each | (each at: 'citations') , (each at: 'bibliography') ]
]

{ #category : 'causes' }
CSLComparison >> explainedLinesFor: aStyleName [
	"Answer the lines of the file differences.txt for the style. Each has the style, a cause, the number of texts and, when a person found the cause, the places of these texts."

	^ explainedLines at: aStyleName ifAbsent: [ #(  ) ]
]

{ #category : 'causes' }
CSLComparison >> linesFor: aStyleName [
	"Answer the lines that the file differences.txt should have for the style."

	| byCause byPlace |
	byPlace := (self causesByPlaceIn: aStyleName) values asSet , #( 'unexplained' ).
	byCause := (self differencesIn: aStyleName) groupedBy: [ :each | each cause ].
	^ byCause keys sort collect: [ :cause |
			  | found |
			  found := byCause at: cause.
			  ' ' join: {
					  aStyleName.
					  cause.
					  found size asString } , ((byPlace includes: cause)
					   ifTrue: [ found collect: [ :each | each place ] as: Array ]
					   ifFalse: [ #(  ) ]) ]
]

{ #category : 'accessing' }
CSLComparison >> references [

	^ references
]

{ #category : 'initialization' }
CSLComparison >> setDirectory: aDirectory data: aData [

	data := aData.
	library := aData library.
	references := CSLReferenceReader new readAllFrom: aDirectory / 'references.json'.
	citations := STONJSON fromString: (aDirectory / 'document.json') contents.
	styleNames := (aDirectory / 'styles.txt') contents lines.
	explainedLines := (aDirectory / 'differences.txt') contents lines groupedBy: [ :each | each copyUpTo: Character space ].
	viewSets := CSLDifference viewSets
]

{ #category : 'accessing' }
CSLComparison >> styleNames [

	^ styleNames
]

{ #category : 'accessing' }
CSLComparison >> textsOf: aDocument [
	"Answer the texts of all citations and then of all entries of the bibliography."

	^ aDocument citationTexts , (aDocument bibliographyEntries collect: [ :each | each trimBoth ] as: Array)
]

{ #category : 'comparing' }
CSLComparison >> visibleCauseOf: aDifference [

	(aDifference expected characters includesSubstring: 'CSL STYLE ERROR') ifTrue: [ ^ 'empty' ].
	aDifference findCauseIn: viewSets.
	^ aDifference cause
]
