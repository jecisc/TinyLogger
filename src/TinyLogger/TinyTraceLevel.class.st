"
Description
--------------------

I represent the `TRACE` logging severity.
"
Class {
	#name : 'TinyTraceLevel',
	#superclass : 'TinyLogLevel',
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyTraceLevel class >> priority [
	^ 100
]

{ #category : 'accessing' }
TinyTraceLevel class >> severity [
	^ 'TRACE'
]
