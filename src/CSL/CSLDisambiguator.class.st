"
I change the expansions of entries until their cites differ, as far as the style allows it. I follow the order of the specification:
1. show initials or full given names of the names that are shown;
2. show more names of the ones that ""et al."" hides, with initials or given names where these help;
3. let the disambiguate conditions of the style hold;
4. put a letter after the year, in the order of the entries.
A step that does not tell two cites apart is taken back. I compare the texts of the cites as they look after the first one, without a locator, so that two references stay different in a later note too.
	CSLDisambiguator disambiguate: entries style: style locale: locale
"
Class {
	#name : 'CSLDisambiguator',
	#superclass : 'Object',
	#instVars : [
		'style',
		'locale',
		'area',
		'entries',
		'outputs',
		'conditionCounts'
	],
	#category : 'CSL-Document',
	#package : 'CSL',
	#tag : 'Document'
}

{ #category : 'instance creation' }
CSLDisambiguator class >> disambiguate: someEntries style: aStyle locale: aLocale [
	"The letters of the years follow the order of the entries."

	self new
		setEntries: someEntries style: aStyle locale: aLocale;
		run
]

{ #category : 'given names' }
CSLDisambiguator >> addExpandedNamesTo: aSet [
	"Show one hidden name more, in one form after the other."

	| before hiddenCount |
	before := aSet first expansion addedNames.
	hiddenCount := self hiddenCountOf: aSet.
	1 to: hiddenCount do: [ :count |
			self change: aSet by: [ :each | each addedNames: before + count ].
			(self expandNameAt: (self personsOf: aSet first) size of: aSet from: 0) ifNotNil: [ :sets | ^ sets ] ].
	hiddenCount > 0 ifTrue: [ self change: aSet by: [ :each | each addedNames: before ] ].
	^ { aSet }
]

{ #category : 'names' }
CSLDisambiguator >> addNamesTo: aSet [
	"Show one name more until some cites differ. The ones that are still the same go on from there."

	| before hiddenCount |
	before := aSet first expansion addedNames.
	hiddenCount := self hiddenCountOf: aSet.
	1 to: hiddenCount do: [ :count |
			self change: aSet by: [ :each | each addedNames: before + count ].
			(self split: aSet then: [ :each | self addNamesTo: each ]) ifNotNil: [ :sets | ^ sets ] ].
	hiddenCount > 0 ifTrue: [ self change: aSet by: [ :each | each addedNames: before ] ].
	^ { aSet }
]

{ #category : 'testing' }
CSLDisambiguator >> addsGivenNames [

	^ area isTrue: 'disambiguate-add-givenname'
]

{ #category : 'testing' }
CSLDisambiguator >> addsNames [

	^ area isTrue: 'disambiguate-add-names'
]

{ #category : 'comparing' }
CSLDisambiguator >> ambiguousSetsOf: someEntries [

	^ (self groupsOf: someEntries by: [ :each | self keyOf: each ]) select: [ :each | each size > 1 ]
]

{ #category : 'changing' }
CSLDisambiguator >> change: aSet by: aBlock [

	aSet do: [ :each |
			outputs removeKey: each ifAbsent: [ ].
			aBlock value: each expansion ]
]

{ #category : 'conditions' }
CSLDisambiguator >> conditionCountOf: anEntry [

	self outputOf: anEntry.
	^ conditionCounts at: anEntry ifAbsent: [ 0 ]
]

{ #category : 'given names' }
CSLDisambiguator >> expand: anEntry name: aName to: aLevel [

	aName ifNil: [ ^ self ].
	self change: { anEntry } by: [ :each | each name: aName putLevel: aLevel ]
]

{ #category : 'given names' }
CSLDisambiguator >> expandGivenNamesIn: someSets [
	"Answer the sets that are still ambiguous. Names that are hidden come after the ones that are shown."

	| sets |
	self isByCite ifTrue: [ ^ someSets flatCollect: [ :each | self expandGivenNamesOf: each from: 1 ] ].
	self expandNamesOfDocument.
	sets := self ambiguousSetsOf: entries.
	self addsNames ifFalse: [ ^ sets ].
	self looksAtFirstNameOnly ifTrue: [ ^ sets flatCollect: [ :each | self addNamesTo: each ] ].
	sets := sets flatCollect: [ :each | self addExpandedNamesTo: each ].
	self expandNamesOfDocument.
	^ sets
]

{ #category : 'given names' }
CSLDisambiguator >> expandGivenNamesOf: aSet from: aStart [
	"Look at one name after the other, from left to right, and show no more of it than what makes cites differ."

	aStart to: (self personsOf: aSet first) size do: [ :index |
	(self expandNameAt: index of: aSet from: 1) ifNotNil: [ :sets | ^ sets ] ].
	^ self addsNames
		  ifTrue: [ self addExpandedNamesTo: aSet ]
		  ifFalse: [ { aSet } ]
]

{ #category : 'given names' }
CSLDisambiguator >> expandNameAt: anInteger of: aSet from: aLevel [
	"Answer the sets that are still ambiguous, or nil when no form of the name makes a difference."

	| names levels |
	names := aSet collect: [ :each |
			         | persons |
			         persons := self personsOf: each.
			         persons size < anInteger ifFalse: [ (persons at: anInteger) names first ] ].
	levels := aSet with: names collect: [ :each :name | each expansion levelOf: name ].
	aLevel to: self maxLevel do: [ :level |
			aSet withIndexDo: [ :each :index | self expand: each name: (names at: index) to: (level max: (levels at: index)) ].
			(self split: aSet then: [ :each |
					 self isByCite
						 ifTrue: [ self expandGivenNamesOf: each from: anInteger ]
						 ifFalse: [ self addExpandedNamesTo: each ] ]) ifNotNil: [ :sets | ^ sets ] ].
	aSet withIndexDo: [ :each :index | self expand: each name: (names at: index) to: (levels at: index) ].
	^ nil
]

{ #category : 'given names' }
CSLDisambiguator >> expandNamesOfDocument [
	"Tell apart all persons who look the same, also in cites that differ."

	| pairs |
	pairs := entries flatCollect: [ :entry |
			         | persons |
			         persons := self personsOf: entry.
			         (self looksAtFirstNameOnly and: [ persons size > 1 ]) ifTrue: [ persons := persons first: 1 ].
			         persons collect: [ :each | entry -> each names first ] ].
	(self groupsOf: pairs by: [ :each | self textOf: each value in: each key ]) do: [ :each | self expandPairs: each from: 1 ]
]

{ #category : 'given names' }
CSLDisambiguator >> expandPairs: aCollection from: aLevel [
	"The pairs of an entry and a name look the same. A form that makes no difference is taken back."

	| groups levels |
	aLevel > self maxLevel ifTrue: [ ^ self ].
	(aCollection allSatisfy: [ :each | each value isSamePersonAs: aCollection first value ]) ifTrue: [ ^ self ].
	levels := aCollection collect: [ :each | each key expansion levelOf: each value ].
	aCollection with: levels do: [ :each :level | self expand: each key name: each value to: (level max: aLevel) ].
	groups := self groupsOf: aCollection by: [ :each | self textOf: each value in: each key ].
	groups size > 1 ifTrue: [ ^ groups do: [ :each | self expandPairs: each from: aLevel + 1 ] ].
	aCollection with: levels do: [ :each :level | self expand: each key name: each value to: level ].
	self expandPairs: aCollection from: aLevel + 1
]

{ #category : 'comparing' }
CSLDisambiguator >> groupsOf: someEntries by: aBlock [
	"Answer collections of the entries, or of other objects, with the same value. The order stays."

	| groups |
	groups := OrderedDictionary new.
	someEntries do: [ :each | (groups at: (aBlock value: each) ifAbsentPut: [ OrderedCollection new ]) add: each ].
	^ groups values
]

{ #category : 'names' }
CSLDisambiguator >> hiddenCountOf: aSet [
	"Answer how many names can still be added to the cites."

	^ aSet
		  inject: 0
		  into: [ :max :entry |
		  ((self outputOf: entry) allWithRole: #names) inject: max into: [ :most :each | most max: each hiddenCount ] ]
]

{ #category : 'testing' }
CSLDisambiguator >> isByCite [
	"Whether only names of ambiguous cites change. The other rules look at all names of the document."

	^ self rule = 'by-cite'
]

{ #category : 'comparing' }
CSLDisambiguator >> keyOf: anEntry [
	"Spaces do not tell two cites apart, as in the initials J. J. and J.J."

	^ (self outputOf: anEntry) asPlainString copyWithout: Character space
]

{ #category : 'testing' }
CSLDisambiguator >> looksAtFirstNameOnly [

	^ self rule beginsWith: 'primary-name'
]

{ #category : 'accessing' }
CSLDisambiguator >> maxLevel [

	^ (self rule endsWith: 'with-initials')
		  ifTrue: [ 1 ]
		  ifFalse: [ 2 ]
]

{ #category : 'comparing' }
CSLDisambiguator >> outputOf: anEntry [
	"Answer the cite of an entry, without the affixes of the layout. It is kept until the entry changes."

	^ outputs at: anEntry ifAbsentPut: [
			  | context output |
			  context := (CSLContext style: style locale: locale)
				             area: area;
				             entry: anEntry;
				             cite: ((CSLCite id: anEntry id) position: #subsequent);
				             yourself.
			  output := area layout contentIn: context.
			  conditionCounts at: anEntry put: context conditionCount.
			  output ifNil: [ CSLOutputGroup new children: #(  ) ] ]
]

{ #category : 'given names' }
CSLDisambiguator >> personsOf: anEntry [

	^ (self outputOf: anEntry) allWithRole: #person
]

{ #category : 'accessing' }
CSLDisambiguator >> rule [

	^ (area attributeAt: 'givenname-disambiguation-rule') ifNil: [ 'by-cite' ]
]

{ #category : 'running' }
CSLDisambiguator >> run [

	| sets |
	sets := self ambiguousSetsOf: entries.
	self addsGivenNames
		ifTrue: [ sets := self expandGivenNamesIn: sets ]
		ifFalse: [ self addsNames ifTrue: [ sets := sets flatCollect: [ :each | self addNamesTo: each ] ] ].
	(self addsGivenNames and: [ self maxLevel = 2 ]) ifTrue: [ self showFullNamesInBibliography ].
	sets := sets flatCollect: [ :each | self useConditionsFor: each ].
	(area isTrue: 'disambiguate-add-year-suffix') ifTrue: [
		sets do: [ :set | set withIndexDo: [ :each :index | each expansion yearSuffix: index ] ] ]
]

{ #category : 'initialization' }
CSLDisambiguator >> setEntries: someEntries style: aStyle locale: aLocale [

	entries := someEntries.
	style := aStyle.
	locale := aLocale.
	area := aStyle citation.
	outputs := IdentityDictionary new.
	conditionCounts := IdentityDictionary new
]

{ #category : 'given names' }
CSLDisambiguator >> showFullNamesInBibliography [
	"A cite without initials shows the whole given name at once. The entry of the bibliography may have initials, and must show the whole name too when the initials of two persons are the same. A person without a given name has nothing to show."

	| pairs initials |
	pairs := entries flatCollect: [ :entry |
			         (self personsOf: entry)
				         select: [ :each |
						         | name |
						         name := each names first.
						         (entry expansion levelOf: name) = 1 and: [
							         name given isEmptyOrNil not and: [ each asPlainString includesSubstring: name given ] ] ]
				         thenCollect: [ :each | entry -> each names first ] ].
	initials := CSLInitials new.
	(self groupsOf: pairs by: [ :each |
			 {
				 each value family.
				 (initials write: each value given) } ]) do: [ :group |
			(group allSatisfy: [ :each | each value isSamePersonAs: group first value ]) ifFalse: [
				group do: [ :each | each key expansion name: each value putLevel: 2 ] ] ]
]

{ #category : 'comparing' }
CSLDisambiguator >> split: aSet then: aBlock [
	"When the cites of the set are no longer all the same, answer the sets that are still ambiguous after the block has worked on each. Otherwise answer nil."

	| groups |
	groups := self groupsOf: aSet by: [ :each | self keyOf: each ].
	groups size = 1 ifTrue: [ ^ nil ].
	^ groups flatCollect: [ :each |
			  each size = 1
				  ifTrue: [ #(  ) ]
				  ifFalse: [ aBlock value: each ] ]
]

{ #category : 'given names' }
CSLDisambiguator >> textOf: aName in: anEntry [

	^ ((self personsOf: anEntry) detect: [ :each | each names first = aName ]) asPlainString copyWithout: Character space
]

{ #category : 'conditions' }
CSLDisambiguator >> useConditionsFor: aSet [
	"Let one condition more hold until some cites differ. A style asks some conditions only when others hold."

	| before count |
	before := aSet first expansion conditionCount.
	count := before.
	[ aSet anySatisfy: [ :each | (self conditionCountOf: each) > count ] ] whileTrue: [
			count := count + 1.
			self change: aSet by: [ :each | each conditionCount: count ].
			(self split: aSet then: [ :each | self useConditionsFor: each ]) ifNotNil: [ :sets | ^ sets ] ].
	count > before ifTrue: [ self change: aSet by: [ :each | each conditionCount: before ] ].
	^ { aSet }
]
