"
I am the element <group>. I put my delimiter between the elements inside me, and I write nothing when all the variables that they ask for are empty: ""In: "" alone is never written.

	<group delimiter="" ""><text term=""in""/><text variable=""container-title""/></group>
"
Class {
	#name : 'CSLGroupElement',
	#superclass : 'CSLParentElement',
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLGroupElement class >> rules [

	^ self join: {
			  self affixRules.
			  self decorationRules.
			  self delimiterRules.
			  self displayRules }
]

{ #category : 'writing' }
CSLGroupElement >> contentIn: aContext [

	^ aContext group: [ super contentIn: aContext ]
]
