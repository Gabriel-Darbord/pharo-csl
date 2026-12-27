"
I am the element <choose>. My children are branches, and I write the elements of the first one whose conditions hold. The delimiter of a group around me also goes between these elements.

	<choose><if type=""book""><text variable=""publisher""/></if><else><text variable=""URL""/></else></choose>
"
Class {
	#name : 'CSLChooseElement',
	#superclass : 'CSLParentElement',
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'writing' }
CSLChooseElement >> addOutputTo: aCollection in: aContext [
	"The elements of the branch stand directly in the group around me, with its delimiter between them."

	children detect: [ :each | each isChosenIn: aContext ] ifFound: [ :branch | aCollection addAll: (branch outputsIn: aContext) ]
]

{ #category : 'writing' }
CSLChooseElement >> contentIn: aContext [

	| outputs |
	outputs := OrderedCollection new.
	self addOutputTo: outputs in: aContext.
	^ outputs isEmpty ifFalse: [ CSLOutputGroup withAll: outputs ]
]

{ #category : 'reading' }
CSLChooseElement >> readFrom: anXMLElement in: aReader [

	children := anXMLElement elements collect: [ :each | aReader readBranch: each ] thenReject: #isNil.
	(anXMLElement elements isEmpty or: [ anXMLElement elements first name ~= 'if' ]) ifTrue: [
		anXMLElement signalProblem: '<choose> must start with <if>' ]
]
