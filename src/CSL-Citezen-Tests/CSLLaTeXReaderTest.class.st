Class {
	#name : 'CSLLaTeXReaderTest',
	#superclass : 'TestCase',
	#category : 'CSL-Citezen-Tests',
	#package : 'CSL-Citezen-Tests'
}

{ #category : 'tests' }
CSLLaTeXReaderTest >> assert: aSource reads: aString [

	self assert: (CSLLaTeXReader read: aSource) equals: aString
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testAccents [

	| expected |
	expected := 'caf' , (Character value: 16rE9) asString.
	self assert: 'caf\''e' reads: expected.
	self assert: 'caf\''{e}' reads: expected.
	self assert: 'caf{\''e}' reads: expected.
	self assert: 'caf\'' e' reads: expected.
	self assert: '\v{c}\c c' reads: (String with: (Character value: 16r10D) with: (Character value: 16rE7)).
	self assert: '\''{\i}' reads: (Character value: 16rED) asString
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testAnAccentThatUnicodeHasNoLetterFor [

	self assert: '\"q' reads: 'q' , (Character value: 16r308) asString
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testAnUnknownCommandLeavesItsText [

	self assert: '\foo{a} b' reads: 'a b'
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testBracesInATitleKeepTheCase [

	self
		assert: (CSLLaTeXReader readTitle: 'The {IBM} {\''E}')
		equals: 'The <span class="nocase">IBM</span> ' , (Character value: 16rC9) asString.
	self assert: 'The {IBM}' reads: 'The IBM'
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testDashesAndQuotes [

	self assert: '1-2' reads: '1-2'.
	self assert: '1--2' reads: ('1{1}2' format: { CSLCharacters enDash }).
	self assert: '1---2' reads: ('1{1}2' format: { (Character value: 16r2014) }).
	self assert: '``a'''' b''s' reads: ('{1}a{2} b''s' format: {
				 (Character value: 16r201C).
				 (Character value: 16r201D) })
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testMath [

	self assert: '$x^2_{10}$ a_b' reads: 'x<sup>2</sup><sub>10</sub> a_b'
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testStyles [

	self assert: '\emph{a} {\bf b} c' reads: '<i>a</i> <b>b</b> c'.
	self assert: '\textit{a \textbf{b}}' reads: '<i>a <b>b</b></i>'
]

{ #category : 'tests' }
CSLLaTeXReaderTest >> testSymbols [

	self assert: '\ss' reads: (Character value: 16rDF) asString.
	self assert: '\o re' reads: (Character value: 16rF8) asString , 're'.
	self assert: 'A \& B \% \_ \$' reads: 'A & B % _ $'
]
