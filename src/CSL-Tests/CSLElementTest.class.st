Class {
	#name : 'CSLElementTest',
	#superclass : 'CSLStyleTestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLElementTest >> testADateRangeWritesTheSameYearOnce [

	self
		assert: (self write: '<date variable="issued" form="text" date-parts="year-month"/>' of: 'beethoven')
		equals: ('January{1}May 1810' format: { CSLCharacters enDash })
]

{ #category : 'tests' }
CSLElementTest >> testAFullStopIsNotDoubled [

	self assert: (self write: '<text term="no date" form="short" suffix="."/>' of: 'doe') equals: 'n.d.'.
	self assert: (self citation: '<layout suffix="."><text term="ibid"/></layout>' of: { 'doe' }) equals: 'ibid.'
]

{ #category : 'tests' }
CSLElementTest >> testAGroupIsEmptyWhenItsVariablesAre [

	self
		assert: (self write: '<group delimiter=" "><text value="at"/><text variable="publisher"/></group>' of: 'doe')
		equals: 'at Press'.
	self assertEmpty: (self write: '<group delimiter=" "><text value="at"/><text variable="publisher"/></group>' of: 'doe-b')
]

{ #category : 'tests' }
CSLElementTest >> testALabelDoesNotKeepAGroup [
	"The label describes a variable. The group looks only at the variables that are written."

	self assert: (self write: '<group><label variable="page"/><text variable="volume"/></group>' of: 'doe') equals: ''.
	self assert: (self write: '<group><label variable="page"/><text variable="page"/></group>' of: 'doe') equals: 'pages120-125'
]

{ #category : 'tests' }
CSLElementTest >> testALabelFollowsTheNumberOfPages [

	self
		assert: (self write: '<label variable="page" form="short" suffix=" "/><text variable="page"/>' of: 'doe')
		equals: 'pp. 120-125'.
	self assertEmpty: (self write: '<label variable="page"/>' of: 'doe-b')
]

{ #category : 'tests' }
CSLElementTest >> testALabelWithoutNameFollowsTheNames [
	"Without an element name, the names stand at the start."

	self
		assert: (self write: '<names variable="editor"><label prefix=" (" suffix=")"/></names>' of: 'edited')
		equals: 'Bo Adams, Cy Young (editors)'.
	self
		assert: (self write: '<names variable="editor"><label form="verb" suffix=" "/><name/></names>' of: 'edited')
		equals: 'edited by Bo Adams, Cy Young'
]

{ #category : 'tests' }
CSLElementTest >> testAMissingVariableLeavesNoAffix [

	self
		assert: (self write: '<text variable="title"/><text variable="publisher" prefix=" (" suffix=")"/>' of: 'doe-b')
		equals: 'Zebras'
]

{ #category : 'tests' }
CSLElementTest >> testAParticleStaysOrMoves [

	| names |
	names := '<citation><layout><names variable="author"><name name-as-sort-order="all"/></names></layout></citation>'.
	#( 'never' 'van Beethoven, Ludwig' 'display-and-sort' 'Beethoven, Ludwig van' ) pairsDo: [ :rule :expected |
			| document |
			document := self documentIn:
				            (self styleWith: names attributes: ('class="in-text" demote-non-dropping-particle="{1}"' format: { rule })).
			self assert: (document textOf: (document cite: 'beethoven')) equals: expected ]
]

{ #category : 'tests' }
CSLElementTest >> testASubstituteIsWrittenOnce [

	self
		assert: (self
				 write:
				 '<names variable="author"><name form="short"/><label prefix=" (" suffix=")"/><substitute><names variable="editor"/></substitute></names><names variable="editor" prefix="!"/>'
				 of: 'edited')
		equals: 'Adams, Young (editors)'
]

{ #category : 'tests' }
CSLElementTest >> testAbbreviationsAmongFullNames [

	| document |
	document := self
		            documentWith:
		            '<citation><layout><names variable="author"><name initialize="false" initialize-with=""/></names></layout></citation>'
		            references:
		            '[{"id":"a","type":"book","author":[{"family":"Li","given":"S. Yu."},{"family":"Roe","given":"Ann B."}]}]'.
	self assert: (document textOf: (document cite: 'a')) equals: 'S Yu Li, Ann B Roe'
]

{ #category : 'tests' }
CSLElementTest >> testChooseTakesTheFirstBranchThatHolds [

	| choose |
	choose := '<choose><if type="article-journal"><text value="article"/></if><else-if variable="publisher DOI" match="all"><text value="published"/></else-if><else><text value="other"/></else></choose>'.
	self assert: (self write: choose of: 'beethoven') equals: 'article'.
	self assert: (self write: choose of: 'doe') equals: 'published'.
	self assert: (self write: choose of: 'edited') equals: 'other'
]

{ #category : 'tests' }
CSLElementTest >> testDates [

	self assert: (self write: '<date variable="issued" form="text"/>' of: 'doe') equals: 'May 6, 2024'.
	self assert: (self write: '<date variable="issued" form="text" date-parts="year"/>' of: 'doe') equals: '2024'.
	self assert: (self write: '<date variable="issued" form="numeric" date-parts="year-month"/>' of: 'doe') equals: '05/2024'.
	self
		assert:
		(self
			 write: '<date variable="issued"><date-part name="day" form="ordinal" suffix=" "/><date-part name="month"/></date>'
			 of: 'doe')
		equals: '6th May'
]

{ #category : 'tests' }
CSLElementTest >> testNamesInverted [

	self
		assert: (self
				 write:
				 '<names variable="author"><name name-as-sort-order="first" initialize-with=". " and="symbol" delimiter-precedes-last="never"/></names>'
				 of: 'doe')
		equals: 'Doe, J. M., J. Smith & A. Roe'
]

{ #category : 'tests' }
CSLElementTest >> testNamesWithEtAl [

	self assert: (self write: '<names variable="author"/>' of: 'doe') equals: 'Jane Mary Doe, John Smith, Ann Roe'.
	self
		assert: (self write: '<names variable="author"><name et-al-min="3" et-al-use-first="1" form="short"/></names>' of: 'doe')
		equals: 'Doe et al.'.
	self
		assert:
		(self write: '<names variable="author"><name et-al-min="4" et-al-use-first="1" form="short" and="text"/></names>' of: 'doe')
		equals: 'Doe, Smith, and Roe'
]

{ #category : 'tests' }
CSLElementTest >> testNumbers [

	self assert: (self write: '<number variable="edition" form="ordinal"/>' of: 'doe') equals: '3rd'.
	self assert: (self write: '<number variable="edition" form="long-ordinal"/>' of: 'doe') equals: 'third'.
	self assert: (self write: '<number variable="edition" form="roman"/>' of: 'doe') equals: 'iii'
]

{ #category : 'tests' }
CSLElementTest >> testPageRanges [

	| pages |
	pages := '<citation><layout><text variable="page"/></layout></citation>'.
	#( 'minimal' '120-5' 'minimal-two' '120-25' 'expanded' '120-125' 'chicago' '120-25' ) pairsDo: [ :format :expected |
			| document |
			document := self documentIn: (self styleWith: pages attributes: ('class="in-text" page-range-format="{1}"' format: { format })).
			self assert: (document textOf: (document cite: 'doe')) equals: expected ]
]

{ #category : 'tests' }
CSLElementTest >> testPunctuationMovesIntoTheQuotes [

	self assert: (self write: '<text variable="title" quotes="true"/><text value=", 1"/>' of: 'doe-b') equals: '[[Zebras,]] 1'
]

{ #category : 'tests' }
CSLElementTest >> testPunctuationMovesOutOfItalics [
	"A mark that meets another one goes away, whatever the format around it."

	self
		assert: (self htmlOf: '<group delimiter=". "><text value="One." font-style="italic"/><text value="Two"/></group>' of: 'doe')
		equals: '<i>One.</i> Two'
]

{ #category : 'tests' }
CSLElementTest >> testQuotesInsideQuotesAreInnerOnes [

	self assert: (self write: '<text variable="title" quotes="true"/>' of: 'beethoven') equals: '[[On small [things]]]'
]

{ #category : 'tests' }
CSLElementTest >> testTextWritesATermAValueAndAMacro [

	self assert: (self write: '<text term="no date" form="short"/>' of: 'doe') equals: 'n.d.'.
	self assert: (self write: '<text value="in"/>' of: 'doe') equals: 'in'.
	self
		assert: ((self documentWith:
				  '<macro name="m"><text variable="title"/></macro><citation><layout><text macro="m" prefix="* "/></layout></citation>') in: [
				 :document | document textOf: (document cite: 'doe-b') ])
		equals: '* Zebras'
]

{ #category : 'tests' }
CSLElementTest >> testTextWritesAVariable [

	self assert: (self write: '<text variable="title"/>' of: 'doe-b') equals: 'Zebras'
]

{ #category : 'tests' }
CSLElementTest >> testTheFormatOfNameAppliesToEachName [

	self
		assert: (self htmlOf: '<names variable="editor"><name font-style="italic" delimiter="; "/></names>' of: 'edited')
		equals: '<i>Bo Adams</i>; <i>Cy Young</i>'
]

{ #category : 'tests' }
CSLElementTest >> testTitleCaseNeedsEnglish [

	self assert: (self write: '<text variable="title" text-case="title"/>' of: 'doe') equals: 'A History of the iPad'
]

{ #category : 'tests' }
CSLElementTest >> testTitleCaseWithTheLanguageCodeOfLibraries [
	"Libraries write the code eng for English."

	| document |
	document := self
		            documentWith: '<citation><layout delimiter="; "><text variable="title" text-case="title"/></layout></citation>'
		            references:
		            '[{"id":"a","type":"book","title":"one word","language":"eng"},{"id":"b","type":"book","title":"ein wort","language":"ger"}]'.
	self assert: (document textOf: (document add: (CSLCitation ids: #( 'a' 'b' )))) equals: 'One Word; ein wort'
]
