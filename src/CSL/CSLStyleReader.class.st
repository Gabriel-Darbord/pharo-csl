"
I read styles and locales from their XML text. I check each element and each attribute against CSL 1.0.2. What it does not know, a macro that is missing or that calls itself, and a value that is not allowed are a CSLError with the line and the column.

	CSLStyleReader read: aText.
	CSLLocaleReader read: aText.

Some programs write styles with elements of their own. I skip what I do not know when I am not strict:

	CSLStyleReader new
		isStrict: false;
		read: aText
"
Class {
	#name : 'CSLStyleReader',
	#superclass : 'CSLElementReader',
	#instVars : [
		'macros',
		'macroCalls',
		'macroName'
	],
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'reading' }
CSLStyleReader class >> read: aString [
	"Answer the style that the XML text describes."

	^ self new read: aString
]

{ #category : 'accessing' }
CSLStyleReader class >> renderingElements [

	^ {
		  ('number' -> CSLNumberElement).
		  ('label' -> CSLLabelElement).
		  ('date' -> CSLDateElement).
		  ('names' -> CSLNamesElement).
		  ('group' -> CSLGroupElement).
		  ('choose' -> CSLChooseElement) } asDictionary
]

{ #category : 'accessing' }
CSLStyleReader class >> texts [
	"The attribute that says what a <text> writes."

	^ {
		  ('variable' -> CSLVariableText).
		  ('macro' -> CSLMacroText).
		  ('term' -> CSLTermText).
		  ('value' -> CSLValueText) }
]

{ #category : 'macros' }
CSLStyleReader >> addCall: aCaller at: anXMLElement [
	"The caller gets its macro when all of them are read."

	macroCalls add: {
			aCaller.
			anXMLElement.
			macroName }
]

{ #category : 'private' }
CSLStyleReader >> bibliographyRules [

	^ CSLNameOptions inheritedRules
		  at: 'hanging-indent' put: #boolean;
		  at: 'entry-spacing' put: #integer;
		  at: 'line-spacing' put: #integer;
		  at: 'second-field-align' put: #( 'flush' 'margin' );
		  at: 'subsequent-author-substitute' put: #text;
		  at: 'subsequent-author-substitute-rule' put: #( 'complete-all' 'complete-each' 'partial-each' 'partial-first' );
		  yourself
]

{ #category : 'macros' }
CSLStyleReader >> checkCallsOf: aName path: someNames checked: aSet [
	"A macro that calls itself, directly or through others, would never end."

	(aSet includes: aName) ifTrue: [ ^ self ].
	macroCalls do: [ :each |
			each third = aName ifTrue: [
					(each first name = aName or: [ someNames includes: each first name ]) ifTrue: [
						each second signalProblem: ('the macro "{1}" calls itself' format: { each first name }) ].
					self checkCallsOf: each first name path: (someNames copyWith: aName) checked: aSet ] ].
	aSet add: aName
]

{ #category : 'private' }
CSLStyleReader >> citationRules [

	^ CSLNameOptions inheritedRules
		  at: 'cite-group-delimiter' put: #text;
		  at: 'collapse' put: #( 'citation-number' 'year' 'year-suffix' 'year-suffix-ranged' );
		  at: 'year-suffix-delimiter' put: #text;
		  at: 'after-collapse-delimiter' put: #text;
		  at: 'disambiguate-add-names' put: #boolean;
		  at: 'disambiguate-add-givenname' put: #boolean;
		  at: 'disambiguate-add-year-suffix' put: #boolean;
		  at: 'givenname-disambiguation-rule'
		  put: #( 'all-names' 'all-names-with-initials' 'primary-name' 'primary-name-with-initials' 'by-cite' );
		  at: 'near-note-distance' put: #integer;
		  yourself
]

{ #category : 'macros' }
CSLStyleReader >> connectMacros [

	macroCalls do: [ :each |
			each first macro:
				(macros
					 at: each first name
					 ifAbsent: [ each second signalProblem: ('there is no macro named "{1}"' format: { each first name }) ]) ].
	macros keysDo: [ :each | self checkCallsOf: each path: #(  ) checked: Set new ]
]

{ #category : 'initialization' }
CSLStyleReader >> initialize [

	super initialize.
	macros := Dictionary new.
	macroCalls := OrderedCollection new
]

{ #category : 'reading' }
CSLStyleReader >> read: aString [

	| root style |
	root := CSLXMLReader read: aString.
	root name = 'style' ifFalse: [ root signalProblem: ('<style> was expected and not <{1}>' format: { root name }) ].
	self check: root with: self styleRules.
	style := CSLStyle new attributes: root attributes.
	root elements do: [ :each | self readChild: each into: style ].
	style isDependent ifTrue: [ ^ style ].
	style citation ifNil: [ root signalProblem: 'the style has no <citation> and no link to a parent' ].
	root requiredAttributeAt: 'class'.
	self connectMacros.
	style macros: macros.
	style areas do: #findYearSuffix.
	^ style
]

{ #category : 'private' }
CSLStyleReader >> readArea: anXMLElement rules: aDictionary [

	| area |
	self check: anXMLElement with: aDictionary.
	area := CSLArea new attributes: anXMLElement attributes.
	anXMLElement elements do: [ :each |
			each name = 'layout'
				ifTrue: [ area layout: (self readElement: each ofClass: CSLLayoutElement) ]
				ifFalse: [
						each name = 'sort'
							ifTrue: [ area sortKeys: (each elements collect: [ :key | self readSortKey: key ] thenReject: #isNil) ]
							ifFalse: [ self signalUnexpected: each in: anXMLElement name ] ] ].
	area layout ifNil: [ anXMLElement signalProblem: ('<{1}> has no <layout>' format: { anXMLElement name }) ].
	^ area
]

{ #category : 'reading' }
CSLStyleReader >> readBranch: anXMLElement [

	| hasConditions |
	(#( 'if' 'else-if' 'else' ) includes: anXMLElement name) ifFalse: [ ^ self signalUnexpected: anXMLElement in: 'choose' ].
	hasConditions := CSLCondition tests keys anySatisfy: [ :each | anXMLElement hasAttribute: each ].
	hasConditions = (anXMLElement name ~= 'else') ifFalse: [
			anXMLElement signalProblem: (hasConditions
					 ifTrue: [ '<else> cannot have a condition' ]
					 ifFalse: [ '<{1}> has no condition' format: { anXMLElement name } ]) ].
	^ self readElement: anXMLElement ofClass: CSLBranch
]

{ #category : 'private' }
CSLStyleReader >> readChild: anXMLElement into: aStyle [

	anXMLElement name = 'info' ifTrue: [ ^ self readInfo: anXMLElement into: aStyle ].
	anXMLElement name = 'locale' ifTrue: [
			^ aStyle addLocale: (CSLLocaleReader new
					   isStrict: isStrict;
					   readLocale: anXMLElement) ].
	anXMLElement name = 'macro' ifTrue: [ ^ self readMacro: anXMLElement ].
	anXMLElement name = 'citation' ifTrue: [ ^ aStyle citation: (self readArea: anXMLElement rules: self citationRules) ].
	anXMLElement name = 'bibliography' ifTrue: [ ^ aStyle bibliography: (self readArea: anXMLElement rules: self bibliographyRules) ].
	self signalUnexpected: anXMLElement in: 'style'
]

{ #category : 'private' }
CSLStyleReader >> readInfo: anXMLElement into: aStyle [

	(anXMLElement elementNamed: 'id') ifNotNil: [ :element | aStyle id: element text trimBoth ].
	(anXMLElement elementNamed: 'title') ifNotNil: [ :element | aStyle title: element text trimBoth ].
	(anXMLElement elementNamed: 'rights') ifNotNil: [ :element |
		aStyle licence: (element attributeAt: 'license' ifAbsent: [ element text trimBoth ]) ].
	(anXMLElement elementsNamed: 'link')
		detect: [ :each | (each attributeAt: 'rel') = 'independent-parent' ]
		ifFound: [ :link | aStyle parentId: (link requiredAttributeAt: 'href') ]
]

{ #category : 'private' }
CSLStyleReader >> readMacro: anXMLElement [

	| macro |
	macroName := anXMLElement requiredAttributeAt: 'name'.
	(macros includesKey: macroName) ifTrue: [ anXMLElement signalProblem: ('there are two macros named "{1}"' format: { macroName }) ].
	macro := self readElement: anXMLElement ofClass: CSLMacro.
	macros at: macroName put: macro.
	macroName := nil
]

{ #category : 'reading' }
CSLStyleReader >> readRenderingElement: anXMLElement [
	"Answer nil for an element that I skip because I am not strict."

	| class |
	anXMLElement name = 'text' ifTrue: [ ^ self readText: anXMLElement ].
	class := self class renderingElements at: anXMLElement name ifAbsent: [ ^ self signalUnexpected: anXMLElement in: 'layout' ].
	^ self readElement: anXMLElement ofClass: class
]

{ #category : 'private' }
CSLStyleReader >> readSortKey: anXMLElement [

	| key |
	anXMLElement name = 'key' ifFalse: [ ^ self signalUnexpected: anXMLElement in: 'sort' ].
	self check: anXMLElement with: CSLSortKey rules.
	key := CSLSortKey new
		       attributes: anXMLElement attributes;
		       yourself.
	key variable ifNil: [
			anXMLElement requiredAttributeAt: 'macro'.
			self addCall: key at: anXMLElement ].
	^ key
]

{ #category : 'private' }
CSLStyleReader >> readText: anXMLElement [

	self class texts do: [ :each |
		(anXMLElement hasAttribute: each key) ifTrue: [ ^ self readElement: anXMLElement ofClass: each value ] ].
	^ anXMLElement signalProblem: '<text> needs one of the attributes "variable", "macro", "term" and "value"'
]

{ #category : 'private' }
CSLStyleReader >> styleRules [

	^ CSLNameOptions inheritedRules
		  at: 'class' put: #( 'in-text' 'note' );
		  at: 'version' put: #text;
		  at: 'default-locale' put: #text;
		  at: 'demote-non-dropping-particle' put: #( 'never' 'sort-only' 'display-and-sort' );
		  at: 'initialize-with-hyphen' put: #boolean;
		  at: 'page-range-format' put: #( 'expanded' 'minimal' 'minimal-two' 'chicago' 'chicago-15' 'chicago-16' );
		  yourself
]
