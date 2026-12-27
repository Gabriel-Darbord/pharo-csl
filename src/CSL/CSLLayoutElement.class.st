"
I am the element <layout>, which writes one cite or one entry of the bibliography. My prefix and suffix go around a whole citation, or around each entry, and my decorations hold for them too.
"
Class {
	#name : 'CSLLayoutElement',
	#superclass : 'CSLParentElement',
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLLayoutElement class >> rules [

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self delimiterRules }
]

{ #category : 'writing' }
CSLLayoutElement >> contentIn: aContext [
	"The delimiter stands between the cites and not between my elements."

	| outputs |
	outputs := self outputsIn: aContext.
	^ outputs isEmpty ifFalse: [ CSLOutputGroup withAll: outputs ]
]

{ #category : 'writing' }
CSLLayoutElement >> wrap: anOutput in: aContext [
	"The decorations hold for the prefix and the suffix too."

	(anOutput isNil or: [ anOutput isBlank ]) ifTrue: [ ^ nil ].
	^ self decorate: (self enclose: anOutput) in: aContext
]

{ #category : 'writing' }
CSLLayoutElement >> wrapBlocks: somePieces in: aContext [
	"The text after the entry belongs to the line of the last block."

	| last block |
	last := somePieces last.
	(suffix isEmptyOrNil or: [ last display isNil ]) ifTrue: [ ^ self wrap: (CSLOutputGroup withAll: somePieces) in: aContext ].
	block := (CSLOutputGroup withAll: {
				          (last copy display: nil).
				          (CSLOutputText string: suffix) })
		         display: last display;
		         yourself.
	^ self
		  decorate: (CSLOutputGroup withAll: { (CSLOutputText string: (prefix ifNil: [ '' ])) } , somePieces allButLast , { block })
		  in: aContext
]
