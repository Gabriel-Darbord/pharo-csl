Class {
	#name : 'CSLFormatTest',
	#superclass : 'CSLStyleTestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'tests' }
CSLFormatTest >> decorations [

	^ '<text value="a &amp; b_c" font-style="italic"/><text value="d" font-weight="bold" prefix=" "/><text value="e" font-variant="small-caps" prefix=" "/><text value="2" vertical-align="sup"/>'
]

{ #category : 'tests' }
CSLFormatTest >> testADOIIsALink [

	| layout |
	layout := '<text variable="DOI" prefix="doi:"/>'.
	self
		assert: (self write: layout of: 'doe' in: CSLHTMLFormat new)
		equals: '  <div class="csl-entry">doi:<a href="https://doi.org/10.1000/1">10.1000/1</a></div>'.
	self assert: (self write: layout of: 'doe' in: CSLMarkdownFormat new) equals: 'doi:[10.1000/1](<https://doi.org/10.1000/1>)'.
	self assert: (self write: layout of: 'doe' in: CSLLaTeXFormat new) equals: 'doi:\href{https://doi.org/10.1000/1}{10.1000/1}'.
	self assert: (self write: layout of: 'doe' in: CSLPlainTextFormat new) equals: 'doi:10.1000/1'
]

{ #category : 'tests' }
CSLFormatTest >> testAFormatOfAProgram [

	self assert: (self write: '<text value="a" font-style="italic"/>' of: 'doe' in: CSLSlashFormat new) equals: '/a/'
]

{ #category : 'tests' }
CSLFormatTest >> testAPrefixWithTheAddressIsInTheLink [

	self
		assert: (self write: '<text variable="DOI" prefix="https://doi.org/"/>' of: 'doe' in: CSLMarkdownFormat new)
		equals: '[https://doi.org/10.1000/1](<https://doi.org/10.1000/1>)'
]

{ #category : 'tests' }
CSLFormatTest >> testBibliographyInHTML [

	| document |
	document := self documentWith:
		            '<citation><layout><text variable="title"/></layout></citation><bibliography><layout><text variable="title"/></layout></bibliography>'.
	document
		format: CSLHTMLFormat new;
		include: #( 'doe-b' ).
	self
		assert: document bibliography lines asArray
		equals: #( '<div class="csl-bib-body">' '  <div class="csl-entry">Zebras</div>' '</div>' )
]

{ #category : 'tests' }
CSLFormatTest >> testDecorationInsideATitle [

	| layout |
	layout := '<text variable="title" font-style="italic"/>'.
	self
		assert: (self write: layout of: 'beethoven' in: CSLHTMLFormat new)
		equals: '  <div class="csl-entry"><i>On <span style="font-style:normal;">small</span> [[things]]</i></div>'.
	self
		assert: (self write: layout of: 'beethoven' in: CSLMarkdownFormat new)
		equals: '*On <span style="font-style:normal;">small</span> \[\[things\]\]*'.
	self assert: (self write: layout of: 'beethoven' in: CSLLaTeXFormat new) equals: '\textit{On \textup{small} [[things]]}'
]

{ #category : 'tests' }
CSLFormatTest >> testHTML [

	self
		assert: (self write: self decorations of: 'doe' in: CSLHTMLFormat new)
		equals: '  <div class="csl-entry"><i>a &#38; b_c</i> <b>d</b> <span style="font-variant:small-caps;">e</span><sup>2</sup></div>'
]

{ #category : 'tests' }
CSLFormatTest >> testLaTeX [

	self
		assert: (self write: self decorations of: 'doe' in: CSLLaTeXFormat new)
		equals: '\textit{a \& b\_c} \textbf{d} \textsc{e}\textsuperscript{2}'
]

{ #category : 'tests' }
CSLFormatTest >> testLinesInLaTeX [
	"After \\ LaTeX would take the bracket as an option."

	self
		assert: (self write: '<text value="a" display="block"/><text value="[b]" display="block"/>' of: 'doe' in: CSLLaTeXFormat new)
		equals: 'a\newline' , String lf , '[b]'
]

{ #category : 'tests' }
CSLFormatTest >> testLinksCanBeOff [

	| document |
	document := self documentWith:
		            '<citation><layout><text variable="title"/></layout></citation><bibliography><layout><text variable="DOI"/></layout></bibliography>'.
	document
		format: CSLMarkdownFormat new;
		isLinking: false;
		include: #( 'doe' ).
	self assert: document bibliography equals: '10.1000/1'
]

{ #category : 'tests' }
CSLFormatTest >> testMarkdown [

	self
		assert: (self write: self decorations of: 'doe' in: CSLMarkdownFormat new)
		equals: '*a \& b\_c* **d** <span style="font-variant:small-caps;">e</span><sup>2</sup>'
]

{ #category : 'tests' }
CSLFormatTest >> testNumbersInMarkdownStartNoList [

	self assert: (self write: '<text value="1. a"/>' of: 'doe' in: CSLMarkdownFormat new) equals: '1\. a'.
	self assert: (self write: '<text value="2024) a"/>' of: 'doe' in: CSLMarkdownFormat new) equals: '2024\) a'.
	self assert: (self write: '<text value="1a. b"/>' of: 'doe' in: CSLMarkdownFormat new) equals: '1a. b'
]

{ #category : 'tests' }
CSLFormatTest >> testOnlyAnAddressOfAPageIsALink [

	#( 'javascript:alert(1)' ' JavaScript:alert(1)' 'data:text/html,x' 'www.example.org' ) do: [ :address |
			self deny: ((self writeAddress: address in: CSLHTMLFormat new) includesSubstring: 'href').
			self deny: ((self writeAddress: address in: CSLMarkdownFormat new) includesSubstring: '](').
			self deny: ((self writeAddress: address in: CSLLaTeXFormat new) includesSubstring: 'href') ].
	self assert:
		((self writeAddress: 'HTTPS://example.org/a' in: CSLHTMLFormat new) includesSubstring: 'href="HTTPS://example.org/a"')
]

{ #category : 'tests' }
CSLFormatTest >> testPlainText [

	self assert: (self write: self decorations of: 'doe' in: CSLPlainTextFormat new) equals: 'a & b_c d e2'
]

{ #category : 'tests' }
CSLFormatTest >> testSignsOfLaTeX [

	| format |
	format := CSLLaTeXFormat new.
	self assert: (format text: 'a < b > c | d') equals: 'a \textless{} b \textgreater{} c \textbar{} d'.
	self assert: (format text: 'a--b---c-d') equals: 'a-{}-b-{}-{}-c-d'.
	self assert: (format link: 'x' to: 'https://example.org/a{b%20#c--d') equals: '\href{https://example.org/a\%7Bb\%20\#c--d}{x}'
]

{ #category : 'tests' }
CSLFormatTest >> write: aLayout of: anId in: aFormat [

	| document |
	document := self documentWith:
		            ('<citation><layout><text variable="title"/></layout></citation><bibliography><layout>{1}</layout></bibliography>'
			             format: { aLayout }).
	document format: aFormat.
	document include: { anId }.
	^ document bibliographyEntries first
]

{ #category : 'fixture' }
CSLFormatTest >> writeAddress: anAddress in: aFormat [
	"Answer the entry of a page with the address."

	| document reference |
	reference := CSLReference new
		             id: 'page';
		             at: 'URL' put: anAddress;
		             yourself.
	document := self documentWith:
		            '<citation><layout><text variable="URL"/></layout></citation><bibliography><layout><text variable="URL"/></layout></bibliography>'.
	document addReferences: { reference }.
	document include: { 'page' }.
	document format: aFormat.
	^ document bibliographyEntries first
]
