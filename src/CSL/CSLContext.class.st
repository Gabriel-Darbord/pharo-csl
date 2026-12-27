"
I am what the elements of a style know while they write one reference: the style and its locale, the entry of the reference with its number, its year letter and what else makes it different from the others, and the cite with its locator and position. In a bibliography there is no cite.

I also count the variables that the elements ask for and those that had a value. A group writes nothing when all the variables that it asked for were empty.

	(CSLContext style: aStyle locale: aLocale)
		area: aStyle bibliography;
		entry: anEntry
"
Class {
	#name : 'CSLContext',
	#superclass : 'Object',
	#instVars : [
		'style',
		'locale',
		'cite',
		'area',
		'sortKey',
		'suppressed',
		'calls',
		'renders',
		'used',
		'parentNames',
		'waitsForYearSuffix',
		'hidesNames',
		'entry',
		'isLinking',
		'conditionCount'
	],
	#category : 'CSL-Elements',
	#package : 'CSL',
	#tag : 'Elements'
}

{ #category : 'instance creation' }
CSLContext class >> style: aStyle locale: aLocale [

	^ self new
		  setStyle: aStyle locale: aLocale;
		  yourself
]

{ #category : 'disambiguation' }
CSLContext >> addedNamesFor: aNameOptions [
	"Answer how many names more than the style asks for are written. An entry of the bibliography shows at least the names that keep the cites apart, and may show enough of them already."

	| added |
	added := entry expansion addedNames.
	(added = 0 or: [ self isBibliography not or: [ aNameOptions useFirst isNil ] ]) ifTrue: [ ^ added ].
	^ (style citationUseFirst + added - aNameOptions useFirst max: 0) min: added
]

{ #category : 'accessing' }
CSLContext >> area [
	"Answer the part of the style that writes: its citation or its bibliography."

	^ area
]

{ #category : 'accessing' }
CSLContext >> area: anArea [

	area := anArea
]

{ #category : 'accessing' }
CSLContext >> cite [

	^ cite
]

{ #category : 'accessing' }
CSLContext >> cite: aCite [

	cite := aCite.
	(cite isNotNil and: [ cite hidesAuthor ]) ifTrue: [ hidesNames := true ]
]

{ #category : 'disambiguation' }
CSLContext >> conditionCount [
	"Answer how many disambiguate conditions were asked."

	^ conditionCount
]

{ #category : 'variables' }
CSLContext >> dateOf: aVariable [
	"The caller says with note:hasValue: whether it wrote a part of the date."

	| date |
	date := self valueOf: aVariable.
	^ (date isNotNil and: [ date isNotEmpty ]) ifTrue: [ date ]
]

{ #category : 'accessing' }
CSLContext >> entry [

	^ entry
]

{ #category : 'accessing' }
CSLContext >> entry: anEntry [
	"The year letter follows the first year, unless the style places it by itself."

	entry := anEntry.
	waitsForYearSuffix := entry expansion yearSuffix isNotNil and: [ style placesYearSuffix not ]
]

{ #category : 'accessing' }
CSLContext >> expansion [

	^ entry expansion
]

{ #category : 'variables' }
CSLContext >> firstPage [

	^ (entry reference at: 'page-first') ifNil: [
		  (entry reference at: 'page') ifNotNil: [ :page | (CSLNumber fromString: page) parts first ] ]
]

{ #category : 'groups' }
CSLContext >> group: aBlock [
	"Evaluate the block, which answers output or nil. Answer nil also when it asked for variables and all of them were empty. For what is around it, an output counts as a variable with a value, and a group without output as an empty one."

	| callsBefore rendersBefore output |
	callsBefore := calls.
	rendersBefore := renders.
	output := aBlock value.
	(calls > callsBefore and: [ renders = rendersBefore ]) ifTrue: [ output := nil ].
	output ifNotNil: [
			calls := calls + 1.
			renders := renders + 1 ].
	^ output
]

{ #category : 'variables' }
CSLContext >> hasValue: aVariable [
	"For the conditions of a style, which also see a variable that was written in the place of another one."

	| value |
	value := self unsuppressedValueOf: aVariable.
	^ value isNotNil and: [ value isNotEmpty ]
]

{ #category : 'accessing' }
CSLContext >> hidesNames: aBoolean [

	hidesNames := aBoolean
]

{ #category : 'initialization' }
CSLContext >> initialize [

	super initialize.
	suppressed := Set new.
	used := OrderedCollection new.
	calls := 0.
	renders := 0.
	conditionCount := 0.
	waitsForYearSuffix := false.
	hidesNames := false.
	isLinking := false
]

{ #category : 'testing' }
CSLContext >> isBibliography [

	^ area == style bibliography
]

{ #category : 'testing' }
CSLContext >> isEnglish [
	"Libraries also write 'eng'."

	^ #( 'en' 'eng' ) includes: (self language trimBoth copyUpTo: $-) asLowercase
]

{ #category : 'testing' }
CSLContext >> isLinking [
	"Whether identifiers such as a DOI become links."

	^ isLinking
]

{ #category : 'accessing' }
CSLContext >> isLinking: aBoolean [

	isLinking := aBoolean
]

{ #category : 'testing' }
CSLContext >> isSorting [

	^ sortKey isNotNil
]

{ #category : 'testing' }
CSLContext >> isSubsequent [

	^ cite isNotNil and: [ cite isSubsequent ]
]

{ #category : 'accessing' }
CSLContext >> language [
	"Answer the language of the reference. A reference without one has the language of the style."

	^ (self reference at: 'language') ifNil: [ style defaultLanguage ]
]

{ #category : 'accessing' }
CSLContext >> locale [

	^ locale
]

{ #category : 'accessing' }
CSLContext >> nameOptionsFor: aNameElement [
	"Answer the options of a list of names. They come from the style, from its citation or bibliography, and from the element itself. A sort key can replace them."

	^ (sortKey ifNil: [ area ]) optionsOf: aNameElement ifAbsentPut: [
			  CSLNameOptions withAll: {
					  style nameAttributes.
					  area nameAttributes.
					  aNameElement attributes.
					  (sortKey ifNil: [ Dictionary new ] ifNotNil: [ sortKey nameAttributes ]) } ]
]

{ #category : 'variables' }
CSLContext >> namesOf: aVariable [

	| names |
	names := self valueOf: aVariable.
	self note: aVariable hasValue: names isEmptyOrNil not.
	^ names isEmptyOrNil ifFalse: [ names ]
]

{ #category : 'variables' }
CSLContext >> note: aVariable hasValue: aBoolean [

	calls := calls + 1.
	aBoolean ifTrue: [
			renders := renders + 1.
			used add: aVariable ]
]

{ #category : 'names' }
CSLContext >> parentNames [
	"Answer the names element whose substitute is being written, or nil."

	^ parentNames
]

{ #category : 'accessing' }
CSLContext >> reference [

	^ entry reference
]

{ #category : 'initialization' }
CSLContext >> setStyle: aStyle locale: aLocale [

	style := aStyle.
	locale := aLocale
]

{ #category : 'accessing' }
CSLContext >> sortKey [

	^ sortKey
]

{ #category : 'accessing' }
CSLContext >> sortKey: aSortKey [

	sortKey := aSortKey
]

{ #category : 'accessing' }
CSLContext >> style [

	^ style
]

{ #category : 'names' }
CSLContext >> substituteFor: aNamesElement with: aBlock [
	"The variables that are written as a substitute are not written a second time."

	| usedBefore parentBefore output |
	usedBefore := used size.
	parentBefore := parentNames.
	parentNames := aNamesElement.
	output := aBlock value.
	parentNames := parentBefore.
	output ifNotNil: [ usedBefore + 1 to: used size do: [ :index | suppressed add: (used at: index) ] ].
	^ output
]

{ #category : 'names' }
CSLContext >> suppress: aVariable [
	"The variable was written in the place of another one, and is empty from now on."

	suppressed add: aVariable
]

{ #category : 'disambiguation' }
CSLContext >> takeCondition [
	"Answer whether the next disambiguate condition holds. They hold one after the other, only as many as the reference needs."

	self isSorting ifTrue: [ ^ false ].
	conditionCount := conditionCount + 1.
	^ conditionCount <= entry expansion conditionCount
]

{ #category : 'names' }
CSLContext >> takeHiding [
	"Answer whether the names must be left out, which holds once."

	| result |
	result := hidesNames.
	hidesNames := false.
	^ result
]

{ #category : 'dates' }
CSLContext >> takeYearSuffix [
	"Answer the letter when the first year waits for it, or nil."

	waitsForYearSuffix ifFalse: [ ^ nil ].
	waitsForYearSuffix := false.
	^ entry expansion yearSuffixText
]

{ #category : 'variables' }
CSLContext >> textOf: aVariable form: aForm [
	"Answer the value of a variable that is no date and no name, or nil. The short form falls back to the long one. A missing year letter does not make a group empty."

	| text |
	aForm = 'short' ifTrue: [ text := self valueOf: aVariable , '-short' ].
	text ifNil: [ text := self valueOf: aVariable ].
	(aVariable = 'year-suffix' and: [ text isNil ]) ifTrue: [ ^ nil ].
	self note: aVariable hasValue: text isEmptyOrNil not.
	^ text isEmptyOrNil ifFalse: [ text ]
]

{ #category : 'variables' }
CSLContext >> unsuppressedValueOf: aVariable [
	"Some variables come from the document and not from the reference."

	aVariable = 'citation-number' ifTrue: [ ^ entry number ifNotNil: [ :number | number asString ] ].
	aVariable = 'locator' ifTrue: [ ^ cite ifNotNil: [ cite locator ] ].
	aVariable = 'year-suffix' ifTrue: [ ^ entry expansion yearSuffixText ].
	aVariable = 'first-reference-note-number' ifTrue: [
		^ (cite isNotNil and: [ cite firstNoteNumber isNotNil ]) ifTrue: [ cite firstNoteNumber asString ] ].
	aVariable = 'citation-label' ifTrue: [ ^ entry citationLabel ].
	aVariable = 'page-first' ifTrue: [ ^ self firstPage ].
	^ entry reference at: aVariable
]

{ #category : 'variables' }
CSLContext >> valueOf: aVariable [

	(suppressed includes: aVariable) ifTrue: [ ^ nil ].
	^ self unsuppressedValueOf: aVariable
]

{ #category : 'accessing' }
CSLContext >> variableNameOptions [
	"Answer the options for names that a sort key asks for by variable: only its own ones."

	^ sortKey optionsOf: sortKey ifAbsentPut: [ CSLNameOptions withAll: { sortKey nameAttributes } ]
]
