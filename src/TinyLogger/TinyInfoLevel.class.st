"
Description
--------------------

I represent the `INFO` logging severity.
"
Class {
	#name : 'TinyInfoLevel',
	#superclass : 'TinyLogLevel',
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyInfoLevel class >> priority [
	^ 300
]

{ #category : 'accessing' }
TinyInfoLevel class >> severity [
	^ 'INFO'
]
