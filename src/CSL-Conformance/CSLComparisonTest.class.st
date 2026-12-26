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
CSLComparisonTest >> testThereAre200StylesAnd300References [

	self assert: comparison styleNames asSet size equals: 200.
	self assert: comparison references size equals: 300
]
