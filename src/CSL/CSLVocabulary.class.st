"
I hold the words that CSL 1.0.2 defines: the variables of a reference with their kind, and the types of references. The readers of references and of styles ask me whether a word is known. My lists come from the schema of CSL.

	CSLVocabulary kindOfVariable: 'issued'. "">>> #date""
	CSLVocabulary types includes: 'article-journal'. "">>> true""
"
Class {
	#name : 'CSLVocabulary',
	#superclass : 'Object',
	#classInstVars : [
		'kinds'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'vocabulary' }
CSLVocabulary class >> dateVariables [

	^ #( 'accessed' 'available-date' 'event-date' 'issued' 'original-date' 'submitted' )
]

{ #category : 'vocabulary' }
CSLVocabulary class >> kindOfVariable: aString [
	"Answer #date, #names, #number, #title or #string, or nil when CSL does not define the variable."

	^ self kinds at: aString ifAbsent: [ nil ]
]

{ #category : 'vocabulary' }
CSLVocabulary class >> kinds [

	^ kinds ifNil: [
			  kinds := Dictionary new.
			  self dateVariables do: [ :each | kinds at: each put: #date ].
			  self nameVariables do: [ :each | kinds at: each put: #names ].
			  self numberVariables do: [ :each | kinds at: each put: #number ].
			  self titleVariables do: [ :each | kinds at: each put: #title ].
			  self stringVariables do: [ :each | kinds at: each put: #string ].
			  kinds ]
]

{ #category : 'vocabulary' }
CSLVocabulary class >> locators [

	^ #( 'act' 'appendix' 'article-locator' 'book' 'canon' 'chapter' 'column' 'elocation' 'equation' 'figure' 'folio' 'issue' 'line'
	     'note' 'opus' 'page' 'paragraph' 'part' 'rule' 'scene' 'section' 'sub-verbo' 'supplement' 'table' 'timestamp' 'title-locator'
	     'verse' 'version' 'volume' )
]

{ #category : 'vocabulary' }
CSLVocabulary class >> nameVariables [

	^ #( 'author' 'chair' 'collection-editor' 'compiler' 'composer' 'container-author' 'contributor' 'curator' 'director' 'editor'
	     'editor-translator' 'editorial-director' 'executive-producer' 'guest' 'host' 'illustrator' 'interviewer' 'narrator'
	     'organizer' 'original-author' 'performer' 'producer' 'recipient' 'reviewed-author' 'script-writer' 'series-creator'
	     'translator' )
]

{ #category : 'vocabulary' }
CSLVocabulary class >> numberVariables [

	^ #( 'chapter-number' 'citation-number' 'collection-number' 'edition' 'first-reference-note-number' 'issue' 'locator' 'number'
	     'number-of-pages' 'number-of-volumes' 'page' 'page-first' 'part-number' 'printing-number' 'section' 'supplement-number'
	     'version' 'volume' )
]

{ #category : 'vocabulary' }
CSLVocabulary class >> stringVariables [

	^ #( 'abstract' 'annote' 'archive' 'archive_collection' 'archive_location' 'archive-place' 'authority' 'call-number'
	     'citation-key' 'citation-label' 'dimensions' 'division' 'DOI' 'event' 'event-title' 'event-place' 'genre' 'ISBN' 'ISSN'
	     'jurisdiction' 'keyword' 'language' 'license' 'medium' 'note' 'original-publisher' 'original-publisher-place'
	     'PMCID' 'PMID' 'publisher' 'publisher-place' 'references' 'reviewed-genre' 'scale' 'source' 'status' 'URL' 'year-suffix' )
]

{ #category : 'vocabulary' }
CSLVocabulary class >> titleVariables [

	^ #( 'collection-title' 'container-title' 'original-title' 'part-title' 'reviewed-title' 'title' 'volume-title' 'title-short'
	     'container-title-short' )
]

{ #category : 'vocabulary' }
CSLVocabulary class >> types [

	^ #( 'article' 'article-journal' 'article-magazine' 'article-newspaper' 'bill' 'book' 'broadcast' 'chapter' 'classic' 'collection'
	     'dataset' 'document' 'entry' 'entry-dictionary' 'entry-encyclopedia' 'event' 'figure' 'graphic' 'hearing' 'interview'
	     'legal_case' 'legislation' 'manuscript' 'map' 'motion_picture' 'musical_score' 'pamphlet' 'paper-conference'
	     'patent' 'performance' 'periodical' 'personal_communication' 'post' 'post-weblog' 'regulation' 'report' 'review' 'review-book'
	     'software' 'song' 'speech' 'standard' 'thesis' 'treaty' 'webpage' )
]
