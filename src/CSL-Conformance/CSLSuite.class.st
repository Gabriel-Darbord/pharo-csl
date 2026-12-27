"
I run the official test suite of CSL from a directory with its files. The suite is not a part of this package. It is the work of the CSL project, at https://github.com/citation-style-language/test-suite.
Some tests expect a text that I do not write. My class side lists them: #exclusions need something outside CSL 1.0.2, and #failures have a cause each.
	(CSLData in: 'csl-data' asFileReference) suite failures
"
Class {
	#name : 'CSLSuite',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'library'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLSuite class >> commit [
	"The commit of https://github.com/citation-style-language/test-suite that the lists here are made for."

	^ '6eefc5b07c6969ab8999e48542acbcc131cba864'
]

{ #category : 'instance creation' }
CSLSuite class >> directory: aFileReference library: aLibrary [

	^ self new
		  setDirectory: aFileReference library: aLibrary;
		  yourself
]

{ #category : 'known differences' }
CSLSuite class >> exclusions [
	"The tests that need something outside CSL 1.0.2, with the reason."

	^ {
		  ('date_DateNoDateNoTest'
		   -> 'expects an error message of citeproc-js, "[CSL STYLE ERROR: reference with no printed form.]", in the text').
		  ('sort_OmittedBibRefMixedNumericStyle' -> 'expects the same error message of citeproc-js').
		  ('punctuation_FrenchOrthography'
		   -> 'expects narrow spaces in the place of the normal ones inside a title, which the specification does not ask for') }
		  asDictionary
]

{ #category : 'known differences' }
CSLSuite class >> failures [
	"The tests whose expected text I do not write, with the cause. The names in brackets are sections of the specification."

	| delimiter marks edges |
	delimiter := 'the test wants the delimiter of the layout between the cites of a group; the specification says that cite-group-delimiter "defaults to ", "" [Cite Grouping]'.
	marks := 'the texts are the same; the test also marks a citation as changed whose text did not change'.
	edges := 'only spaces differ: the test wants a space at the edge of a block outside of its <div>'.
	^ {
		  ('collapse_YearSuffixCollapseNoYearSuffixDelimiter' -> delimiter).
		  ('collapse_YearSuffixImplicitCollapseNoYearSuffixDelimiter' -> delimiter).
		  ('date_YearSuffixDelimiter' -> delimiter).
		  ('disambiguate_YearCollapseWithInstitution' -> delimiter).
		  ('disambiguate_YearSuffixWithEtAlSubsequent' -> delimiter).
		  ('bugreports_OldMhraDisambiguationFailure' -> marks).
		  ('disambiguate_DisambiguationHang' -> marks).
		  ('integration_FirstReferenceNoteNumberPositionChange' -> marks).
		  ('sort_RangeUnaffected' -> marks).
		  ('bugreports_NoCaseEscape' -> edges).
		  ('variables_ContainerTitleShort' -> edges).
		  ('variables_ContainerTitleShort2' -> edges).
		  ('bugreports_EnvAndUrb'
		   -> 'the test wants the same text for two references; they differ only when both "disambiguate" conditions hold [Choose]').
		  ('bugreports_UndefinedNotString'
		   ->
		   'title case of FOO BAR: "For uppercase strings, the first character of each word remains capitalized. All other letters are lowercased" [Title Case Conversion]').
		  ('textcase_CapitalsUntouched' -> 'title case of OC 1, with the same sentence of the specification [Title Case Conversion]').
		  ('textcase_SentenceCapitalization'
		   -> '"For lower or mixed case strings [...] the case of all other words stays the same" [Sentence Case Conversion]').
		  ('textcase_SkipNameParticlesInTitleCase'
		   -> 'the test keeps "about" small, which is not in the list of stop words of the CSL schema [Title Case Conversion]').
		  ('collapse_ChicagoAfterCollapse'
		   ->
		   'the test wants after-collapse-delimiter between two cites of which none is collapsed; it stands "after a collapsed cite group" [Cite Collapsing]').
		  ('name_CiteGroupDelimiterWithYearSuffixCollapse2'
		   ->
		   'the test keeps cites of one author apart when another author stands between them; cites "with identical rendered names are grouped together" [Cite Grouping]').
		  ('date_YearSuffixImplicitWithNoDate'
		   -> 'the cites already differ in the date of access, so no letter is needed [Disambiguation]').
		  ('date_YearSuffixWithNoDate' -> 'the cites already differ in the date of access, so no letter is needed [Disambiguation]').
		  ('fullstyles_ChicagoAuthorDateSimple'
		   ->
		   'the test replaces the names of 12 authors by dashes after an entry with 11 of them; "all names of the name variable" must match [Reference Grouping]').
		  ('number_OrdinalSpacing' -> 'the number is "7, p. 3-8", which is not numeric, so it is written as it is [Number]').
		  ('position_IbidWithMultipleSoloCitesInBackref'
		   ->
		   'the test wants no "ibid" after a note with one cite when the note before it has two; "the previous citation consists of a single cite" [Choose]').
		  ('sort_LeadingApostropheOnNameParticle'
		   ->
		   'the test sorts d''Wander before de'' Frinkle; the specification does not say how an apostrophe sorts, and here it does not count').
		  ('substitute_SubstituteOnlyOnceTermEmpty'
		   ->
		   'the test wants an empty term to end the substitution; the first element that "returns a non-empty result" does [Substitute]') }
		  asDictionary
]

{ #category : 'accessing' }
CSLSuite >> cases [

	^ ((directory filesMatching: '*.txt') sort: [ :a :b | a basename < b basename ]) collect: [ :each | CSLSuiteCase fromFile: each ]
]

{ #category : 'running' }
CSLSuite >> failures [
	"Answer associations of a case and the text that it became, for each case with another text than the expected one."

	^ self cases collect: [ :each | each -> (self resultOf: each) ] thenReject: [ :each | each value = each key expected ]
]

{ #category : 'running' }
CSLSuite >> resultOf: aCase [
	"An error is a result too, so that one case does not stop the others."

	^ [
		  [ aCase resultWith: library ]
			  on: Error
			  do: [ :error |
				  String streamContents: [ :stream | stream << 'Error: ' << error description << ' in ' << error signalerContext printString ] ] ]
		  valueWithin: 30 seconds
		  onTimeout: [ 'Error: no result after 30 seconds' ]
]

{ #category : 'initialization' }
CSLSuite >> setDirectory: aFileReference library: aLibrary [

	directory := aFileReference.
	library := aLibrary
]
