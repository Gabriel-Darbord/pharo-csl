"
I am the element <text variable=""...""/>, which writes the value of a variable. A number variable gets the range delimiter of the language, and the identifiers DOI, URL, PMID and PMCID become links.

	<text variable=""title"" form=""short"" font-style=""italic""/>
"
Class {
	#name : 'CSLVariableText',
	#superclass : 'CSLElement',
	#instVars : [
		'variable',
		'form'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'accessing' }
CSLVariableText class >> addresses [
	"What stands before each identifier in the address of its link, from appendix VI of the specification."

	^ {
		  ('URL' -> '').
		  ('DOI' -> 'https://doi.org/').
		  ('PMID' -> 'https://www.ncbi.nlm.nih.gov/pubmed/').
		  ('PMCID' -> 'https://www.ncbi.nlm.nih.gov/pmc/articles/') } asDictionary
]

{ #category : 'accessing' }
CSLVariableText class >> rules [

	^ self join: {
			  self textRules.
			  {
				  ('variable' -> (CSLVocabulary stringVariables , CSLVocabulary titleVariables , CSLVocabulary numberVariables)).
				  ('form' -> #( 'long' 'short' )) } asDictionary }
]

{ #category : 'private' }
CSLVariableText >> addressOf: aString [
	"Answer where the link goes, or nil when there is none. References come from many sources, so a URL is a link only when it leads to a page: 'javascript:...' would run a program."

	| base address |
	base := self class addresses at: variable ifAbsent: [ ^ nil ].
	address := aString trimBoth.
	(#( 'https://' 'http://' 'ftp://' ) anySatisfy: [ :each | address asLowercase beginsWith: each ]) ifTrue: [ ^ address ].
	^ base isEmpty ifFalse: [ base , address ]
]

{ #category : 'writing' }
CSLVariableText >> contentIn: aContext [

	| value |
	value := aContext textOf: variable form: form.
	value isString ifFalse: [ ^ nil ].
	variable = 'citation-number' ifTrue: [ ^ CSLOutputText string: value role: #citationNumber ].
	variable = 'year-suffix' ifTrue: [ ^ CSLOutputText string: value role: #yearSuffix ].
	(CSLVocabulary kindOfVariable: variable) = #number ifFalse: [ ^ CSLRichTextParser parse: value ].
	^ CSLRichTextParser parse: (self
			   textOfNumber: (CSLNumber fromString: value)
			   variable: variable
			   in: aContext
			   with: [ :part | part ])
]

{ #category : 'testing' }
CSLVariableText >> placesYearSuffix [
	"The label of a reference ends with the letter too."

	^ variable = 'year-suffix' or: [ variable = 'citation-label' ]
]

{ #category : 'reading' }
CSLVariableText >> readFrom: anXMLElement in: aReader [

	super readFrom: anXMLElement in: aReader.
	variable := anXMLElement attributeAt: 'variable'.
	form := anXMLElement attributeAt: 'form'
]

{ #category : 'writing' }
CSLVariableText >> wrap: anOutput in: aContext [
	"The address in the prefix, such as https://doi.org/, belongs to the link. Other texts around the identifier do not."

	| address index |
	(anOutput isNil or: [ anOutput isBlank or: [ aContext isLinking not ] ]) ifTrue: [ ^ super wrap: anOutput in: aContext ].
	address := self addressOf: (aContext unsuppressedValueOf: variable).
	address ifNil: [ ^ super wrap: anOutput in: aContext ].
	index := (prefix ifNil: [ '' ]) findString: 'http'.
	^ self
		  enclose: ((CSLOutputGroup withAll: {
						    (CSLOutputText string: (index = 0
									      ifTrue: [ '' ]
									      ifFalse: [ prefix allButFirst: index - 1 ])).
						    (self decorate: anOutput in: aContext) })
				   link: address;
				   yourself)
		  with: (index = 0
				   ifTrue: [ prefix ]
				   ifFalse: [ prefix first: index - 1 ])
]
