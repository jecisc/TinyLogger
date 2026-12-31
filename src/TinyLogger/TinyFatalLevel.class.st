"
Description
--------------------

I represent the `FATAL` logging severity.
"
Class {
	#name : 'TinyFatalLevel',
	#superclass : 'TinyLogLevel',
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyFatalLevel class >> priority [
	^ 600
]

{ #category : 'accessing' }
TinyFatalLevel class >> severity [
	^ 'FATAL'
]
