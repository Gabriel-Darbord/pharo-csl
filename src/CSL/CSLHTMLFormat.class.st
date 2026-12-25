"
I write the output as HTML, with the elements and the CSS classes that other CSL processors use: csl-bib-body around a bibliography, csl-entry around each reference.
"
Class {
	#name : 'CSLHTMLFormat',
	#superclass : 'CSLFormat',
	#classInstVars : [
		'superscripts'
	],
	#category : 'CSL-Formats',
	#package : 'CSL',
	#tag : 'Formats'
}

{ #category : 'class initialization' }
CSLHTMLFormat class >> reset [

	superscripts := nil
]

{ #category : 'data' }
CSLHTMLFormat class >> superscripts [
	"The raised characters of Unicode with the letters that HTML raises in their place, as pairs of codes. Many fonts do not have these characters."

	^ superscripts ifNil: [
			  superscripts := Dictionary new.
			  #( 16rAA 16r61 16rB2 16r32 16rB3 16r33 16rB9 16r31 16rBA 16r6F 16r2B0 16r68 16r2B1 16r266 16r2B2 16r6A 16r2B3 16r72 16r2B4 16r279 16r2B5 16r27B 16r2B6 16r281 16r2B7 16r77 16r2B8 16r79 16r2C0 16r294 16r2C1 16r295 16r2E0 16r263 16r2E1 16r6C 16r2E2 16r73 16r2E3 16r78 16r2E4 16r295 16r6E5 16r648 16r6E6 16r64A 16r1D2C 16r41 16r1D2D 16rC6 16r1D2E 16r42 16r1D30 16r44 16r1D31 16r45 16r1D32 16r18E 16r1D33 16r47 16r1D34 16r48 16r1D35 16r49 16r1D36 16r4A 16r1D37 16r4B 16r1D38 16r4C 16r1D39 16r4D 16r1D3A 16r4E 16r1D3C 16r4F 16r1D3D 16r222 16r1D3E 16r50 16r1D3F 16r52 16r1D40 16r54 16r1D41 16r55 16r1D42 16r57 16r1D43 16r61 16r1D44 16r250 16r1D45 16r251 16r1D46 16r1D02 16r1D47 16r62 16r1D48 16r64 16r1D49 16r65 16r1D4A 16r259 16r1D4B 16r25B 16r1D4C 16r25C 16r1D4D 16r67 16r1D4F 16r6B 16r1D50 16r6D 16r1D51 16r14B 16r1D52 16r6F 16r1D53 16r254 16r1D54 16r1D16 16r1D55 16r1D17 16r1D56 16r70 16r1D57 16r74 16r1D58 16r75 16r1D59 16r1D1D 16r1D5A 16r26F 16r1D5B 16r76 16r1D5C 16r1D25 16r1D5D 16r3B2 16r1D5E 16r3B3 16r1D5F 16r3B4 16r1D60 16r3C6 16r1D61 16r3C7 16r1D9C 16r63 16r1DA0 16r66 16r1DBB 16r7A 16r2070 16r30 16r2071 16r69 16r2074 16r34 16r2075 16r35 16r2076 16r36 16r2077 16r37 16r2078 16r38 16r2079 16r39 16r207A 16r2B 16r207B 16r2212 16r207C 16r3D 16r207D 16r28 16r207E 16r29 16r207F 16r6E 16r3192 16r4E00 16r3193 16r4E8C 16r3194 16r4E09 16r3195 16r56DB 16r3196 16r4E0A 16r3197 16r4E2D 16r3198 16r4E0B 16r3199 16r7532 16r319A 16r4E59 16r319B 16r4E19 16r319C 16r4E01 16r319D 16r5929 16r319E 16r5730 16r319F 16r4EBA ) pairsDo: [ :code :base |
				  superscripts at: (Character value: code) put: (Character value: base) asString ].
			  superscripts
				  at: (Character value: 16r2120) put: 'SM';
				  at: (Character value: 16r2122) put: 'TM';
				  yourself ]
]

{ #category : 'decorations' }
CSLHTMLFormat >> baseline: aString [

	^ '<span class="baseline">{1}</span>' format: { aString }
]

{ #category : 'blocks' }
CSLHTMLFormat >> bibliography: aCollection layout: aLayout [

	^ String streamContents: [ :stream |
			  stream
				  nextPutAll: '<div class="csl-bib-body">';
				  lf.
			  aCollection do: [ :each |
					  stream
						  nextPutAll: each;
						  lf ].
			  stream nextPutAll: '</div>' ]
]

{ #category : 'blocks' }
CSLHTMLFormat >> block: aString display: aKind [
	"The spaces and lines between the blocks are the ones of other processors."

	| start end |
	start := aKind = 'block'
		         ifTrue: [ String with: Character lf with: Character lf ]
		         ifFalse: [ String lf ].
	start := start , '    '.
	end := String lf.
	aKind = 'left-margin' ifTrue: [ end := '' ].
	(#( 'right-inline' 'indent' ) includes: aKind) ifTrue: [
			start := ''.
			end := end , '  ' ].
	^ '{1}<div class="csl-{2}">{3}</div>{4}' format: {
			  start.
			  aKind.
			  aString.
			  end }
]

{ #category : 'decorations' }
CSLHTMLFormat >> bold: aString [

	^ self element: 'b' around: aString
]

{ #category : 'private' }
CSLHTMLFormat >> element: aName around: aString [

	^ '<{1}>{2}</{1}>' format: {
			  aName.
			  aString }
]

{ #category : 'blocks' }
CSLHTMLFormat >> entry: aString id: anId [

	^ '  <div class="csl-entry">{1}</div>' format: { aString }
]

{ #category : 'text' }
CSLHTMLFormat >> escape: aCharacter [

	aCharacter = $& ifTrue: [ ^ '&#38;' ].
	aCharacter = $< ifTrue: [ ^ '&#60;' ].
	aCharacter = $> ifTrue: [ ^ '&#62;' ].
	^ self class superscripts at: aCharacter ifPresent: [ :text | self superscript: text ] ifAbsent: [ aCharacter asString ]
]

{ #category : 'decorations' }
CSLHTMLFormat >> italic: aString [

	^ self element: 'i' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> light: aString [

	^ self style: 'font-weight:lighter;' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> link: aString to: anAddress [

	^ '<a href="{1}">{2}</a>' format: {
			  ((self text: anAddress) copyReplaceAll: '"' with: '&#34;').
			  aString }
]

{ #category : 'decorations' }
CSLHTMLFormat >> normalCaps: aString [

	^ self style: 'font-variant:normal;' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> normalWeight: aString [

	^ self style: 'font-weight:normal;' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> notUnderlined: aString [

	^ self style: 'text-decoration:none;' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> oblique: aString [

	^ self element: 'em' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> smallCaps: aString [

	^ self style: 'font-variant:small-caps;' around: aString
]

{ #category : 'private' }
CSLHTMLFormat >> style: aStyle around: aString [

	^ '<span style="{1}">{2}</span>' format: {
			  aStyle.
			  aString }
]

{ #category : 'decorations' }
CSLHTMLFormat >> subscript: aString [

	^ self element: 'sub' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> superscript: aString [

	^ self element: 'sup' around: aString
]

{ #category : 'text' }
CSLHTMLFormat >> text: aString [

	(aString noneSatisfy: [ :each |
		 (#( $& $< $> ) includes: each) or: [ each codePoint > 127 and: [ self class superscripts includesKey: each ] ] ]) ifTrue: [
		^ aString ].
	^ String streamContents: [ :stream | aString do: [ :each | stream nextPutAll: (self escape: each) ] ]
]

{ #category : 'decorations' }
CSLHTMLFormat >> underline: aString [

	^ self style: 'text-decoration:underline;' around: aString
]

{ #category : 'decorations' }
CSLHTMLFormat >> upright: aString [

	^ self style: 'font-style:normal;' around: aString
]
