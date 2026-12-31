"
Description
--------------------

I represent the `WARN` logging severity.
"
Class {
	#name : 'TinyWarnLevel',
	#superclass : 'TinyLogLevel',
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyWarnLevel class >> priority [
	^ 400
]

{ #category : 'accessing' }
TinyWarnLevel class >> severity [
	^ 'WARN'
]
