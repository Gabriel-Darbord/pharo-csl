"
I am a directory with copies of three repositories of the CSL project: test-suite, styles and locales. The checks need them, and they are not a part of this repository. The variable CSL_DATA of the environment names the directory; without it the tests that need the data are skipped.
	(CSLData in: 'csl-data' asFileReference) suite failures
"
Class {
	#name : 'CSLData',
	#superclass : 'Object',
	#instVars : [
		'directory'
	],
	#category : 'CSL-Conformance',
	#package : 'CSL-Conformance'
}

{ #category : 'instance creation' }
CSLData class >> fromEnvironment [
	"Answer nil when the environment names no directory."

	^ OSEnvironment current at: 'CSL_DATA' ifPresent: [ :path | self in: path asFileReference ]
]

{ #category : 'instance creation' }
CSLData class >> in: aDirectory [

	^ self new
		  directory: aDirectory;
		  yourself
]

{ #category : 'accessing' }
CSLData class >> repositoryDirectory [
	"Answer the directory of this repository, which has the pages and the files of the comparison. Look where Metacello or Iceberg loaded this package from."

	| sources |
	sources := (self package mcWorkingCopy repositoryGroup repositories
		            select: [ :each | each isKindOf: MCDirectoryRepository ]
		            thenCollect: [ :each | each directory asFileReference ]) , (IceRepository registry
		            select: [ :each | each location isNotNil and: [ each includesPackageNamed: self package name ] ]
		            thenCollect: [ :each | each location asFileReference ]).
	sources do: [ :each |
			{
				each.
				each parent } do: [ :directory | (directory / 'comparison' / 'styles.txt') exists ifTrue: [ ^ directory ] ] ].
	^ self error: 'no repository of this package has the directory comparison'
]

{ #category : 'accessing' }
CSLData >> citeprocTextsFor: aStyleName [
	"Answer the file that citeproc-js wrote for the comparison."

	^ directory / 'citeproc' / (aStyleName , '.json')
]

{ #category : 'accessing' }
CSLData >> directory: aDirectory [

	directory := aDirectory
]

{ #category : 'accessing' }
CSLData >> library [

	^ CSLLibrary styles: self styles locales: directory / 'locales'
]

{ #category : 'accessing' }
CSLData >> styleNames [
	"Answer the names of the independent styles."

	^ (self styles files select: [ :each | each extension = 'csl' ] thenCollect: [ :each | each basenameWithoutExtension ]) sort
]

{ #category : 'accessing' }
CSLData >> styles [

	^ directory / 'styles'
]

{ #category : 'accessing' }
CSLData >> suite [

	^ CSLSuite directory: directory / 'test-suite' / 'processor-tests' / 'humans' library: self library
]
