"
I am one of the elements <if>, <else-if> and <else> of a <choose>. I have one condition for each value of each attribute, and my match says whether all, any or none of them must hold. An <else> has no condition.
"
Class {
	#name : 'CSLBranch',
	#superclass : 'CSLParentElement',
	#instVars : [
		'conditions',
		'match'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLBranch class >> rules [

	| dates variables |
	dates := CSLVocabulary dateVariables.
	variables := (dates , CSLVocabulary nameVariables , CSLVocabulary numberVariables , CSLVocabulary titleVariables
	              , CSLVocabulary stringVariables) asSet.
	^ {
		  ('match' -> #( 'all' 'any' 'none' )).
		  ('disambiguate' -> #boolean).
		  ('is-numeric' -> (#list -> variables)).
		  ('is-uncertain-date' -> (#list -> dates)).
		  ('locator' -> (#list -> CSLVocabulary locators)).
		  ('position' -> (#list -> #( 'first' 'subsequent' 'ibid' 'ibid-with-locator' 'near-note' ))).
		  ('type' -> (#list -> CSLVocabulary types)).
		  ('variable' -> (#list -> variables)) } asDictionary
]

{ #category : 'accessing' }
CSLBranch >> conditions [

	^ conditions
]

{ #category : 'testing' }
CSLBranch >> isChosenIn: aContext [
	"The branch <else> has no conditions."

	match = 'any' ifTrue: [ ^ conditions anySatisfy: [ :each | (each resultsIn: aContext) includes: true ] ].
	match = 'none' ifTrue: [ ^ conditions noneSatisfy: [ :each | (each resultsIn: aContext) includes: true ] ].
	^ conditions noneSatisfy: [ :each | (each resultsIn: aContext) includes: false ]
]

{ #category : 'reading' }
CSLBranch >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	match := anXMLElement attributeAt: 'match' ifAbsent: [ 'all' ].
	conditions := (CSLCondition tests keys select: [ :each | anXMLElement hasAttribute: each ]) sorted collect: [ :each |
		              CSLCondition test: each values: ((anXMLElement attributeAt: each) substrings: ' ') ]
]
