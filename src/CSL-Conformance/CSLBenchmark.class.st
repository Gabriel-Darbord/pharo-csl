"
I measure how long a large bibliography takes. My references are made up, and the same each time: articles, books and chapters by one to six authors out of 400 names, so that many authors and years meet and must be told apart.

	(CSLBenchmark library: CSLLibrary default size: 5000) report
"
Class {
	#name : 'CSLBenchmark',
	#superclass : 'Object',
	#instVars : [
		'library',
		'references'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLBenchmark class >> library: aLibrary size: anInteger [

	^ self new
		  setLibrary: aLibrary size: anInteger;
		  yourself
]

{ #category : 'data' }
CSLBenchmark >> nameWith: aRandom [
	"40 family names made of two syllables, and 10 given names."

	^ {
		  ('family'
		   ->
		   ((#( 'Bar' 'Mor' 'Lin' 'Sten' 'Kal' 'Ro' 'Den' 'Hav' ) atRandom: aRandom)
		    , (#( 'ton' 'berg' 'sen' 'ov' 'ley' ) atRandom: aRandom))).
		  ('given' -> (#( 'Ada' 'Boris' 'Chen' 'Diego' 'Elena' 'Femi' 'Gita' 'Hugo' 'Ines' 'Jun' ) atRandom: aRandom)) } asDictionary
]

{ #category : 'data' }
CSLBenchmark >> referenceAt: anInteger with: aRandom [
	"Answer a reference in the CSL-JSON form."

	| reference |
	reference := {
		             ('id' -> ('reference-' , anInteger asString)).
		             ('type' -> (#( 'article-journal' 'book' 'chapter' ) atRandom: aRandom)).
		             ('title' -> ('The {1} of {2}: study {3}' format: {
				               (#( 'structure' 'history' 'economy' 'theory' 'measure' ) atRandom: aRandom).
				               (#( 'rivers' 'markets' 'proteins' 'languages' 'machines' 'cities' ) atRandom: aRandom).
				               anInteger })).
		             ('author' -> ((1 to: (aRandom nextInteger: 6)) collect: [ :each | self nameWith: aRandom ])).
		             ('issued' -> { ('date-parts' -> { { (1985 + (aRandom nextInteger: 40)) } }) } asDictionary).
		             ('container-title' -> ('Journal ' , (aRandom nextInteger: 60) asString)).
		             ('volume' -> (aRandom nextInteger: 90)).
		             ('page' -> ('{1}-{2}' format: {
				               (100 + anInteger).
				               (112 + anInteger) })).
		             ('publisher' -> 'University Press').
		             ('DOI' -> ('10.1000/' , anInteger asString)) }.
	^ reference asDictionary
]

{ #category : 'measuring' }
CSLBenchmark >> report [
	"Answer the names of a few styles with their times."

	^ #( 'ieee' 'chicago-author-date' 'apa' 'modern-language-association' ) collect: [ :each | each -> (self timeOf: each) ]
]

{ #category : 'initialization' }
CSLBenchmark >> setLibrary: aLibrary size: anInteger [

	| random |
	library := aLibrary.
	random := Random seed: 102.
	references := CSLReferenceReader new readAll: ((1 to: anInteger) collect: [ :index | self referenceAt: index with: random ])
]

{ #category : 'measuring' }
CSLBenchmark >> timeOf: aStyleName [
	"Answer the time from the references to the text of the bibliography."

	| style locale |
	style := library styleNamed: aStyleName.
	locale := library localeFor: style defaultLanguage.
	Smalltalk garbageCollect.
	^ [
		  (CSLDocument style: style locale: locale)
			  addReferences: references;
			  includeAll;
			  bibliography ] timeToRun
]
