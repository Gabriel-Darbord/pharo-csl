"
I load CSL. My groups:

- Core, the default: the library.
- Citezen-Support: the library with the reader of BibTeX, which loads the parser of Citezen.
- Tests: the library with its tests.
- Citezen-Support-Tests: Citezen-Support with its tests.
- Conformance: Tests, and the checks that need the files of the CSL project: the official test suite, the comparison with citeproc-js, and all styles.
- all: everything.

	Metacello new
		baseline: 'CSL';
		repository: 'github://Gabriel-Darbord/pharo-csl:main/src';
		load
"
Class {
	#name : 'BaselineOfCSL',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfCSL',
	#package : 'BaselineOfCSL'
}

{ #category : 'baselines' }
BaselineOfCSL >> baseline: spec [

	<baseline>
	spec for: #common do: [
			spec
				baseline: 'Collation' with: [
						spec
							repository: 'github://Gabriel-Darbord/pharo-collation:453bd8abdbb3b8e6514e885ddda4758b82fe278f/src';
							loads: #( 'Languages' ) ];
				baseline: 'Citezen' with: [
					spec
						repository: 'github://Ducasse/Citezen:3f34783c947a7a802ff332d7a1a62942da14e29b/src';
						loads: #( 'Citezen-Model' 'Citezen-Parsers' ) ].
			spec
				package: 'CSL' with: [ spec requires: #( 'Collation' ) ];
				package: 'CSL-Tests' with: [ spec requires: #( 'CSL' ) ];
				package: 'CSL-Conformance' with: [ spec requires: #( 'CSL' ) ];
				package: 'CSL-Citezen' with: [ spec requires: #( 'CSL' 'Citezen' ) ];
				package: 'CSL-Citezen-Tests' with: [ spec requires: #( 'CSL-Citezen' ) ].
			spec
				group: 'Core' with: #( 'CSL' );
				group: 'Citezen-Support' with: #( 'Core' 'CSL-Citezen' );
				group: 'Tests' with: #( 'Core' 'CSL-Tests' );
				group: 'Citezen-Support-Tests' with: #( 'Citezen-Support' 'CSL-Citezen-Tests' );
				group: 'Conformance' with: #( 'Tests' 'CSL-Conformance' );
				group: 'all' with: #( 'Conformance' 'Citezen-Support-Tests' );
				group: 'default' with: #( 'Core' ) ]
]
