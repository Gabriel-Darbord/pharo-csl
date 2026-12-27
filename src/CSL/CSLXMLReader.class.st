"
I read the XML text of a style or a locale and answer its root element. I read elements, attributes, text, CDATA sections and the predefined and numeric character references; I skip comments, processing instructions and a document type. I do not read entities that a document type declares.

Every element keeps its place in the text, which general XML parsers do not give after the parsing, and which the errors of a style need.

	CSLXMLReader read: '<style version=""1.0""><info/></style>'
"
Class {
	#name : 'CSLXMLReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'position'
	],
	#category : 'CSL-XML',
	#package : 'CSL',
	#tag : 'XML'
}

{ #category : 'reading' }
CSLXMLReader class >> read: aString [
	"Answer the root element of the XML text."

	^ self new read: aString
]

{ #category : 'testing' }
CSLXMLReader >> atEnd [

	^ position > source size
]

{ #category : 'reading' }
CSLXMLReader >> characterNamed: aString at: aPosition [
	"The predefined references, and numeric ones such as #233 and #xE9."

	| code |
	aString = 'amp' ifTrue: [ ^ $& ].
	aString = 'lt' ifTrue: [ ^ $< ].
	aString = 'gt' ifTrue: [ ^ $> ].
	aString = 'quot' ifTrue: [ ^ $" ].
	aString = 'apos' ifTrue: [ ^ $' ].
	code := (aString beginsWith: '#x')
		        ifTrue: [ self numberIn: (aString allButFirst: 2) asUppercase base: 16 ]
		        ifFalse: [ (aString beginsWith: '#') ifTrue: [ self numberIn: aString allButFirst base: 10 ] ].
	(code isNotNil and: [ code between: 1 and: 16r10FFFF ]) ifTrue: [ ^ Character value: code ].
	position := aPosition.
	^ self signalProblem: ('the character reference "&{1};" is not known' format: { aString })
]

{ #category : 'private' }
CSLXMLReader >> expect: aString [

	(self isAt: aString) ifFalse: [ self signalProblem: ('"{1}" was expected' format: { aString }) ].
	position := position + aString size
]

{ #category : 'testing' }
CSLXMLReader >> isAt: aString [

	^ source includesSubstring: aString at: position
]

{ #category : 'testing' }
CSLXMLReader >> isNamePart: aCharacter [

	^ aCharacter isAlphaNumeric or: [ '-_:.' includes: aCharacter ]
]

{ #category : 'testing' }
CSLXMLReader >> isNameStart: aCharacter [

	^ aCharacter isLetter or: [ aCharacter = $_ ]
]

{ #category : 'private' }
CSLXMLReader >> localName: aString [
	"The name without a namespace prefix."

	| colon |
	colon := aString indexOf: $:.
	^ aString copyFrom: colon + 1 to: aString size
]

{ #category : 'private' }
CSLXMLReader >> numberIn: aString base: anInteger [
	"Answer nil when the string is not a number in the base."

	^ (aString isNotEmpty and: [ aString allSatisfy: [ :each | each digitValue between: 0 and: anInteger - 1 ] ]) ifTrue: [
		  aString inject: 0 into: [ :sum :each | sum * anInteger + each digitValue ] ]
]

{ #category : 'private' }
CSLXMLReader >> peek [

	^ source at: position ifAbsent: [ self signalProblem: 'the text ends too early' ]
]

{ #category : 'reading' }
CSLXMLReader >> read: aString [

	| root |
	source := aString.
	position := (aString isNotEmpty and: [ aString first codePoint = 16rFEFF ])
		            ifTrue: [ 2 ]
		            ifFalse: [ 1 ].
	self skipMisc.
	(self atEnd not and: [ self peek = $< ]) ifFalse: [ self signalProblem: 'an XML element was expected' ].
	root := self readElement.
	self skipMisc.
	self atEnd ifFalse: [ self signalProblem: 'there is text after the last element' ].
	^ root
]

{ #category : 'reading' }
CSLXMLReader >> readAttributeValue [
	"A line break or a tab inside a value is a space, but one that is written as a character reference stays."

	| quote end start |
	quote := self peek.
	(#( $" $' ) includes: quote) ifFalse: [ self signalProblem: 'a quoted value was expected' ].
	end := source indexOf: quote startingAt: position + 1.
	end = 0 ifTrue: [ self signalProblem: 'the value of the attribute does not end' ].
	start := position + 1.
	position := end + 1.
	^ self textFrom: start to: end - 1 collect: [ :each |
			  each isSeparator
				  ifTrue: [ Character space ]
				  ifFalse: [ each ] ]
]

{ #category : 'reading' }
CSLXMLReader >> readAttributesOf: anElement [

	| name start |
	[
		self skipSpaces.
		self atEnd ifTrue: [ self signalProblem: 'the text ends inside a tag' ].
		'/>' includes: self peek ] whileFalse: [
			start := position.
			name := self readName.
			self skipSpaces.
			self expect: '='.
			self skipSpaces.
			(anElement attributes includesKey: name) ifTrue: [
					position := start.
					self signalProblem: ('the attribute "{1}" is written twice' format: { name }) ].
			anElement attributes at: name put: self readAttributeValue ]
]

{ #category : 'reading' }
CSLXMLReader >> readContentOf: anElement [
	"Read until the closing tag of the element, which is left unread."

	[ self atEnd or: [ self isAt: '</' ] ] whileFalse: [
			self peek = $<
				ifFalse: [ anElement children add: self readText ]
				ifTrue: [
						(self isAt: '<![CDATA[')
							ifTrue: [ anElement children add: (self readFrom: '<![CDATA[' to: ']]>') ]
							ifFalse: [ self skipMarkup ifFalse: [ anElement children add: self readElement ] ] ] ]
]

{ #category : 'reading' }
CSLXMLReader >> readElement [
	"The position is on the < of an opening tag."

	| element tag start |
	start := position.
	position := position + 1.
	tag := self readName.
	element := CSLXMLElement named: (self localName: tag) in: source at: start.
	self readAttributesOf: element.
	self peek = $/ ifTrue: [
			position := position + 1.
			self expect: '>'.
			^ element ].
	self expect: '>'.
	self readContentOf: element.
	self atEnd ifTrue: [ element signalProblem: ('<{1}> has no closing tag' format: { tag }) ].
	start := position.
	position := position + 2.
	self readName = tag ifFalse: [
			position := start.
			self signalProblem: ('</{1}> was expected' format: { tag }) ].
	self skipSpaces.
	self expect: '>'.
	^ element
]

{ #category : 'reading' }
CSLXMLReader >> readFrom: anOpening to: aClosing [
	"Answer what is between the two marks, and move after the second one."

	| end text |
	end := source findString: aClosing startingAt: position + anOpening size.
	end = 0 ifTrue: [
			self signalProblem: ('"{1}" has no "{2}"' format: {
						 anOpening.
						 aClosing }) ].
	text := source copyFrom: position + anOpening size to: end - 1.
	position := end + aClosing size.
	^ text
]

{ #category : 'reading' }
CSLXMLReader >> readName [

	| start |
	start := position.
	(self atEnd not and: [ self isNameStart: self peek ]) ifFalse: [ self signalProblem: 'a name was expected' ].
	[ self atEnd or: [ (self isNamePart: self peek) not ] ] whileFalse: [ position := position + 1 ].
	^ source copyFrom: start to: position - 1
]

{ #category : 'reading' }
CSLXMLReader >> readText [

	| end text |
	end := source indexOf: $< startingAt: position ifAbsent: [ source size + 1 ].
	text := self textFrom: position to: end - 1 collect: [ :each | each ].
	position := end.
	^ text
]

{ #category : 'private' }
CSLXMLReader >> replaceReferencesFrom: start to: end collect: aBlock [

	| index semicolon |
	index := start.
	^ String streamContents: [ :stream |
			  [ index <= end ] whileTrue: [
					  (source at: index) = $&
						  ifFalse: [
								  stream nextPut: (aBlock value: (source at: index)).
								  index := index + 1 ]
						  ifTrue: [
								  semicolon := source indexOf: $; startingAt: index ifAbsent: [ end + 1 ].
								  semicolon > end ifTrue: [
										  position := index.
										  self signalProblem: 'a character reference does not end with ";"' ].
								  stream nextPut: (self characterNamed: (source copyFrom: index + 1 to: semicolon - 1) at: index).
								  index := semicolon + 1 ] ] ]
]

{ #category : 'signalling' }
CSLXMLReader >> signalProblem: aString [

	^ CSLError signal: aString in: source at: position
]

{ #category : 'skipping' }
CSLXMLReader >> skipDocumentType [

	| depth |
	(self isAt: '<!DOCTYPE') ifFalse: [ ^ false ].
	depth := 0.
	[
		self atEnd ifTrue: [ self signalProblem: 'the document type does not end' ].
		self peek = $[ ifTrue: [ depth := depth + 1 ].
		self peek = $] ifTrue: [ depth := depth - 1 ].
		position := position + 1.
		depth = 0 and: [ (source at: position - 1) = $> ] ] whileFalse.
	^ true
]

{ #category : 'skipping' }
CSLXMLReader >> skipMarkup [
	"Skip a comment or a processing instruction, and answer whether there was one."

	(self isAt: '<!--') ifTrue: [
			self readFrom: '<!--' to: '-->'.
			^ true ].
	(self isAt: '<?') ifTrue: [
			self readFrom: '<?' to: '?>'.
			^ true ].
	^ false
]

{ #category : 'skipping' }
CSLXMLReader >> skipMisc [
	"Skip spaces, comments, processing instructions and a document type."

	[
		self skipSpaces.
		self skipMarkup or: [ self skipDocumentType ] ] whileTrue
]

{ #category : 'skipping' }
CSLXMLReader >> skipSpaces [

	[ self atEnd not and: [ self peek isSeparator ] ] whileTrue: [ position := position + 1 ]
]

{ #category : 'reading' }
CSLXMLReader >> textFrom: start to: end collect: aBlock [
	"Answer the text with its character references replaced. The block changes the characters that are written as themselves."

	| text |
	text := source copyFrom: start to: end.
	^ (text includes: $&)
		  ifTrue: [ self replaceReferencesFrom: start to: end collect: aBlock ]
		  ifFalse: [ text collect: aBlock ]
]
