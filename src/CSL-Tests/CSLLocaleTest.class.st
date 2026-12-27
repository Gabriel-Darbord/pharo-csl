Class {
	#name : 'CSLLocaleTest',
	#superclass : 'CSLStyleTestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLLocaleTest >> testAFormFallsBack [
	"symbol falls back to short, and all forms to long."

	self assert: (self locale term: 'page' form: 'symbol' plural: false) equals: 'p.'.
	self assert: (self locale term: 'editor' form: 'verb-short' plural: false) equals: 'edited by'.
	self assert: (self locale term: 'editor' form: 'short' plural: true) equals: 'editors'
]

{ #category : 'tests' }
CSLLocaleTest >> testAStyleChangesTerms [
	"What the style says for the dialect wins over what it says for the language, and that over what it says for all."

	| document |
	document := self documentWith:
		            '<locale xml:lang="en-US"><terms><term name="ibid">C</term></terms></locale><locale><terms><term name="ibid">A</term><term name="and">&amp;</term></terms></locale><locale xml:lang="en"><terms><term name="ibid">B</term></terms></locale><locale xml:lang="fr"><terms><term name="and">et</term></terms></locale><citation><layout><text term="ibid"/><text term="and"/></layout></citation>'.
	self assert: (document textOf: (document cite: 'doe')) equals: 'C&'
]

{ #category : 'tests' }
CSLLocaleTest >> testOrdinals [

	| locale |
	locale := self locale.
	#( 1 'st' 2 'nd' 3 'rd' 4 'th' 11 'th' 21 'st' 112 'th' ) pairsDo: [ :number :ending |
		self assert: (locale ordinal: number gender: nil) equals: ending ]
]

{ #category : 'tests' }
CSLLocaleTest >> testOrdinalsWithGender [

	| locale |
	locale := CSLLocaleReader read:
		          '<locale xml:lang="fr-FR"><terms><term name="edition" gender="feminine">edition</term><term name="ordinal">e</term><term name="ordinal-01" gender-form="feminine" match="whole-number">re</term><term name="ordinal-01" gender-form="masculine" match="whole-number">er</term></terms></locale>'.
	self assert: (locale genderOf: 'edition') equals: 'feminine'.
	self assert: (locale ordinal: 1 gender: 'feminine') equals: 're'.
	self assert: (locale ordinal: 1 gender: 'masculine') equals: 'er'.
	self assert: (locale ordinal: 21 gender: 'masculine') equals: 'e'
]

{ #category : 'tests' }
CSLLocaleTest >> testTerms [

	self assert: (self locale term: 'and') equals: 'and'.
	self assert: (self locale term: 'page' form: 'short' plural: true) equals: 'pp.'.
	self assertEmpty: (self locale term: 'nothing')
]
