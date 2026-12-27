"
I run the examples of the README and of the pages in docs. An example is a block of code marked smalltalk. A line that ends with a comment, after its full stop, says what the lines up to there print:

	3 + 4. ""7""

An example without such a line is only compiled.
The examples take their styles from the directory that CSL_DATA names, see CSLData, and download nothing.
"
Class {
	#name : 'CSLExamplesTest',
	#superclass : 'TestCase',
	#instVars : [
		'default'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'accessing' }
CSLExamplesTest >> defaultTimeLimit [

	^ 5 minutes
]

{ #category : 'helpers' }
CSLExamplesTest >> examplesIn: aString [
	"Answer the lines of each example."

	| examples current |
	examples := OrderedCollection new.
	aString lines do: [ :line |
			current ifNil: [ line = '```smalltalk' ifTrue: [ current := OrderedCollection new ] ] ifNotNil: [
					line = '```'
						ifTrue: [
								examples add: current.
								current := nil ]
						ifFalse: [ current add: line ] ] ].
	^ examples
]

{ #category : 'helpers' }
CSLExamplesTest >> resultIn: aLine [
	"Answer the text of the comment that ends the line, or nil."

	| start |
	start := aLine findString: '. "'.
	^ (start > 0 and: [ aLine endsWith: '"' ]) ifTrue: [ aLine copyFrom: start + 3 to: aLine size - 1 ]
]

{ #category : 'helpers' }
CSLExamplesTest >> runExamplesIn: aFile [

	(self examplesIn: aFile contents) do: [ :lines |
			self class compiler compile: 'example' , String cr , (String cr join: lines).
			lines doWithIndex: [ :line :index |
					(self resultIn: line) ifNotNil: [ :result |
						self
							assert: line -> (self class compiler evaluate: (String cr join: (lines first: index))) printString
							equals: line -> result ] ] ]
]

{ #category : 'running' }
CSLExamplesTest >> setUp [

	| data |
	super setUp.
	data := CSLData fromEnvironment.
	data ifNil: [ self skip: 'the variable CSL_DATA is not set' ].
	default := CSLLibrary default.
	CSLLibrary default: data library
]

{ #category : 'running' }
CSLExamplesTest >> tearDown [

	default ifNotNil: [ CSLLibrary default: default ].
	super tearDown
]

{ #category : 'tests' }
CSLExamplesTest >> testExamples [

	| directory |
	directory := CSLData repositoryDirectory.
	self runExamplesIn: directory / 'README.md'.
	(directory / 'docs') files do: [ :each | self runExamplesIn: each ]
]
