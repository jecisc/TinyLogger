"
Description
--------------------

I represent the `ERROR` logging severity.
"
Class {
	#name : 'TinyErrorLevel',
	#superclass : 'TinyLogLevel',
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyErrorLevel class >> priority [
	^ 500
]

{ #category : 'accessing' }
TinyErrorLevel class >> severity [
	^ 'ERROR'
]
