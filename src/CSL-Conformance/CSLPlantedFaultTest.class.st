"
I plant a mistake into the library and look whether the checks find it: the official test suite, and the comparison with citeproc-js.
I need the variable CSL_DATA of the environment, see CSLData.
"
Class {
	#name : 'CSLPlantedFaultTest',
	#superclass : 'TestCase',
	#instVars : [
		'data'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'accessing' }
CSLPlantedFaultTest >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'running' }
CSLPlantedFaultTest >> setUp [

	super setUp.
	data := CSLData fromEnvironment.
	data ifNil: [ self skip: 'the variable CSL_DATA is not set' ]
]

{ #category : 'tests' }
CSLPlantedFaultTest >> testSuiteFindsFaults [

	| suite known |
	suite := data suite.
	known := CSLSuite exclusions keys , CSLSuite failures keys.
	CSLPlantedFault all do: [ :fault |
			| failures |
			failures := fault whilePlantedDo: [ suite failures ].
			self
				assert: (failures anySatisfy: [ :each | (known includes: each key name) not ])
				description: [ 'the suite does not find ' , fault name ] ].
	self assert: suite failures size equals: known size
]
