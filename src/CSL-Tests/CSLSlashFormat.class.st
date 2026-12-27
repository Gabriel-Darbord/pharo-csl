"
I am the format of a program that uses CSL: I put slashes around italic text.
"
Class {
	#name : 'CSLSlashFormat',
	#superclass : 'CSLFormat',
	#category : 'CSL-Tests-Styles',
	#package : 'CSL-Tests',
	#tag : 'Styles'
}

{ #category : 'decorations' }
CSLSlashFormat >> italic: aString [

	^ '/{1}/' format: { aString }
]
