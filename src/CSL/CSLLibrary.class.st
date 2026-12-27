"
I give styles and languages by their names. I look for the files in two directories, laid out like the repositories ""styles"" and ""locales"" of the CSL project.

	library := CSLLibrary styles: '/data/styles' asFileReference locales: '/data/locales' asFileReference.
	library styleNamed: 'apa'.
	library localeFor: 'fr-FR'.

CSLLibrary default downloads each file that is missing, once, at a commit that is fixed here. The styles and locales are the work of the CSL project (https://citationstyles.org) and have the licence CC BY-SA 3.0. They are not a part of this package.
"
Class {
	#name : 'CSLLibrary',
	#superclass : 'Object',
	#instVars : [
		'styles',
		'locales',
		'isOnline',
		'loadedLocales',
		'dialects'
	],
	#classInstVars : [
		'default'
	],
	#category : 'CSL-Styles',
	#package : 'CSL',
	#tag : 'Styles'
}

{ #category : 'instance creation' }
CSLLibrary class >> default [

	^ default ifNil: [ default := self downloadingInto: FileLocator localDirectory asFileReference / 'csl' ]
]

{ #category : 'instance creation' }
CSLLibrary class >> default: aLibrary [

	default := aLibrary
]

{ #category : 'instance creation' }
CSLLibrary class >> downloadingInto: aDirectory [
	"Answer a library that downloads what is missing into the directory."

	^ (self styles: aDirectory / 'styles' locales: aDirectory / 'locales')
		  isOnline: true;
		  yourself
]

{ #category : 'instance creation' }
CSLLibrary class >> localesCommit [
	"The commit of https://github.com/citation-style-language/locales that this version is tested with."

	^ '3d449eb4123edceeb380795f1e6137e6026801da'
]

{ #category : 'class initialization' }
CSLLibrary class >> reset [

	<script>
	default := nil
]

{ #category : 'instance creation' }
CSLLibrary class >> styles: aDirectory locales: anotherDirectory [
	"Answer a library that reads only what is in the two directories."

	^ self new
		  setStyles: aDirectory locales: anotherDirectory;
		  yourself
]

{ #category : 'instance creation' }
CSLLibrary class >> stylesCommit [
	"The commit of https://github.com/citation-style-language/styles that this version is tested with."

	^ 'e49c8ee83e9a3ca08936010dcba24f6dc3987c20'
]

{ #category : 'private' }
CSLLibrary >> dialects [
	"Answer the languages that have a file."

	^ self languageIndex at: 'language-names' ifAbsent: [ Dictionary new ]
]

{ #category : 'private' }
CSLLibrary >> download: aPath to: aFile [
	"The file gets its name when it is complete, so that a broken download leaves nothing behind."

	| client text part |
	client := ZnClient new.
	text := client
		        url: 'https://raw.githubusercontent.com/citation-style-language/' , aPath;
		        get.
	client isSuccess ifFalse: [ ^ CSLError signalProblem: 'cannot download ' , client request url printString ].
	aFile parent ensureCreateDirectory.
	part := aFile withExtension: 'part'.
	part ensureDelete.
	part writeStreamDo: [ :stream | stream nextPutAll: text ].
	part renameTo: aFile basename
]

{ #category : 'initialization' }
CSLLibrary >> initialize [

	super initialize.
	isOnline := false.
	loadedLocales := Dictionary new
]

{ #category : 'accessing' }
CSLLibrary >> isOnline: aBoolean [

	isOnline := aBoolean
]

{ #category : 'private' }
CSLLibrary >> languageIndex [

	^ dialects ifNil: [ dialects := STONJSON fromString: (self textAt: 'locales.json' in: locales commit: self class localesCommit) ]
]

{ #category : 'private' }
CSLLibrary >> loadLocale: aLanguage [

	| locale names |
	names := OrderedCollection with: 'en-US'.
	{
		(self mainDialectOf: aLanguage).
		aLanguage } do: [ :each | ((self dialects includesKey: each) and: [ (names includes: each) not ]) ifTrue: [ names add: each ] ].
	locale := CSLLocale new
		          language: aLanguage;
		          yourself.
	names do: [ :each | locale merge: (self readLocale: each) ].
	^ locale
]

{ #category : 'accessing' }
CSLLibrary >> localeFor: aLanguage [
	"Answer the terms and dates of a language, such as 'fr-CA'. What its file does not define comes from the main dialect of the language, and then from American English."

	^ loadedLocales at: aLanguage ifAbsentPut: [ self loadLocale: aLanguage ]
]

{ #category : 'private' }
CSLLibrary >> mainDialectOf: aLanguage [

	^ (self languageIndex at: 'primary-dialects') at: (aLanguage copyUpTo: $-) asLowercase ifAbsent: [ nil ]
]

{ #category : 'private' }
CSLLibrary >> readLocale: aLanguage [
	"An option that a file does not name is false."

	| locale |
	locale := CSLLocaleReader read: (self
			           textAt: (String streamContents: [ :stream | stream << 'locales-' << aLanguage << '.xml' ])
			           in: locales
			           commit: self class localesCommit).
	locale definedPunctuationInQuote ifNil: [ locale punctuationInQuote: false ].
	locale definedLimitDayOrdinalsToDay1 ifNil: [ locale limitDayOrdinalsToDay1: false ].
	^ locale
]

{ #category : 'initialization' }
CSLLibrary >> setStyles: aDirectory locales: anotherDirectory [

	styles := aDirectory.
	locales := anotherDirectory
]

{ #category : 'accessing' }
CSLLibrary >> styleNamed: aName [
	"Answer the style with the name of its file, such as 'apa'. A dependent style is answered as its parent, with the language of the dependent one."

	| style parent |
	style := CSLStyle fromString: (self textOfStyle: aName).
	style isDependent ifFalse: [ ^ style ].
	parent := CSLStyle fromString: (self textOfStyle: (style parentId copyAfterLast: $/)).
	parent isDependent ifTrue: [
			CSLError signalProblem: ('The style "{1}" depends on "{2}", which must be an independent style' format: {
						 aName.
						 style parentId }) ].
	^ parent withLanguageOf: style
]

{ #category : 'private' }
CSLLibrary >> textAt: aPath in: aDirectory commit: aString [

	| file |
	file := aDirectory resolveString: aPath.
	file exists ifFalse: [
			isOnline ifFalse: [ CSLError signalProblem: 'there is no file ' , file fullName ].
			self download: (String streamContents: [ :stream | stream << aDirectory basename << '/' << aString << '/' << aPath ]) to: file ].
	^ file contents
]

{ #category : 'private' }
CSLLibrary >> textOfStyle: aName [

	| name |
	name := aName , '.csl'.
	^ [ self textAt: name in: styles commit: self class stylesCommit ]
		  on: CSLError
		  do: [ :error |
				  [ self textAt: 'dependent/' , name in: styles commit: self class stylesCommit ]
					  on: CSLError
					  do: [ CSLError signalProblem: 'there is no style named ' , aName printString ] ]
]
