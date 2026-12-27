"
I make small styles and documents for my subclasses. My language has only the terms that the tests need, so no test reads a file or the network.

	self
		citation: '<layout><text variable=""title""/></layout>'
		of: { 'one' }
"
Class {
	#name : 'CSLStyleTestCase',
	#superclass : 'TestCase',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'testing' }
CSLStyleTestCase class >> isAbstract [

	^ self = CSLStyleTestCase
]

{ #category : 'fixture' }
CSLStyleTestCase >> citation: aLayout of: someIds [
	"Answer the text of one citation of all the references."

	| document |
	document := self documentWith: ('<citation>{1}</citation>' format: { aLayout }).
	^ document textOf: (document add: (CSLCitation withAll: (someIds collect: [ :each | CSLCite id: each ])))
]

{ #category : 'fixture' }
CSLStyleTestCase >> documentIn: aStyle [

	^ (CSLDocument style: aStyle locale: self locale)
		  addReferences: self references;
		  yourself
]

{ #category : 'fixture' }
CSLStyleTestCase >> documentWith: aString [

	^ self documentIn: (self styleWith: aString)
]

{ #category : 'fixture' }
CSLStyleTestCase >> documentWith: aString references: aJSON [

	^ (CSLDocument style: (self styleWith: aString) locale: self locale)
		  addReferences: (CSLReferenceReader readAllFrom: aJSON);
		  yourself
]

{ #category : 'fixture' }
CSLStyleTestCase >> htmlOf: anElement of: anId [
	"Answer what the element of a layout writes about the reference, as HTML."

	| document |
	document := self documentWith: ('<citation><layout>{1}</layout></citation>' format: { anElement }).
	document format: CSLHTMLFormat new.
	^ document textOf: (document cite: anId)
]

{ #category : 'fixture' }
CSLStyleTestCase >> locale [

	^ CSLLocaleReader read: '<locale xml:lang="en-US">
<style-options punctuation-in-quote="true"/>
<date form="text"><date-part name="month" suffix=" "/><date-part name="day" suffix=", "/><date-part name="year"/></date>
<date form="numeric"><date-part name="month" form="numeric-leading-zeros" suffix="/"/><date-part name="year"/></date>
<terms>
<term name="and">and</term><term name="et-al">et al.</term><term name="ibid">ibid.</term>
<term name="no date">no date</term><term name="no date" form="short">n.d.</term>
<term name="open-quote">[[</term><term name="close-quote">]]</term>
<term name="open-inner-quote">[</term><term name="close-inner-quote">]</term>
<term name="page-range-delimiter">-</term>
<term name="month-01">January</term><term name="month-05">May</term><term name="month-05" form="short">May</term>
<term name="month-06">June</term><term name="season-01">Spring</term>
<term name="ordinal">th</term><term name="ordinal-01">st</term><term name="ordinal-02">nd</term><term name="ordinal-03">rd</term>
<term name="ordinal-11">th</term><term name="ordinal-12">th</term><term name="ordinal-13">th</term>
<term name="long-ordinal-03">third</term>
<term name="page"><single>page</single><multiple>pages</multiple></term>
<term name="page" form="short"><single>p.</single><multiple>pp.</multiple></term>
<term name="editor"><single>editor</single><multiple>editors</multiple></term>
<term name="editor" form="verb">edited by</term>
</terms></locale>'
]

{ #category : 'fixture' }
CSLStyleTestCase >> references [

	^ CSLReferenceReader readAllFrom: '[
{"id":"doe","type":"book","title":"A history of the iPad","publisher":"Press","edition":3,"page":"120-125","DOI":"10.1000/1",
 "author":[{"family":"Doe","given":"Jane Mary"},{"family":"Smith","given":"John"},{"family":"Roe","given":"Ann"}],"issued":{"date-parts":[[2024,5,6]]}},
{"id":"doe-b","type":"book","title":"Zebras",
 "author":[{"family":"Doe","given":"Jane Mary"},{"family":"Smith","given":"John"},{"family":"Roe","given":"Ann"}],"issued":{"date-parts":[[2024]]}},
{"id":"doe-c","type":"book","title":"Lions",
 "author":[{"family":"Doe","given":"Jane Mary"},{"family":"Brown","given":"John"},{"family":"Roe","given":"Ann"}],"issued":{"date-parts":[[2024]]}},
{"id":"beethoven","type":"article-journal","title":"On <i>small</i> \"things\"",
 "author":[{"family":"Beethoven","non-dropping-particle":"van","given":"Ludwig"}],"issued":{"date-parts":[[1810,1],[1810,5]]}},
{"id":"edited","type":"book","title":"Essays","editor":[{"family":"Adams","given":"Bo"},{"family":"Young","given":"Cy"}]},
{"id":"doe-alone","type":"book","title":"Alone","author":[{"family":"Doe","given":"Richard"}],"issued":{"date-parts":[[2020]]}}
]'
]

{ #category : 'fixture' }
CSLStyleTestCase >> styleWith: aString [
	"The string has what follows the <info> of the style."

	^ self styleWith: aString attributes: 'class="in-text"'
]

{ #category : 'fixture' }
CSLStyleTestCase >> styleWith: aString attributes: anotherString [

	^ CSLStyle fromString:
		  ('<style xmlns="http://purl.org/net/xbiblio/csl" version="1.0" {1}><info><title>Test</title><id>test</id></info>{2}</style>'
			   format: {
					   anotherString.
					   aString })
]

{ #category : 'fixture' }
CSLStyleTestCase >> write: anElement of: anId [
	"Answer what the element of a layout writes about the reference."

	^ self citation: ('<layout>{1}</layout>' format: { anElement }) of: { anId }
]
