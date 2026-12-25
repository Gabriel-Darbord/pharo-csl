"
I am several pieces of output with what holds for all of them: a delimiter between them, decorations, quotation marks around them, a block that they form, or a link.

	(CSLOutputGroup withAll: { (CSLOutputText string: 'Doe'). (CSLOutputText string: 'Smith') })
		delimiter: ', ';
		asPlainString. "">>> 'Doe, Smith'""
"
Class {
	#name : 'CSLOutputGroup',
	#superclass : 'CSLOutput',
	#instVars : [
		'children',
		'delimiter',
		'decorations',
		'isQuoted',
		'display',
		'link'
	],
	#category : 'CSL-Output',
	#package : 'CSL',
	#tag : 'Output'
}

{ #category : 'instance creation' }
CSLOutputGroup class >> with: anOutput [

	^ self withAll: { anOutput }
]

{ #category : 'instance creation' }
CSLOutputGroup class >> withAll: aCollection [

	^ self new
		  children: aCollection;
		  yourself
]

{ #category : 'converting' }
CSLOutputGroup >> addTokensTo: aCollection [

	| markers |
	markers := OrderedCollection new.
	display ifNotNil: [ markers add: #display -> display ].
	decorations do: [ :each | markers add: #decoration -> each ].
	isQuoted ifTrue: [ markers add: #quotes -> nil ].
	link ifNotNil: [ markers add: #link -> link ].
	markers do: [ :each | aCollection add: (CSLToken open: each key value: each value) ].
	self visibleChildren
		do: [ :each | each addTokensTo: aCollection ]
		separatedBy: [ delimiter isEmptyOrNil ifFalse: [ aCollection add: (CSLToken text: delimiter) ] ].
	markers reverseDo: [ :each | aCollection add: (CSLToken close: each key value: each value) ]
]

{ #category : 'accessing' }
CSLOutputGroup >> children [

	^ children
]

{ #category : 'accessing' }
CSLOutputGroup >> children: aCollection [

	children := aCollection asOrderedCollection
]

{ #category : 'accessing' }
CSLOutputGroup >> decorations [

	^ decorations
]

{ #category : 'accessing' }
CSLOutputGroup >> decorations: aCollection [

	decorations := aCollection
]

{ #category : 'accessing' }
CSLOutputGroup >> delimiter [

	^ delimiter
]

{ #category : 'accessing' }
CSLOutputGroup >> delimiter: aString [

	delimiter := aString
]

{ #category : 'accessing' }
CSLOutputGroup >> display [

	^ display
]

{ #category : 'accessing' }
CSLOutputGroup >> display: aString [

	display := aString
]

{ #category : 'initialization' }
CSLOutputGroup >> initialize [

	super initialize.
	decorations := #(  ).
	isQuoted := false
]

{ #category : 'testing' }
CSLOutputGroup >> isBlank [

	^ children allSatisfy: #isBlank
]

{ #category : 'accessing' }
CSLOutputGroup >> isQuoted: aBoolean [

	isQuoted := aBoolean
]

{ #category : 'accessing' }
CSLOutputGroup >> link: aString [

	link := aString
]

{ #category : 'accessing' }
CSLOutputGroup >> replace: anOutput with: anotherOutput [
	"Put the second piece in the place of the first one, wherever it is inside me. The second one may hold the first one."

	children := children collect: [ :each |
			            each == anOutput
				            ifTrue: [ anotherOutput ]
				            ifFalse: [
						            each replace: anOutput with: anotherOutput.
						            each ] ]
]

{ #category : 'enumerating' }
CSLOutputGroup >> textsDo: aBlock [

	children do: [ :each | each textsDo: aBlock ]
]

{ #category : 'private' }
CSLOutputGroup >> visibleChildren [

	^ children reject: #isBlank
]

{ #category : 'enumerating' }
CSLOutputGroup >> withAllDo: aBlock [

	super withAllDo: aBlock.
	children do: [ :each | each withAllDo: aBlock ]
]

{ #category : 'converting' }
CSLOutputGroup >> writePlainOn: aStream [

	self visibleChildren
		do: [ :each | each writePlainOn: aStream ]
		separatedBy: [ delimiter ifNotNil: [ aStream nextPutAll: delimiter ] ]
]
