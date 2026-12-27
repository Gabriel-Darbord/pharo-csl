Class {
	#name : 'CSLXMLReaderTest',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-References',
	#package : 'CSL-Tests',
	#tag : 'References'
}

{ #category : 'tests' }
CSLXMLReaderTest >> assert: aString failsAtLine: aLine column: aColumn with: aText [

	| error |
	error := [
		         CSLXMLReader read: aString.
		         nil ]
		         on: CSLError
		         do: [ :each | each ].
	self assert: error isNotNil.
	self assert: error problem equals: aText.
	self assert: error line -> error column equals: aLine -> aColumn
]

{ #category : 'tests' }
CSLXMLReaderTest >> testAMissingClosingTagSaysItsPlace [

	self
		assert: '<a>
 <b>'
		failsAtLine: 2
		column: 2
		with: '<b> has no closing tag'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testAWrongClosingTagSaysItsPlace [

	self
		assert: '<a>
  <b></c>
</a>'
		failsAtLine: 2
		column: 6
		with: '</b> was expected'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testAnAttributeWrittenTwiceSaysItsPlace [

	self
		assert: '<a b="1" b="2"/>'
		failsAtLine: 1
		column: 10
		with: 'the attribute "b" is written twice'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testAnEmptyTextIsAnError [

	self
		assert: ''
		failsAtLine: 1
		column: 1
		with: 'an XML element was expected'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testAnUnknownReferenceSaysItsPlace [

	self
		assert: '<a>x&nbsp;</a>'
		failsAtLine: 1
		column: 5
		with: 'the character reference "&nbsp;" is not known'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testReadsADocumentType [

	self assert: (CSLXMLReader read: '<!DOCTYPE a [ <!ELEMENT a EMPTY> ]><a/>') name equals: 'a'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testReadsCharacterReferences [

	| root |
	root := CSLXMLReader read: '<a b="&lt;&#65;&#x42;&quot;">&amp;&apos;&gt;<![CDATA[<&]]></a>'.
	self assert: (root attributeAt: 'b') equals: '<AB"'.
	self assert: root text equals: '&''><&'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testReadsElementsAttributesAndText [

	| root |
	root := CSLXMLReader read: '<?xml version="1.0"?><!-- a --><cs:style version=''1.0'' xml:lang="fr">un<b/>deux</cs:style>'.
	self assert: root name equals: 'style'.
	self assert: (root attributeAt: 'version') equals: '1.0'.
	self assert: (root attributeAt: 'xml:lang') equals: 'fr'.
	self assert: root elements size equals: 1.
	self assert: root text equals: 'undeux'
]

{ #category : 'tests' }
CSLXMLReaderTest >> testTextAfterTheRootIsAnError [

	self
		assert: '<a/>b'
		failsAtLine: 1
		column: 5
		with: 'there is text after the last element'
]
