Class {
	#name : 'CSLLibraryTest',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLLibraryTest >> library [

	| directory |
	directory := FileSystem memory root.
	self
		write:
			'<style class="in-text" version="1.0"><info><title>Parent</title><id>http://www.zotero.org/styles/parent</id></info><citation><layout><text term="and"/></layout></citation></style>'
		to: directory / 'styles' / 'parent.csl';
		write:
			'<style default-locale="fr-CA" version="1.0"><info><title>Child</title><id>http://www.zotero.org/styles/child</id><link rel="independent-parent" href="http://www.zotero.org/styles/parent"/></info></style>'
		to: directory / 'styles' / 'dependent' / 'child.csl';
		write: '{"primary-dialects":{"en":"en-US","fr":"fr-FR"},"language-names":{"en-US":[],"fr-FR":[],"fr-CA":[]}}'
		to: directory / 'locales' / 'locales.json'.
	#( 'en-US' '<term name="and">and</term><term name="ibid">ibid.</term><term name="in">in</term>'
	   'fr-FR' '<term name="and">et</term><term name="in">dans</term>' 'fr-CA' '<term name="in">en</term>' ) pairsDo: [
			:language
			:terms |
			self
				write: ('<locale xml:lang="{1}"><terms>{2}</terms></locale>' format: {
							 language.
							 terms })
				to: directory / 'locales' / ('locales-{1}.xml' format: { language }) ].
	^ CSLLibrary styles: directory / 'styles' locales: directory / 'locales'
]

{ #category : 'tests' }
CSLLibraryTest >> testADependentStyleIsItsParentInItsLanguage [

	| style |
	style := self library styleNamed: 'child'.
	self assert: style title equals: 'Child'.
	self assert: style defaultLanguage equals: 'fr-CA'.
	self assert: style parentId equals: 'http://www.zotero.org/styles/parent'.
	self deny: style isDependent
]

{ #category : 'tests' }
CSLLibraryTest >> testADialectFallsBackToTheMainOneAndToEnglish [

	| locale |
	locale := self library localeFor: 'fr-CA'.
	self assert: (locale term: 'in') equals: 'en'.
	self assert: (locale term: 'and') equals: 'et'.
	self assert: (locale term: 'ibid') equals: 'ibid.'
]

{ #category : 'tests' }
CSLLibraryTest >> testALanguageWithoutAFileIsEnglish [

	self assert: ((self library localeFor: 'xx-XX') term: 'and') equals: 'and'
]

{ #category : 'tests' }
CSLLibraryTest >> testAParentMustBeIndependent [

	| directory library |
	directory := FileSystem memory root.
	self
		write:
		'<style version="1.0"><info><title>Loop</title><id>http://www.zotero.org/styles/loop</id><link rel="independent-parent" href="http://www.zotero.org/styles/loop"/></info></style>'
		to: directory / 'styles' / 'dependent' / 'loop.csl'.
	library := CSLLibrary styles: directory / 'styles' locales: directory / 'locales'.
	self should: [ library styleNamed: 'loop' ] raise: CSLError withExceptionDo: [ :error |
			self
				assert: error problem
				equals: 'The style "loop" depends on "http://www.zotero.org/styles/loop", which must be an independent style' ]
]

{ #category : 'tests' }
CSLLibraryTest >> testAStyleThatDoesNotExist [

	self
		should: [ self library styleNamed: 'nothing' ]
		raise: CSLError
		withExceptionDo: [ :error | self assert: error messageText equals: 'there is no style named ''nothing''' ]
]

{ #category : 'tests' }
CSLLibraryTest >> write: aString to: aFile [

	aFile parent ensureCreateDirectory.
	aFile writeStreamDo: [ :stream | stream nextPutAll: aString ]
]
