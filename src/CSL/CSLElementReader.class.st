"
I turn XML elements into the elements of a style. I compare each attribute with the rules of the class that takes it, and signal a CSLError at the place of the element when it does not fit.

When I am not strict, I skip the elements and attributes that CSL 1.0.2 does not know. Use this for styles written with extensions such as CSL-M.
"
Class {
	#name : 'CSLElementReader',
	#superclass : 'Object',
	#instVars : [
		'isStrict',
		'rules'
	],
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'checking' }
CSLElementReader >> check: anXMLElement with: aDictionary [

	anXMLElement attributes keysAndValuesDo: [ :name :value |
			(name = 'xmlns' or: [ name includes: $: ]) ifFalse: [
					aDictionary
						at: name
						ifPresent: [ :rule | (self is: value allowedBy: rule) ifFalse: [ self signalValue: value of: name in: anXMLElement ] ]
						ifAbsent: [
								isStrict ifTrue: [
										anXMLElement signalProblem: ('<{1}> cannot have the attribute "{2}"' format: {
													 anXMLElement name.
													 name }) ] ] ] ]
]

{ #category : 'initialization' }
CSLElementReader >> initialize [

	super initialize.
	isStrict := true.
	rules := IdentityDictionary new
]

{ #category : 'checking' }
CSLElementReader >> is: aString allowedBy: aRule [
	"A rule is #text, #boolean, #integer, a collection with the allowed values, or #list -> a collection when the attribute holds several of them."

	aRule = #text ifTrue: [ ^ true ].
	aRule = #boolean ifTrue: [ ^ #( 'true' 'false' ) includes: aString ].
	aRule = #integer ifTrue: [ ^ aString trimBoth isNotEmpty and: [ aString trimBoth allSatisfy: #isDigit ] ].
	aRule isCollection ifTrue: [ ^ aRule includes: aString ].
	^ aString trimBoth isNotEmpty and: [ (aString substrings: ' ') allSatisfy: [ :each | aRule value includes: each ] ]
]

{ #category : 'accessing' }
CSLElementReader >> isStrict: aBoolean [

	isStrict := aBoolean
]

{ #category : 'reading' }
CSLElementReader >> readElement: anXMLElement ofClass: aClass [

	^ self readElement: anXMLElement ofClass: aClass rules: (rules at: aClass ifAbsentPut: [ aClass rules ])
]

{ #category : 'reading' }
CSLElementReader >> readElement: anXMLElement ofClass: aClass rules: aDictionary [

	self check: anXMLElement with: aDictionary.
	aClass isLeaf ifTrue: [
		anXMLElement elements ifNotEmpty: [ :elements | self signalUnexpected: elements first in: anXMLElement name ] ].
	aClass requiredAttributes do: [ :each | (aDictionary includesKey: each) ifTrue: [ anXMLElement requiredAttributeAt: each ] ].
	^ aClass new
		  readFrom: anXMLElement in: self;
		  yourself
]

{ #category : 'errors' }
CSLElementReader >> signalUnexpected: anXMLElement in: aString [
	"Answer nil when I am not strict."

	^ isStrict ifTrue: [
			  anXMLElement signalProblem: ('<{1}> cannot stand inside <{2}>' format: {
						   anXMLElement name.
						   aString }) ]
]

{ #category : 'checking' }
CSLElementReader >> signalValue: aString of: aName in: anXMLElement [
	"Attributes that take part in a computation must have a value that I know, also when I am not strict."

	isStrict ifTrue: [
			anXMLElement signalProblem: ('"{1}" is not a value of the attribute "{2}"' format: {
						 aString.
						 aName }) ].
	anXMLElement attributes removeKey: aName
]
