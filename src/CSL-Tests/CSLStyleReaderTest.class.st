Class {
	#name : 'CSLStyleReaderTest',
	#superclass : 'CSLStyleTestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLStyleReaderTest >> assert: aStyleText fails: aProblem at: aPoint [
	"The point has the column and the line."

	self should: [ CSLStyle fromString: aStyleText ] raise: CSLError withExceptionDo: [ :error |
			self assert: error problem equals: aProblem.
			self assert: error column @ error line equals: aPoint ]
]

{ #category : 'tests' }
CSLStyleReaderTest >> testADependentStyleHasAParent [

	| style |
	style := CSLStyle fromString:
		         '<style default-locale="fr-FR"><info><title>D</title><id>d</id><link rel="independent-parent" href="http://www.zotero.org/styles/parent"/></info></style>'.
	self assert: style isDependent.
	self assert: style parentId equals: 'http://www.zotero.org/styles/parent'.
	self assert: style defaultLanguage equals: 'fr-FR'
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAMacroThatCallsItselfIsAnError [

	self
		assert:
		'<style class="in-text"><macro name="a"><text macro="b"/></macro><macro name="b"><text macro="a"/></macro><citation><layout/></citation></style>'
		fails: 'the macro "a" calls itself'
		at: 81 @ 1
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAMissingMacroIsAnError [

	self
		assert: '<style class="in-text"><citation><layout><text macro="m"/></layout></citation></style>'
		fails: 'there is no macro named "m"'
		at: 42 @ 1
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAReaderThatIsNotStrictSkipsWhatItDoesNotKnow [

	| style |
	style := CSLStyleReader new
		         isStrict: false;
		         read: '<style class="in-text"><new/><citation><layout><txt/><text value="a" colour="red"/></layout></citation></style>'.
	self assert: ((self documentIn: style) in: [ :document | document textOf: (document cite: 'doe') ]) equals: 'a'
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAStyleNeedsACitation [

	self assert: '<style class="in-text"/>' fails: 'the style has no <citation> and no link to a parent' at: 1 @ 1
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAWrongValueIsAnError [

	self
		assert: '<style class="in-text"><citation><layout><text variable="title" font-style="red"/></layout></citation></style>'
		fails: '"red" is not a value of the attribute "font-style"'
		at: 42 @ 1
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAnUnknownAttributeIsAnError [

	self
		assert: '<style class="in-text"><citation><layout><text variable="title" colour="red"/></layout></citation></style>'
		fails: '<text> cannot have the attribute "colour"'
		at: 42 @ 1
]

{ #category : 'tests' }
CSLStyleReaderTest >> testAnUnknownElementIsAnError [

	self
		assert: (String lf join: #( '<style class="in-text">' '<citation><layout><txt/></layout></citation></style>' ))
		fails: '<txt> cannot stand inside <layout>'
		at: 19 @ 2
]
