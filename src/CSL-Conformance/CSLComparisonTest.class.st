"
I compare one document in 200 styles with what citeproc-js wrote. The file comparison/differences.txt of the repository lists each difference with its cause, and I fail when a text differs that is not in it, or when one of them is gone.

I need the texts of citeproc-js in the directory ""citeproc"" of CSL_DATA. Without them I am skipped.
"
Class {
	#name : 'CSLComparisonTest',
	#superclass : 'TestCase',
	#instVars : [
		'comparison'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'fixture' }
CSLComparisonTest >> causeOf: aString withoutLanguage: anotherString in: aWrittenString [
	"The first two texts are of citeproc-js, the second one of them without a language that changes it."

	^ comparison
		  causeOf: (comparison differenceOf: aWrittenString from: aString at: 1)
		  withoutLanguage: (comparison differenceOf: aWrittenString from: anotherString at: 1)
]

{ #category : 'accessing' }
CSLComparisonTest >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'running' }
CSLComparisonTest >> setUp [

	| data |
	super setUp.
	data := CSLData fromEnvironment.
	data ifNil: [ self skip: 'the variable CSL_DATA is not set' ].
	(data citeprocTextsFor: 'apa') exists ifFalse: [ self skip: 'citeproc-js has written no texts' ].
	comparison := CSLComparison directory: CSLData repositoryDirectory / 'comparison' data: data
]

{ #category : 'tests' }
CSLComparisonTest >> testEveryDifferenceHasACause [

	comparison styleNames do: [ :each |
		self assert: (String lf join: (comparison linesFor: each)) equals: (String lf join: (comparison explainedLinesFor: each)) ]
]

{ #category : 'tests' }
CSLComparisonTest >> testFindsPlantedFaults [
	"A few styles are enough: one with year letters, one with numbers and one with notes."

	CSLPlantedFault all do: [ :fault |
			fault whilePlantedDo: [
					self
						assert: (#( 'apa' 'ieee' 'chicago-notes-bibliography' ) anySatisfy: [ :each |
								 (comparison linesFor: each) asArray ~= (comparison explainedLinesFor: each) asArray ])
						description: [ 'the comparison does not find ' , fault name ] ] ]
]

{ #category : 'tests' }
CSLComparisonTest >> testTheLanguageIsACauseOnlyWhenItChangesTheText [

	| written |
	written := '(Makoto Oyaizu 1986; Doe 1990)'.
	self assert: (self causeOf: '(Oyaizu Makoto 1986; Doe 1990)' withoutLanguage: written in: written) equals: 'language'.
	self
		assert: (self causeOf: '(Doe 1990; Makoto Oyaizu 1986)' withoutLanguage: '(Doe 1990; Makoto Oyaizu 1986)' in: written)
		equals: 'order'.
	self
		assert: (self causeOf: '(Doe 1990; Oyaizu Makoto 1986)' withoutLanguage: '(Doe 1990; Makoto Oyaizu 1986)' in: written)
		equals: 'language+order'.
	self assert: (self causeOf: '(Oyaizu Makoto; Doe)' withoutLanguage: '(Makoto Oyaizu; Doe)' in: written) equals: nil
]

{ #category : 'tests' }
CSLComparisonTest >> testThereAre200StylesAnd300References [

	self assert: comparison styleNames asSet size equals: 200.
	self assert: comparison references size equals: 300
]
