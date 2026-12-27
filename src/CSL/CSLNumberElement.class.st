"
I am the element <number>, which writes a number variable as a number, an ordinal (""2nd""), a long ordinal (""second"") or a roman number. A value that is not numeric is written as it is.

	<number variable=""edition"" form=""ordinal""/>
"
Class {
	#name : 'CSLNumberElement',
	#superclass : 'CSLElement',
	#instVars : [
		'variable',
		'form'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'rules' }
CSLNumberElement class >> requiredAttributes [

	^ #( 'variable' )
]

{ #category : 'rules' }
CSLNumberElement class >> rules [

	^ self join: {
			  self affixRules.
			  self displayRules.
			  self decorationRules.
			  self textCaseRules.
			  {
				  ('variable' -> CSLVocabulary numberVariables).
				  ('form' -> #( 'numeric' 'ordinal' 'long-ordinal' 'roman' )) } asDictionary }
]

{ #category : 'writing' }
CSLNumberElement >> contentIn: aContext [

	| value number |
	value := aContext textOf: variable form: nil.
	value isString ifFalse: [ ^ nil ].
	number := CSLNumber fromString: value.
	^ CSLOutputText
		  string: (self
				   textOfNumber: number
				   variable: variable
				   in: aContext
				   with: [ :part |
						   number isNumeric
							   ifTrue: [ self textOfPart: part in: aContext ]
							   ifFalse: [ part ] ])
		  role: (variable = 'citation-number' ifTrue: [ #citationNumber ])
]

{ #category : 'reading' }
CSLNumberElement >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	variable := anXMLElement attributeAt: 'variable'.
	form := anXMLElement attributeAt: 'form' ifAbsent: [ 'numeric' ]
]

{ #category : 'private' }
CSLNumberElement >> termNameIn: aContext [

	^ variable = 'locator'
		  ifTrue: [ aContext cite label ]
		  ifFalse: [ variable ]
]

{ #category : 'private' }
CSLNumberElement >> textOfPart: aString in: aContext [
	"A number with letters around it is written as it is."

	| number gender |
	(form = 'numeric' or: [ aString isEmpty or: [ (aString allSatisfy: #isDigit) not ] ]) ifTrue: [ ^ aString ].
	number := aString asInteger.
	form = 'roman' ifTrue: [ ^ CSLNumber roman: number ].
	gender := aContext locale genderOf: (self termNameIn: aContext).
	^ (form = 'long-ordinal' ifTrue: [ aContext locale longOrdinal: number gender: gender ]) ifNil: [
		  aString , (aContext locale ordinal: number gender: gender) ]
]
