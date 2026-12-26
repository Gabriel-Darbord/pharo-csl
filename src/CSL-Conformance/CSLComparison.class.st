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
CSLComparison >> causeOf: aDifference about: someReferences [
	"Answer the cause that a program can see, or nil."

	(aDifference expected characters includesSubstring: 'CSL STYLE ERROR') ifTrue: [ ^ 'empty' ].
	(someReferences anySatisfy: [ :each | #( 'ja' 'zh' 'vi' ) includes: (each at: 'language') ]) ifTrue: [ ^ 'language' ].
	aDifference findCauseIn: viewSets.
	^ aDifference cause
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

	| document texts expected differences causes sources |
	document := self documentIn: aStyleName.
	texts := self textsOf: document.
	expected := self expectedTextsIn: aStyleName.
	self assert: texts size = expected size.
	sources := self sourcesOf: texts in: document.
	causes := self causesByPlaceIn: aStyleName.
	differences := OrderedCollection new.
	texts withIndexDo: [ :each :index |
			(self differenceOf: each from: (expected at: index) at: index) ifNotNil: [ :difference |
					difference cause:
						((self causeOf: difference about: (sources at: index)) ifNil: [ causes at: difference place ifAbsent: [ 'unexplained' ] ]).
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
	"Answer what citeproc-js wrote, in the same order."

	| texts |
	texts := STONJSON fromString: (data citeprocTextsFor: aStyleName) contents.
	^ (texts at: 'citations') , (texts at: 'bibliography')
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

{ #category : 'comparing' }
CSLComparison >> sourcesOf: someTexts in: aDocument [
	"Answer the references that each text is about. A bibliography leaves out an entry that has nothing to write."

	| entries |
	entries := aDocument entries.
	someTexts size = (citations size + entries size) ifFalse: [
			| outputs |
			outputs := aDocument style bibliography ifNil: [ #(  ) ] ifNotNil: [ CSLBibliographyWriter outputsIn: aDocument ].
			entries := (1 to: outputs size) select: [ :index | (outputs at: index) isNotNil ] thenCollect: [ :index | entries at: index ] ].
	^ (citations collect: [ :each | each collect: [ :cite | aDocument referenceAt: (cite at: 'id') ] ])
	  , (entries collect: [ :each | { each reference } ])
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
