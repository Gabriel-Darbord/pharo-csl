"
I am a document of the official test suite: the references of a test have numbers in the order in which the test gives them, and not in the order of their citations.
"
Class {
	#name : 'CSLSuiteDocument',
	#superclass : 'CSLDocument',
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'laying out' }
CSLSuiteDocument >> findIds [

	^ uncitedIds , (citations flatCollect: [ :citation | citation cites collect: [ :each | each id ] ])
]
