Class {
	#name : 'CSLBibTeXReaderTest',
	#superclass : 'TestCase',
	#category : 'CSL-Citezen-Tests',
	#package : 'CSL-Citezen-Tests'
}

{ #category : 'fixture' }
CSLBibTeXReaderTest >> dateInMonth: aString [
	"Answer the date of an entry of 2024 whose month is written so."

	^ (self read: (String streamContents: [ :stream | stream << '@article{a, year = 2024, month = ' << aString << '}' ])) at:
		  'issued'
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> namesIn: aString [

	^ (self read: ('@book{a, author = {{1}}}' copyReplaceAll: '{1}' with: aString)) at: 'author'
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> read: aString [

	^ (CSLBibTeXReader readAllFrom: aString) first
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testAThesis [

	| reference |
	reference := self read: '@phdthesis{a, title = {T}, school = {University}}'.
	self assert: reference type equals: 'thesis'.
	self assert: (reference at: 'genre') equals: 'PhD thesis'.
	self assert: (reference at: 'publisher') equals: 'University'
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testAnArticle [

	| reference |
	reference := self read:
		             '@Article{doe, title = {A Title}, journal = "Journal", volume = 3, number = {4}, pages = {12--15}, year = 2024, doi = {10.1/a\_b}}'.
	self assert: reference id equals: 'doe'.
	self assert: reference type equals: 'article-journal'.
	self assert: (reference at: 'title') equals: 'A Title'.
	self assert: (reference at: 'container-title') equals: 'Journal'.
	self assert: (reference at: 'volume') equals: '3'.
	self assert: (reference at: 'issue') equals: '4'.
	self assert: (reference at: 'page') equals: ('12{1}15' format: { CSLCharacters enDash }).
	self assert: (reference at: 'issued') equals: (CSLDate year: 2024).
	self assert: (reference at: 'DOI') equals: '10.1/a_b'
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testAnUnknownMonthLeavesTheYear [

	#( '{Michaelmas}' '{13}' '{}' ) do: [ :month | self assert: (self dateInMonth: month) equals: (CSLDate fromString: '2024') ]
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testAnUnknownTypeIsADocument [

	self assert: (self read: '@misc{a, title = {T}}') type equals: 'document'
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testEntriesOfCitezen [

	| set |
	set := CZBibParser parse: '@book{a, title = {T}} @book{b, title = {U}}'.
	self assert: ((CSLBibTeXReader readAll: set entries) collect: [ :each | each id ]) equals: #( 'a' 'b' )
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testMonths [

	#( '@book{a, year = 2024, month = jan}' '@book{a, year = 2024, month = 1}' '@book{a, year = 2024, month = {January}}'
	   '@book{a, year = 2024, month = "01"}' '@book{a, date = {2024-01}}' ) do: [ :source |
		self assert: ((self read: source) at: 'issued') equals: (CSLDate fromString: '2024-01') ]
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testMonthsWithADay [

	#( '"10~" # may' '{10~May}' '"10 " # may' '{May 10}' '{May~10}' ) do: [ :month |
		self assert: (self dateInMonth: month) equals: (CSLDate fromString: '2024-05-10') ]
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testNames [

	self assert: (self namesIn: 'Jane Mary Doe') equals: { (CSLName family: 'Doe' given: 'Jane Mary') }.
	self assert: (self namesIn: 'Doe, Jane and Roe, Ann') equals: {
			(CSLName family: 'Doe' given: 'Jane').
			(CSLName family: 'Roe' given: 'Ann') }.
	self assert: (self namesIn: '{Barnes and Noble}') equals: { (CSLName literal: 'Barnes and Noble') }
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testParticlesAndSuffixes [

	#( 'Ludwig van Beethoven' 'van Beethoven, Ludwig' 'van Beethoven, Jr., Ludwig' ) do: [ :source |
			| name |
			name := (self namesIn: source) first.
			self assert: name family equals: 'Beethoven'.
			self assert: name given equals: 'Ludwig'.
			self assert: name nonDroppingParticle equals: 'van' ].
	self assert: (self namesIn: 'Doe, Jr., Jane') first suffix equals: 'Jr.'
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testSeveralMonths [

	#( '{May--June}' '{May-June}' '{May/June}' '{May -- June}' ) do: [ :month |
		self assert: (self dateInMonth: month) equals: (CSLDate fromString: '2024-05/2024-06') ]
]

{ #category : 'tests' }
CSLBibTeXReaderTest >> testStringsAreReplacedAndJoined [

	self assert: ((self read: '@string{acm = "ACM"} @book{a, publisher = acm # " Press"}') at: 'publisher') equals: 'ACM Press'
]
