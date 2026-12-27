"
I am the name of a person or of an institution. A person has a family name and usually a given name, a suffix such as ""Jr."", and particles. A dropping particle disappears when only the family name is written (""Beethoven"" for Ludwig van Beethoven); a non-dropping particle stays (""de Gaulle""). An institution has only a literal name.

Particles that a source leaves inside the family or the given name are found by their small first letter.

	(CSLName family: 'van der Vlist' given: 'Eric') nonDroppingParticle. "">>> 'van der'""
	CSLName literal: 'World Health Organization'
"
Class {
	#name : 'CSLName',
	#superclass : 'Object',
	#instVars : [
		'family',
		'given',
		'suffix',
		'droppingParticle',
		'nonDroppingParticle',
		'literal',
		'commaSuffix',
		'staticOrdering'
	],
	#category : 'CSL-References',
	#package : 'CSL',
	#tag : 'References'
}

{ #category : 'instance creation' }
CSLName class >> family: aFamilyName given: aGivenName [
	"Answer the name of a person, with its particles and its suffix found in the two names."

	^ self new
		  family: aFamilyName;
		  given: aGivenName;
		  parseParts;
		  yourself
]

{ #category : 'instance creation' }
CSLName class >> fromDictionary: aDictionary [
	"Read one name of CSL-JSON. An empty part is the same as a missing one."

	| new isTrue texts |
	isTrue := [ :key | #( true 'true' 1 '1' ) includes: (aDictionary at: key ifAbsent: [ false ]) ].
	texts := self textKeys collect: [ :key |
			         | text |
			         text := aDictionary at: key ifAbsent: [ nil ].
			         text isEmptyOrNil ifFalse: [ text ] ].
	new := self new.
	new
		family: texts first;
		given: texts second;
		suffix: texts third;
		droppingParticle: texts fourth;
		nonDroppingParticle: texts fifth;
		literal: texts sixth;
		commaSuffix: (isTrue value: 'comma-suffix');
		staticOrdering: (isTrue value: 'static-ordering').
	(isTrue value: 'isInstitution') ifTrue: [ ^ self literal: new family ].
	(new isLiteral or: [ (aDictionary at: 'parse-names' ifAbsent: [ true ]) == false ]) ifFalse: [ new parseParts ].
	^ new
]

{ #category : 'instance creation' }
CSLName class >> literal: aString [

	^ self new
		  literal: aString;
		  yourself
]

{ #category : 'data' }
CSLName class >> textKeys [
	"The keys of a name in CSL-JSON whose values are texts."

	^ #( 'family' 'given' 'suffix' 'dropping-particle' 'non-dropping-particle' 'literal' )
]

{ #category : 'comparing' }
CSLName >> = anObject [
	"An organization can be given as a literal name, or as a person with nothing but a family name."

	^ self species = anObject species and: [ self parts = anObject parts ]
]

{ #category : 'accessing' }
CSLName >> commaSuffix: aBoolean [

	commaSuffix := aBoolean
]

{ #category : 'comparing' }
CSLName >> comparisonText [

	^ (' ' join: self parts) reject: [ :each | each = $. or: [ each = Character space ] ]
]

{ #category : 'parsing' }
CSLName >> dropLast: anInteger of: words [

	anInteger = 0 ifTrue: [ ^ self ].
	droppingParticle := ' ' join: (words last: anInteger).
	given := ' ' join: (words allButLast: anInteger)
]

{ #category : 'accessing' }
CSLName >> droppingParticle [

	^ droppingParticle
]

{ #category : 'accessing' }
CSLName >> droppingParticle: aString [

	droppingParticle := aString
]

{ #category : 'accessing' }
CSLName >> family [

	^ family
]

{ #category : 'accessing' }
CSLName >> family: aString [

	family := aString
]

{ #category : 'accessing' }
CSLName >> given [

	^ given
]

{ #category : 'accessing' }
CSLName >> given: aString [

	given := aString
]

{ #category : 'testing' }
CSLName >> hasCommaSuffix [
	"Whether a comma stands before the suffix also when the given name comes first, as in 'John Doe, Jr.'."

	^ commaSuffix
]

{ #category : 'testing' }
CSLName >> hasStaticOrdering [
	"Whether the family name always comes first, as in Chinese or Hungarian names."

	^ staticOrdering or: [ self isLatinLike not ]
]

{ #category : 'comparing' }
CSLName >> hash [

	^ self parts hash
]

{ #category : 'initialization' }
CSLName >> initialize [

	super initialize.
	commaSuffix := false.
	staticOrdering := false
]

{ #category : 'testing' }
CSLName >> isEmpty [

	^ {
		  family.
		  given.
		  literal.
		  nonDroppingParticle.
		  droppingParticle } allSatisfy: #isEmptyOrNil
]

{ #category : 'private' }
CSLName >> isIdeographic: aString [

	^ aString isNotNil and: [
			  aString anySatisfy: [ :each |
					  | code |
					  code := each codePoint.
					  (code between: 16r2E80 and: 16r9FFF) or: [ (code between: 16rAC00 and: 16rD7AF) or: [ code between: 16rF900 and: 16rFAFF ] ] ] ]
]

{ #category : 'testing' }
CSLName >> isLatinLike [
	"Whether the name is written with letters that take a space between the names. Names in Chinese, Japanese or Korean characters do not."

	^ (self isIdeographic: family) not and: [ (self isIdeographic: given) not ]
]

{ #category : 'testing' }
CSLName >> isLiteral [

	^ literal isNotNil
]

{ #category : 'parsing' }
CSLName >> isParticle: aString [
	"A word with a small first letter, which may follow an apostrophe."

	| letter |
	letter := aString detect: [ :each | each isLetter ] ifNone: [ ^ false ].
	^ letter isLowercase and: [ (aString indexOf: letter) <= 2 ]
]

{ #category : 'comparing' }
CSLName >> isSamePersonAs: aName [
	"Whether the names are equal when spaces and full stops do not count, as in J. J. Doe and JJ Doe."

	^ self = aName or: [ self comparisonText = aName comparisonText ]
]

{ #category : 'accessing' }
CSLName >> literal [

	^ literal
]

{ #category : 'accessing' }
CSLName >> literal: aString [

	literal := aString
]

{ #category : 'accessing' }
CSLName >> nonDroppingParticle [

	^ nonDroppingParticle
]

{ #category : 'accessing' }
CSLName >> nonDroppingParticle: aString [

	nonDroppingParticle := aString
]

{ #category : 'parsing' }
CSLName >> parseFamily [
	"The small words at the start of a family name are a particle that is not dropped. A family name in double quotes is kept as it is."

	| size |
	family isEmptyOrNil ifTrue: [ ^ self ].
	(family size > 2 and: [ family first = $" and: [ family last = $" ] ]) ifTrue: [
		^ family := family copyFrom: 2 to: family size - 1 ].
	nonDroppingParticle isEmptyOrNil ifFalse: [ ^ self ].
	size := self particleSizeIn: family.
	(size = 0 or: [ size >= family size ]) ifTrue: [ ^ self ].
	nonDroppingParticle := (family copyFrom: 1 to: size) trimRight.
	family := family copyFrom: size + 1 to: family size
]

{ #category : 'parsing' }
CSLName >> parseGiven [
	"The small words at the end of a given name are a particle that is dropped. A word with a full stop is an initial."

	| words count |
	given isEmptyOrNil ifTrue: [ ^ self ].
	droppingParticle isEmptyOrNil ifFalse: [ ^ self ].
	words := given substrings: ' '.
	count := 0.
	words reverseDo: [ :each |
			(count < (words size - 1) and: [ (self isParticle: each) and: [ (each includes: $.) not ] ]) ifFalse: [
				^ self dropLast: count of: words ].
			count := count + 1 ].
	self dropLast: count of: words
]

{ #category : 'parsing' }
CSLName >> parseParts [
	"Take the particles and the suffix out of the family and the given name."

	self parseSuffix.
	self parseFamily.
	self parseGiven
]

{ #category : 'parsing' }
CSLName >> parseSuffix [
	"A given name such as 'John, III' holds a suffix. With an exclamation mark, as in 'John,! Jr.', the comma is always written."

	| comma rest |
	(given isEmptyOrNil or: [ suffix isEmptyOrNil not ]) ifTrue: [ ^ self ].
	comma := given indexOf: $,.
	comma = 0 ifTrue: [ ^ self ].
	rest := given copyFrom: comma + 1 to: given size.
	(rest beginsWith: '!') ifTrue: [
			commaSuffix := true.
			rest := rest allButFirst ].
	suffix := rest trimBoth.
	given := (given copyFrom: 1 to: comma - 1) trimBoth
]

{ #category : 'parsing' }
CSLName >> particleSizeIn: aString [
	"Answer how many characters at the start of the family name belong to particles."

	| size next end mark |
	size := 0.
	[
		next := size + 1.
		end := aString indexOf: $  startingAt: next ifAbsent: [ aString size + 1 ].
		next <= aString size and: [ self isParticle: (aString copyFrom: next to: end - 1) ] ] whileTrue: [
			end > aString size ifTrue: [
					mark := (next + 1 to: aString size - 1)
						        detect: [ :each | ('''-' includes: (aString at: each)) or: [ (aString at: each) codePoint = 16r2019 ] ]
						        ifNone: [ ^ size ].
					^ (aString at: mark + 1) isUppercase
						  ifTrue: [ mark ]
						  ifFalse: [ size ] ].
			size := end ].
	^ size
]

{ #category : 'accessing' }
CSLName >> parts [
	"Answer the text of each part, which is empty when the part is missing."

	^ {
		  (literal ifNil: [ family ]).
		  given.
		  suffix.
		  droppingParticle.
		  nonDroppingParticle } collect: [ :each | each ifNil: [ '' ] ]
]

{ #category : 'printing' }
CSLName >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	({
		 given.
		 droppingParticle.
		 nonDroppingParticle.
		 family.
		 suffix.
		 literal } reject: #isEmptyOrNil) do: [ :each | aStream nextPutAll: each ] separatedBy: [ aStream space ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
CSLName >> staticOrdering: aBoolean [

	staticOrdering := aBoolean
]

{ #category : 'accessing' }
CSLName >> suffix [

	^ suffix
]

{ #category : 'accessing' }
CSLName >> suffix: aString [

	suffix := aString
]
