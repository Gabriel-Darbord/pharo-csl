"
I am a piece of output that shows names, and I know them. With the role #names I am everything that a names element wrote; with the role #person I am one name of it. I know all the names of the reference, also the ones that ""et al."" hides.

A document looks at me to tell references apart, to group cites, and to replace the names that a bibliography repeats:

	(output firstWithRole: #names) names
"
Class {
	#name : 'CSLNamesOutput',
	#superclass : 'CSLOutputGroup',
	#instVars : [
		'names'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'accessing' }
CSLNamesOutput >> hiddenCount [
	"Answer how many names 'et al.' stands for."

	^ names size - self persons size max: 0
]

{ #category : 'initialization' }
CSLNamesOutput >> initialize [

	super initialize.
	names := #(  )
]

{ #category : 'accessing' }
CSLNamesOutput >> names [

	^ names
]

{ #category : 'accessing' }
CSLNamesOutput >> names: aCollection [

	names := aCollection
]

{ #category : 'accessing' }
CSLNamesOutput >> persons [
	"Answer one piece of output for each name that is shown."

	^ self allWithRole: #person
]
