Class {
	#name : 'CSLNameTest',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-References',
	#package : 'CSL-Tests',
	#tag : 'References'
}

{ #category : 'tests' }
CSLNameTest >> assert: aName hasFamily: aFamily given: aGiven dropping: aDropping nonDropping: aNonDropping [

	self assert: aName family equals: aFamily.
	self assert: aName given equals: aGiven.
	self assert: aName droppingParticle equals: aDropping.
	self assert: aName nonDroppingParticle equals: aNonDropping
]

{ #category : 'tests' }
CSLNameTest >> testAQuotedFamilyNameKeepsItsParticle [

	self
		assert: (CSLName family: '"van Gogh"' given: 'Vincent')
		hasFamily: 'van Gogh'
		given: 'Vincent'
		dropping: nil
		nonDropping: nil
]

{ #category : 'tests' }
CSLNameTest >> testChineseNamesHaveAStaticOrder [

	| name |
	name := CSLName family: (String with: (Character value: 16r6BDB)) given: (String with: (Character value: 16r6CFD)).
	self assert: name hasStaticOrdering.
	self deny: (CSLName family: 'Mao' given: 'Zedong') hasStaticOrdering
]

{ #category : 'tests' }
CSLNameTest >> testEqualNames [

	self assert: (CSLName family: 'Doe' given: 'Jane') equals: (CSLName family: 'Doe' given: 'Jane').
	self deny: (CSLName family: 'Doe' given: 'Jane') equals: (CSLName family: 'Doe' given: 'John')
]

{ #category : 'tests' }
CSLNameTest >> testParticlesAreLeftWhenTheSourceSaysSo [

	self
		assert: (CSLName fromDictionary: {
					 ('family' -> 'van Gogh').
					 ('parse-names' -> false) } asDictionary)
		hasFamily: 'van Gogh'
		given: nil
		dropping: nil
		nonDropping: nil
]

{ #category : 'tests' }
CSLNameTest >> testParticlesOfTheFamilyName [

	self
		assert: (CSLName family: 'van der Vlist' given: 'Eric')
		hasFamily: 'Vlist'
		given: 'Eric'
		dropping: nil
		nonDropping: 'van der'.
	self
		assert: (CSLName family: 'al-Ahmad' given: 'Ali')
		hasFamily: 'Ahmad'
		given: 'Ali'
		dropping: nil
		nonDropping: 'al-'.
	self
		assert: (CSLName family: 'd''Artagnan' given: 'Charles')
		hasFamily: 'Artagnan'
		given: 'Charles'
		dropping: nil
		nonDropping: 'd'''
]

{ #category : 'tests' }
CSLNameTest >> testParticlesOfTheGivenName [

	self
		assert: (CSLName family: 'La Fontaine' given: 'Jean de')
		hasFamily: 'La Fontaine'
		given: 'Jean'
		dropping: 'de'
		nonDropping: nil
]

{ #category : 'tests' }
CSLNameTest >> testReadsTheKeysOfJSON [

	| name |
	name := CSLName fromDictionary: {
			        ('family' -> 'Gaulle').
			        ('given' -> 'Charles').
			        ('non-dropping-particle' -> 'de').
			        ('static-ordering' -> true) } asDictionary.
	self assert: name nonDroppingParticle equals: 'de'.
	self assert: name hasStaticOrdering.
	name := CSLName fromDictionary: { ('literal' -> 'de facto group') } asDictionary.
	self assert: name isLiteral.
	self assert: name literal equals: 'de facto group'
]

{ #category : 'tests' }
CSLNameTest >> testSmallNamesAreNoParticles [

	self
		assert: (CSLName family: 'plato' given: nil)
		hasFamily: 'plato'
		given: nil
		dropping: nil
		nonDropping: nil.
	self
		assert: (CSLName family: 'cummings' given: 'e. e.')
		hasFamily: 'cummings'
		given: 'e. e.'
		dropping: nil
		nonDropping: nil
]

{ #category : 'tests' }
CSLNameTest >> testSuffixInsideTheGivenName [

	| name |
	name := CSLName family: 'Doe' given: 'John, III'.
	self assert: name given equals: 'John'.
	self assert: name suffix equals: 'III'.
	self deny: name hasCommaSuffix.
	name := CSLName family: 'Doe' given: 'John,! Jr.'.
	self assert: name suffix equals: 'Jr.'.
	self assert: name hasCommaSuffix
]
