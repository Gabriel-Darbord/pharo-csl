"
I turn the text of a BibTeX field into the text of a CSL reference: accents become letters, commands for italic, bold and raised text become the tags of CSL-JSON, and braces go away. In a title, braces protect the letters inside from a change of case; I keep this when I am asked.

	CSLLaTeXReader read: '\emph{Caf\''e} 1--2'. "">>> '<i>Café</i> 1–2'""
	CSLLaTeXReader readTitle: 'The {IBM} story'. "">>> 'The <span class=""""nocase"""">IBM</span> story'""

I know the commands that are usual in bibliographies. Of any other command I leave out the name and keep the text.
"
Class {
	#name : 'CSLLaTeXReader',
	#superclass : 'Object',
	#instVars : [
		'source',
		'output',
		'isMath',
		'keepsCase'
	],
	#classInstVars : [
		'accents',
		'symbols'
	],
	#category : 'CSL-Citezen',
	#package : 'CSL-Citezen'
}

{ #category : 'data' }
CSLLaTeXReader class >> accentTable [

	^ #( #( '''' 16r301 'AEIOUYaeiouyCcLlNnRrSsZz' #( 16rC1 16rC9 16rCD 16rD3 16rDA 16rDD 16rE1 16rE9 16rED 16rF3 16rFA 16rFD 16r106
	           16r107 16r139 16r13A 16r143 16r144 16r154 16r155 16r15A 16r15B 16r179 16r17A ) )
	     #( '`' 16r300 'AEIOUaeiou' #( 16rC0 16rC8 16rCC 16rD2 16rD9 16rE0 16rE8 16rEC 16rF2 16rF9 ) )
	     #( '^' 16r302 'AEIOUaeiouCcGgHhJjSsWwYy' #( 16rC2 16rCA 16rCE 16rD4 16rDB 16rE2 16rEA 16rEE 16rF4 16rFB 16r108 16r109 16r11C
	           16r11D 16r124 16r125 16r134 16r135 16r15C 16r15D 16r174 16r175 16r176 16r177 ) )
	     #( '"' 16r308 'AEIOUaeiouyY' #( 16rC4 16rCB 16rCF 16rD6 16rDC 16rE4 16rEB 16rEF 16rF6 16rFC 16rFF 16r178 ) )
	     #( '~' 16r303 'ANOanoIiUu' #( 16rC3 16rD1 16rD5 16rE3 16rF1 16rF5 16r128 16r129 16r168 16r169 ) )
	     #( 'r' 16r30A 'AaUu' #( 16rC5 16rE5 16r16E 16r16F ) ) #( '=' 16r304 'AaEeIiOoUu' #( 16r100 16r101 16r112 16r113 16r12A
	           16r12B 16r14C 16r14D 16r16A 16r16B ) )
	     #( '.' 16r307 'CcEeGgIZz' #( 16r10A 16r10B 16r116 16r117 16r120 16r121 16r130 16r17B 16r17C ) )
	     #( 'u' 16r306 'AaEeGgIiOoUu' #( 16r102 16r103 16r114 16r115 16r11E 16r11F 16r12C 16r12D 16r14E 16r14F 16r16C 16r16D ) )
	     #( 'v' 16r30C 'CcDdEeGgNnRrSsTtZz' #( 16r10C 16r10D 16r10E 16r10F 16r11A 16r11B 16r1E6 16r1E7 16r147 16r148 16r158 16r159
	           16r160 16r161 16r164 16r165 16r17D 16r17E ) )
	     #( 'H' 16r30B 'OoUu' #( 16r150 16r151 16r170 16r171 ) ) #( 'c' 16r327 'CcGgKkLlNnRrSsTt' #( 16rC7 16rE7 16r122 16r123 16r136
	           16r137 16r13B 16r13C 16r145 16r146 16r156 16r157 16r15E 16r15F 16r162 16r163 ) )
	     #( 'k' 16r328 'AaEeIiUu' #( 16r104 16r105 16r118 16r119 16r12E 16r12F 16r172 16r173 ) )
	     #( 'd' 16r323 'AaEeHhIiOoUu' #( 16r1EA0 16r1EA1 16r1EB8 16r1EB9 16r1E24 16r1E25 16r1ECA 16r1ECB 16r1ECC 16r1ECD 16r1EE4
	           16r1EE5 ) )
	     #( 'b' 16r331 '' #(  ) ) )
]

{ #category : 'data' }
CSLLaTeXReader class >> accents [
	"The commands for accents. Each one has the code of the accent as a character of its own, and the letters that Unicode has with this accent, with their codes."

	^ accents ifNil: [
			  accents := Dictionary new.
			  self accentTable do: [ :each |
					  | letters |
					  letters := Dictionary new.
					  each third with: each fourth do: [ :letter :code | letters at: letter put: (Character value: code) asString ].
					  accents at: each first put: (Character value: each second) asString -> letters ].
			  accents ]
]

{ #category : 'data' }
CSLLaTeXReader class >> greekLetters [
	"In the order of Unicode."

	^ #( 'alpha' 'beta' 'gamma' 'delta' 'epsilon' 'zeta' 'eta' 'theta' 'iota' 'kappa' 'lambda' 'mu' 'nu' 'xi' 'omicron' 'pi' 'rho'
	     'varsigma' 'sigma' 'tau' 'upsilon' 'phi' 'chi' 'psi' 'omega' )
]

{ #category : 'reading' }
CSLLaTeXReader class >> read: aString [

	^ self new read: aString
]

{ #category : 'reading' }
CSLLaTeXReader class >> readTitle: aString [
	"Braces protect the case of what they hold."

	^ self new
		  keepsCase: true;
		  read: aString
]

{ #category : 'class initialization' }
CSLLaTeXReader class >> reset [

	accents := symbols := nil
]

{ #category : 'data' }
CSLLaTeXReader class >> styles [
	"The commands that change the look of a text, with the tags of CSL-JSON."

	| small |
	small := #( '<span style="font-variant:small-caps;">' '</span>' ).
	^ {
		  ('emph' -> #( '<i>' '</i>' )).
		  ('textit' -> #( '<i>' '</i>' )).
		  ('em' -> #( '<i>' '</i>' )).
		  ('it' -> #( '<i>' '</i>' )).
		  ('textbf' -> #( '<b>' '</b>' )).
		  ('bf' -> #( '<b>' '</b>' )).
		  ('textsc' -> small).
		  ('sc' -> small).
		  ('textsuperscript' -> #( '<sup>' '</sup>' )).
		  ('textsubscript' -> #( '<sub>' '</sub>' )) } asDictionary
]

{ #category : 'data' }
CSLLaTeXReader class >> symbolTable [
	"The commands that stand for one character, with its code."

	^ #( 'ss' 16rDF 'ae' 16rE6 'AE' 16rC6 'oe' 16r153 'OE' 16r152 'o' 16rF8 'O' 16rD8 'aa' 16rE5 'AA' 16rC5 'l' 16r142 'L' 16r141
	     'i' 105 'j' 106 'dh' 16rF0 'DH' 16rD0 'th' 16rFE 'TH' 16rDE 'dj' 16r111 'DJ' 16r110 'ldots' 16r2026 'dots' 16r2026 'textendash'
	     16r2013 'textemdash' 16r2014 'textquoteleft' 16r2018 'textquoteright' 16r2019 'textquotedblleft' 16r201C 'textquotedblright'
	     16r201D 'textregistered' 16rAE 'texttrademark' 16r2122 'copyright' 16rA9 'S' 16rA7 'P' 16rB6 'pounds' 16rA3 'texteuro'
	     16r20AC 'textbackslash' 92 'textasciitilde' 126 'textasciicircum' 94 'times' 16rD7 'pm' 16rB1 'to' 16r2192 'rightarrow'
	     16r2192 'infty' 16r221E 'leq' 16r2264 'le' 16r2264 'geq' 16r2265 'ge' 16r2265 'cdot' 16rB7 'approx' 16r2248 'sim' 16r223C )
]

{ #category : 'data' }
CSLLaTeXReader class >> symbols [

	^ symbols ifNil: [
			  symbols := Dictionary new.
			  self symbolTable pairsDo: [ :command :code | symbols at: command put: (Character value: code) asString ].
			  self greekLetters doWithIndex: [ :command :index |
					  symbols at: command put: (Character value: 16r3B0 + index) asString.
					  symbols at: command capitalized put: (Character value: 16r390 + index) asString ].
			  symbols
				  at: 'TeX' put: 'TeX';
				  at: 'LaTeX' put: 'LaTeX';
				  yourself ]
]

{ #category : 'private' }
CSLLaTeXReader >> commandName [
	"A name is made of letters, or is one other character."

	source atEnd ifTrue: [ ^ '' ].
	source peek isLetter ifFalse: [ ^ source next asString ].
	^ String streamContents: [ :stream |
		  [ source atEnd not and: [ source peek isLetter ] ] whileTrue: [ stream nextPut: source next ] ]
]

{ #category : 'initialization' }
CSLLaTeXReader >> initialize [

	super initialize.
	isMath := false.
	keepsCase := false
]

{ #category : 'accessing' }
CSLLaTeXReader >> isMath: aBoolean [

	isMath := aBoolean
]

{ #category : 'accessing' }
CSLLaTeXReader >> keepsCase: aBoolean [

	keepsCase := aBoolean
]

{ #category : 'private' }
CSLLaTeXReader >> nextArgument [
	"Answer the source of what the next command works on: a group, a command or one character."

	source skipSeparators.
	source atEnd ifTrue: [ ^ '' ].
	(source peekFor: ${) ifTrue: [ ^ self restOfGroup ].
	^ (source peekFor: $\)
		  ifTrue: [ '\' , self commandName ]
		  ifFalse: [ source next asString ]
]

{ #category : 'reading' }
CSLLaTeXReader >> read: aString [

	source := aString readStream.
	^ String streamContents: [ :stream |
			  output := stream.
			  [ source atEnd ] whileFalse: [ self readNext ] ]
]

{ #category : 'private' }
CSLLaTeXReader >> readCommand [

	| name |
	name := self commandName.
	self class accents at: name ifPresent: [ :accent | ^ self writeAccent: accent ].
	self class styles at: name ifPresent: [ :tags | ^ self readStyle: name between: tags ].
	self class symbols at: name ifPresent: [ :text |
			source skipSeparators.
			^ output nextPutAll: text ].
	(name isEmpty or: [ name first isLetter or: [ '-/' includes: name first ] ]) ifTrue: [ ^ self ].
	output nextPutAll: (('\,;: ' includesSubstring: name)
			 ifTrue: [ ' ' ]
			 ifFalse: [ name ])
]

{ #category : 'private' }
CSLLaTeXReader >> readDashes [

	| count |
	count := 1.
	[ count < 3 and: [ source peekFor: $- ] ] whileTrue: [ count := count + 1 ].
	output nextPut: ({
			 $-.
			 CSLCharacters enDash.
			 (Character value: 16r2014) } at: count)
]

{ #category : 'private' }
CSLLaTeXReader >> readGroup [
	"A group that starts with a command only holds the command together, as in {\'e}."

	| content |
	content := self restOfGroup.
	(keepsCase and: [ (content beginsWith: '\') not ])
		ifTrue: [ self write: content between: #( '<span class="nocase">' '</span>' ) ]
		ifFalse: [ output nextPutAll: (self readInner: content) ]
]

{ #category : 'private' }
CSLLaTeXReader >> readInner: aString [

	^ self class new
		  isMath: isMath;
		  read: aString
]

{ #category : 'private' }
CSLLaTeXReader >> readNext [

	| character |
	character := source next.
	character = $\ ifTrue: [ ^ self readCommand ].
	character = ${ ifTrue: [ ^ self readGroup ].
	character = $} ifTrue: [ ^ self ].
	character = $$ ifTrue: [ ^ isMath := isMath not ].
	character = $~ ifTrue: [ ^ output nextPut: CSLCharacters noBreakSpace ].
	character = $- ifTrue: [ ^ self readDashes ].
	character isSeparator ifTrue: [
			source skipSeparators.
			^ output space ].
	(isMath and: [ '^_' includes: character ]) ifTrue: [
			^ self write: self nextArgument between: (character = $^
					   ifTrue: [ #( '<sup>' '</sup>' ) ]
					   ifFalse: [ #( '<sub>' '</sub>' ) ]) ].
	('`''' includes: character) ifTrue: [ ^ self readQuote: character ].
	output nextPut: character
]

{ #category : 'private' }
CSLLaTeXReader >> readQuote: aCharacter [
	"Two marks are a double quotation mark. One mark alone can be an apostrophe."

	| isDouble |
	isDouble := source peekFor: aCharacter.
	output nextPut: (aCharacter = $`
			 ifTrue: [
					 Character value: (isDouble
							  ifTrue: [ 16r201C ]
							  ifFalse: [ 16r2018 ]) ]
			 ifFalse: [
					 isDouble
						 ifTrue: [ Character value: 16r201D ]
						 ifFalse: [ $' ] ])
]

{ #category : 'private' }
CSLLaTeXReader >> readStyle: aName between: tags [
	"A name of two letters holds up to the end of the group, as in {\em text}."

	aName size = 2 ifFalse: [ ^ self write: self nextArgument between: tags ].
	source skipSeparators.
	self write: source upToEnd between: tags
]

{ #category : 'private' }
CSLLaTeXReader >> restOfGroup [
	"The opening brace is read. Answer the text up to the brace that closes it."

	| depth |
	depth := 1.
	^ String streamContents: [ :stream |
			  [ source atEnd or: [ depth = 0 ] ] whileFalse: [
					  | character |
					  character := source next.
					  character = ${ ifTrue: [ depth := depth + 1 ].
					  character = $} ifTrue: [ depth := depth - 1 ].
					  depth > 0 ifTrue: [ stream nextPut: character ].
					  (character = $\ and: [ source atEnd not ]) ifTrue: [ stream nextPut: source next ] ] ]
]

{ #category : 'private' }
CSLLaTeXReader >> write: aSource between: tags [

	output
		nextPutAll: tags first;
		nextPutAll: (self readInner: aSource);
		nextPutAll: tags second
]

{ #category : 'private' }
CSLLaTeXReader >> writeAccent: anAssociation [
	"The key is the accent alone, the value has the letters with this accent."

	| text |
	text := self readInner: self nextArgument.
	text ifEmpty: [ ^ self ].
	output
		nextPutAll: (anAssociation value at: text first ifAbsent: [ text first asString , anAssociation key ]);
		nextPutAll: text allButFirst
]
