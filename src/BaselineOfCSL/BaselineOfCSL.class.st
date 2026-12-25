"
I load CSL. My groups:

- Core, the default: the library.
- Tests: the library with its tests.
- Conformance: the classes that run the official test suite and write the files of the comparison with other processors.
- Citezen: the reader of BibTeX, which loads Citezen.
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
			spec baseline: 'Collation' with: [
					spec
						repository: 'github://Gabriel-Darbord/pharo-collation:453bd8abdbb3b8e6514e885ddda4758b82fe278f/src';
						loads: #( 'Languages' ) ].
			spec
				package: 'CSL' with: [ spec requires: #( 'Collation' ) ];
				package: 'CSL-Tests' with: [ spec requires: #( 'CSL' ) ].
			spec
				group: 'Core' with: #( 'CSL' );
				group: 'Tests' with: #( 'Core' 'CSL-Tests' );
				group: 'all' with: #( 'Tests' );
				group: 'default' with: #( 'Core' ) ]
]
