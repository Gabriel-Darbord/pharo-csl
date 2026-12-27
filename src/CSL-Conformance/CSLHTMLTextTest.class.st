"
I test how two texts in HTML are compared by their look.
"
Class {
	#name : 'CSLHTMLTextTest',
	#superclass : 'TestCase',
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'tests' }
CSLHTMLTextTest >> assert: aString differsFrom: anotherString onlyIn: aView [
	"The cause is found, and without that view the texts differ."

	| difference |
	difference := CSLDifference place: 'c1' expected: (CSLHTMLText from: aString) written: (CSLHTMLText from: anotherString).
	self deny: difference expected equals: difference written.
	difference findCauseIn: CSLDifference viewSets.
	self assert: difference cause equals: aView
]

{ #category : 'tests' }
CSLHTMLTextTest >> assert: aString looksLike: anotherString [

	self assert: (CSLHTMLText from: aString) equals: (CSLHTMLText from: anotherString)
]

{ #category : 'tests' }
CSLHTMLTextTest >> testAnotherTextHasNoCause [

	self assert: '(Doe 1999a)' differsFrom: '(Doe 1999b)' onlyIn: nil
]

{ #category : 'tests' }
CSLHTMLTextTest >> testBlocksStayApart [

	self deny: (CSLHTMLText from: '<div class="csl-left-margin">1</div>a') equals: (CSLHTMLText from: '1a')
]

{ #category : 'tests' }
CSLHTMLTextTest >> testCauses [

	self assert: 'One' differsFrom: 'one' onlyIn: 'case'.
	self assert: 'one., two' differsFrom: 'one, two' onlyIn: 'marks'.
	self assert: '<i>one</i>' differsFrom: 'one' onlyIn: 'look'.
	self assert: 'a%3Cb' differsFrom: 'a&#60;b' onlyIn: 'address'.
	self assert: '"One"' differsFrom: 'one' onlyIn: 'case+quotes'.
	self assert: '(Doe 1999; Roe 2001)' differsFrom: '(Roe 2001; Doe 1999)' onlyIn: 'order'
]

{ #category : 'tests' }
CSLHTMLTextTest >> testTheSameLookWithOtherTags [

	self assert: '<i>a</i><i>b</i>' looksLike: '<i>ab</i>'.
	self assert: '<i>a <span style="font-style:normal;">b</span></i>' looksLike: '<i>a</i> b'.
	self assert: '<b><i>a</i></b>' looksLike: '<i><b>a</b></i>'.
	self assert: 'a &#38; b' looksLike: 'a &amp; b'.
	self assert: '<div class="csl-entry"> a  b </div>' looksLike: 'a b'
]
