"
Description
--------------------

I represent the `DEBUG` logging severity.
"
Class {
	#name : 'TinyDebugLevel',
	#superclass : 'TinyLogLevel',
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyDebugLevel class >> priority [
	^ 200
]

{ #category : 'accessing' }
TinyDebugLevel class >> severity [
	^ 'DEBUG'
]
