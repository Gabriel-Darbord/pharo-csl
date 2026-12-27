"
I run the official test suite and compare its failures with the ones that CSLSuite lists. A new failure and a listed test that passes both make me fail, so that the lists stay true.
I need the variable CSL_DATA of the environment, see CSLData.
"
Class {
	#name : 'CSLSuiteTest',
	#superclass : 'TestCase',
	#instVars : [
		'data'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'accessing' }
CSLSuiteTest >> defaultTimeLimit [

	^ 10 minutes
]

{ #category : 'running' }
CSLSuiteTest >> setUp [

	super setUp.
	data := CSLData fromEnvironment.
	data ifNil: [ self skip: 'the variable CSL_DATA is not set' ]
]

{ #category : 'tests' }
CSLSuiteTest >> testFailuresAreTheListedOnes [

	| listed failures |
	listed := CSLSuite exclusions keys , CSLSuite failures keys.
	failures := data suite failures.
	self assertEmpty: (failures reject: [ :each | listed includes: each key name ]).
	self assertCollection: (failures collect: [ :each | each key name ]) hasSameElements: listed
]

{ #category : 'tests' }
CSLSuiteTest >> testSuiteIsComplete [

	| cases |
	cases := data suite cases.
	self assert: cases size equals: 845.
	self assert: (cases count: [ :each | each mode = 'citation' ]) equals: 646.
	self assert: (cases count: [ :each | each mode = 'bibliography' ]) equals: 199
]
