"
I am the element <substitute> of <names>. When there are no names, I write the first of my elements that has something to write, and its variables are not written again.
"
Class {
	#name : 'CSLSubstituteElement',
	#superclass : 'CSLParentElement',
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'writing' }
CSLSubstituteElement >> contentIn: aContext [
	"Answer what my first element with a text writes."

	children do: [ :each | (each outputIn: aContext) ifNotNil: [ :output | ^ output ] ].
	^ nil
]
