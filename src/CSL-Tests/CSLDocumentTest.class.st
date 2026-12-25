Class {
	#name : 'CSLDocumentTest',
	#superclass : 'CSLStyleTestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLDocumentTest >> authorDate [
	"Answer a document in a style such as (Doe 2024a)."

	^ self authorDate: 'disambiguate-add-year-suffix="true"'
]

{ #category : 'tests' }
CSLDocumentTest >> authorDate: attributes [

	^ self documentWith:
		  ('<citation {1}><sort><key variable="issued"/></sort><layout prefix="(" suffix=")" delimiter="; "><group delimiter=" "><names variable="author"><name form="short" et-al-min="3" et-al-use-first="1"/></names><date variable="issued"><date-part name="year"/></date><text variable="locator"/></group></layout></citation><bibliography><sort><key variable="title"/></sort><layout suffix="."><names variable="author"><name name-as-sort-order="all"/></names><text variable="title" prefix=", "/><date variable="issued" prefix=", "><date-part name="year"/></date></layout></bibliography>'
			   format: { attributes })
]

{ #category : 'tests' }
CSLDocumentTest >> citeAll: someIds in: aDocument [

	^ aDocument add: (CSLCitation withAll: (someIds collect: [ :each | CSLCite id: each ]))
]

{ #category : 'tests' }
CSLDocumentTest >> numbered: attributes [

	^ self documentWith:
		  ('<citation {1}><sort><key variable="citation-number"/></sort><layout prefix="[" suffix="]" delimiter=", "><text variable="citation-number"/></layout></citation>'
			   format: { attributes })
]

{ #category : 'tests' }
CSLDocumentTest >> testANewCitationSaysWhichOnesChange [

	| document first |
	document := self authorDate.
	first := document cite: 'doe'.
	document cite: 'beethoven'.
	self assert: (document citationsChangedBy: [ document cite: 'doe-b' ]) asArray equals: { first }.
	self assert: (document textOf: first) equals: '(Doe et al. 2024a)'.
	self assertEmpty: (document citationsChangedBy: [ document cite: 'edited' ])
]

{ #category : 'tests' }
CSLDocumentTest >> testAYearLetterFollowsTheOrderOfTheBibliography [

	| document |
	document := self authorDate.
	self citeAll: #( 'doe-b' ) in: document.
	self citeAll: #( 'doe-c' 'doe' ) in: document.
	self assert: document citationTexts equals: #( '(Doe et al. 2024c)' '(Doe et al. 2024b; Doe et al. 2024a)' ).
	self
		assert: document bibliographyEntries asArray
		equals: #( 'Doe, Jane Mary, Smith, John, Roe, Ann, A history of the iPad, 2024a.'
			   'Doe, Jane Mary, Brown, John, Roe, Ann, Lions, 2024b.' 'Doe, Jane Mary, Smith, John, Roe, Ann, Zebras, 2024c.' )
]

{ #category : 'tests' }
CSLDocumentTest >> testAnUnknownReferenceIsAnError [

	self
		should: [ self authorDate cite: 'nobody' ]
		raise: CSLError
		withExceptionDo: [ :error | self assert: error problem equals: 'No reference has the id "nobody"' ]
]

{ #category : 'tests' }
CSLDocumentTest >> testCitesAreSorted [

	| document |
	document := self authorDate.
	self citeAll: #( 'doe' 'beethoven' 'doe-alone' ) in: document.
	self assert: document citationTexts first equals: '(van Beethoven 1810; Doe 2020; Doe et al. 2024)'
]

{ #category : 'tests' }
CSLDocumentTest >> testCollapsingYears [

	| document |
	document := self authorDate: 'collapse="year" disambiguate-add-year-suffix="true"'.
	self citeAll: #( 'doe-c' 'doe-b' ) in: document.
	self assert: document citationTexts first equals: '(Doe et al. 2024a, 2024b)'
]

{ #category : 'tests' }
CSLDocumentTest >> testGivenNamesAreAdded [
	"By default given names tell cites apart. With this rule they tell people apart."

	| document |
	document := self authorDate: 'disambiguate-add-givenname="true" givenname-disambiguation-rule="primary-name"'.
	self citeAll: #( 'doe' ) in: document.
	self citeAll: #( 'doe-alone' ) in: document.
	self assert: document citationTexts equals: #( '(Jane Mary Doe et al. 2024)' '(Richard Doe 2020)' )
]

{ #category : 'tests' }
CSLDocumentTest >> testMovingACitationChangesNumbers [

	| document first second |
	document := self numbered: ''.
	first := document cite: 'doe'.
	second := document cite: 'doe-b'.
	self assert: document citationTexts equals: #( '[1]' '[2]' ).
	self assertCollection: (document citationsChangedBy: [ document move: second to: 1 ]) hasSameElements: {
			first.
			second }.
	self assert: document citations asArray equals: {
			second.
			first }.
	self assert: (document textOf: first) equals: '[2]'
]

{ #category : 'tests' }
CSLDocumentTest >> testNamesAreAddedUntilReferencesDiffer [

	| document |
	document := self authorDate: 'disambiguate-add-names="true"'.
	self citeAll: #( 'doe' ) in: document.
	self citeAll: #( 'doe-c' ) in: document.
	self assert: document citationTexts equals: #( '(Doe, Smith, et al. 2024)' '(Doe, Brown, et al. 2024)' )
]

{ #category : 'tests' }
CSLDocumentTest >> testNumbersFollowTheCitations [

	| document |
	document := self numbered: 'collapse="citation-number"'.
	self citeAll: #( 'edited' ) in: document.
	self citeAll: #( 'doe-c' 'doe-b' 'doe' 'edited' ) in: document.
	self assert: document citationTexts equals: {
			'[1]'.
			('[1{1}4]' format: { CSLCharacters enDash }) }
]

{ #category : 'tests' }
CSLDocumentTest >> testPositions [

	| document |
	document := self documentIn: (self
			             styleWith:
			             '<citation near-note-distance="2"><layout><choose><if position="ibid-with-locator"><text term="ibid"/><text variable="locator" prefix=" "/></if><else-if position="ibid"><text term="ibid"/></else-if><else-if position="near-note"><text value="near "/><text variable="first-reference-note-number"/></else-if><else-if position="subsequent"><text value="far "/><text variable="first-reference-note-number"/></else-if><else><text variable="title"/></else></choose></layout></citation>'
			             attributes: 'class="note"').
	document cite: 'doe-b'.
	document cite: 'doe-b'.
	document add: (CSLCitation with: ((CSLCite id: 'doe-b')
				  locator: '7';
				  yourself)).
	#( 'edited' 'doe-b' 'edited' 'doe-c' 'doe-alone' 'doe-b' ) do: [ :each | document cite: each ].
	self assert: document citationTexts equals: #( 'Zebras' 'Ibid.' 'Ibid. 7' 'Essays' 'near 1' 'near 4' 'Lions' 'Alone' 'far 1' )
]

{ #category : 'tests' }
CSLDocumentTest >> testReferencesWithoutACitation [

	| document |
	document := self authorDate.
	document includeAll.
	self assert: document bibliographyEntries size equals: self references size
]

{ #category : 'tests' }
CSLDocumentTest >> testRemovingACitation [

	| document first |
	document := self numbered: ''.
	first := document cite: 'doe'.
	document cite: 'doe-b'.
	document remove: first.
	self assert: document citationTexts equals: #( '[1]' )
]

{ #category : 'tests' }
CSLDocumentTest >> testSubsequentAuthorsAreReplaced [

	| document |
	document := self documentWith:
		            '<citation><layout><text variable="title"/></layout></citation><bibliography subsequent-author-substitute="---"><sort><key variable="author"/><key variable="title"/></sort><layout><names variable="author"><name form="short"/></names><text variable="title" prefix=", "/></layout></bibliography>'.
	document include: #( 'doe' 'doe-b' 'doe-alone' ).
	self
		assert: document bibliographyEntries asArray
		equals: #( 'Doe, Smith, Roe, A history of the iPad' '---, Zebras' 'Doe, Alone' )
]

{ #category : 'tests' }
CSLDocumentTest >> testTheAuthorCanBeHidden [

	| document |
	document := self authorDate.
	self
		assert: (document textOf: (document add: (CSLCitation with: ((CSLCite id: 'doe-alone')
							    hidesAuthor: true;
							    yourself))))
		equals: '(2020)'
]
