"
Description
--------------------

I am the main entry point of the project. This project is build with a composite design pattern and I am the composite. I contain subclasses of TinyLeafLogger.

I am a default instance that is used by default in the image when you send #record to a string for example. This instance should be configured by the user before use, or it will do nothing.
It is also possible to create another instance with different loggers and to use it. You can also change the default logger objects will use to record logs with the `TinyCurrentLogger` dynamic variable (See example below).

The user can configure the timestamp formatting via the #timestampFormatBlock parameter. Levelled records are formatted through #levelPrefixBlock, which receives a stream and a TinyLogLevel and defaults to `[LEVEL] `.

Public API and Key Messages
--------------------

- #record:								Record an INFO message without a level prefix
- #record:atLevel:					Record at a selected level with its configurable level prefix
- #levelPrefixBlock:					Customize or suppress level markup independently of the timestamp
- #clearLog								Clear the output of the sub loggers
- #execute:recordedAs:				Execute a block and record the task without a level prefix
- #execute:recordedAs:atLevel:	Execute a block and record the task at a selected level
- #addStdoutLogger 					Add a logger on Stdout
- #addTranscriptLogger				Add a logger on the Transcript
- #addFileLogger						Add a logger that will log in a file named `TinyLogger.log`
- #addFileLoggerNamed:				Add a logger on a file whose name is passed as parameter
- #ensureX								Variant of all previous #addX message. This one will add the new logger only if there is not equivalent logger already present
- #timestampFormatBlock:			Give as parameter a block taking a stream as parameter and writing the timestamp you want
- #indentationString:				Allow to customize the identation string. By default it is a tab, but you can use spaces instead.
- #indentExecutionBlock:			Allow to add an extra indentation to block from #execute:recordedAs: .

Examples
--------------------

```Smalltalk
	""Add two file loggers, a stdio logger and a transcript logger to the default logger.""
	TinyLogger default
		addTranscriptLogger;
		addStdoutLogger;
		addFileLoggerNamed: 'Test.log';
		addFileLoggerNamed: 'MyOtherLog.log'.

	""Record a string via the default logger""
	'My string' record.
	TinyLogger default record: 'My string'.
	'My warning' recordAtLevel: TinyWarnLevel.
	TinyLogger default record: 'An error occurred' atLevel: TinyErrorLevel.

	""Record with nesting via the default logger""
	self execute: [ 1 to: 10 do: [ :value | value asString record ] ] recordedAs: 'Task with only one nesting.'.
	self execute: [ self rebuildIndex ] recordedAs: 'Rebuilding index.' atLevel: TinyErrorLevel.

	self execute: [
		1 to: 10 do: [ :value1 |
			self execute: [
				1 to: value1 do: [ :value2 | value2 asString record ]
				] recordedAs: 'My second nest'
			 ]
		 ] recordedAs: 'My first nest'.

	""Record with a non default logger""
	TinyLogger new
		addTranscriptLogger;
		record: 'Test'.

	""Change the default logger Objects should use during the execution of a subpart of the system""
	TinyCurrentLogger value: (TinyLogger new addTranscriptLogger; yourself) during: [
		'test' record.
		TinyCurrentLogger value record: 'Test2'
	].

	""Change the default timestamp format or identation string""
	TinyLogger default
		timestampFormatBlock: [ :aStream :timestamp | timestamp asDate printOn: aStream. aStream << ' '. ""Cannot use #space because of Stdio streams"" timestamp asTime print24: true on: aStream ];
		indentationString: '  ';
		indentExecutionBlock: true.
```

Internal Representation and Key Implementation Points.
--------------------

    Instance Variables
	depth:							<anInteger>		I record the depth level of the nesting.
	loggersMap:					<aDictonary>		I am used to store the loggers. I keep for each kind of loggers a collection of their instances.
	timestampFormatBlock:		<aBlock>			I am a block defining the way the timestamp should be written.
	indentationString:			<aString>			I am a String used to ident logs.
	indentExecutionBlock:		<aBoolean> 		Allow to add an extra indentation to block from #execute:recordedAs:.
	level:							<aTinyLogLevel class>	I am the minimal severity to record. By default I am `TinyInfoLevel`.
	levelPrefixBlock:				<aBlock>			I am a block defining the way the prefix of the records with a level should be written.

    Shared Variables
	Default:						<aTinyLogger>	I am the logger used by default in the image.
"
Class {
	#name : 'TinyLogger',
	#superclass : 'TinyAbstractLogger',
	#instVars : [
		'timestampFormatBlock',
		'indentationString',
		'depth',
		'loggersMap',
		'indentExecutionBlock',
		'level',
		'levelPrefixBlock'
	],
	#classVars : [
		'Default'
	],
	#category : 'TinyLogger-Core',
	#package : 'TinyLogger',
	#tag : 'Core'
}

{ #category : 'accessing' }
TinyLogger class >> default [
	^ Default ifNil: [ Default := self new ]
]

{ #category : 'accessing' }
TinyLogger class >> default: anObject [
	Default := anObject
]

{ #category : 'class initialization' }
TinyLogger class >> reset [
	self default: nil
]

{ #category : 'public API' }
TinyLogger >> addFileLogger [
	"Since no file name is passed as parameter, I will log in a file named `TinyLogger.log` next to the image."

	self addLogger: TinyFileLogger new
]

{ #category : 'public API' }
TinyLogger >> addFileLoggerNamed: aString [
	^ self addLogger: (TinyFileLogger named: aString)
]

{ #category : 'public API' }
TinyLogger >> addLogger: aLogger [

	^ (self loggersMap at: aLogger kind ifAbsentPut: [ OrderedCollection new ]) add: (aLogger parentLogger: self)
]

{ #category : 'public API' }
TinyLogger >> addStdoutLogger [
	self addLogger: TinyStdoutLogger new
]

{ #category : 'public API' }
TinyLogger >> addTranscriptLogger [
	self addLogger: TinyTranscriptLogger new
]

{ #category : 'logging' }
TinyLogger >> clearLog [
	self loggers do: #clearLog
]

{ #category : 'nesting' }
TinyLogger >> decreaseDepthLevel [
	self depth: self depth - 1
]

{ #category : 'accessing' }
TinyLogger >> defaultLevelPrefixBlock [
	^ [ :aStream :aTinyLogLevel | aStream << '[' << aTinyLogLevel severity << '] ' ]
]

{ #category : 'accessing' }
TinyLogger >> defaultTimestampFormatBlock [
	^ [ :aStream :timestamp | aStream << timestamp asString ]
]

{ #category : 'accessing' }
TinyLogger >> depth [
	^ depth
]

{ #category : 'accessing' }
TinyLogger >> depth: anObject [
	depth := anObject
]

{ #category : 'public API' }
TinyLogger >> ensureFileLogger [
	"Ensure a file logger to `TinyLogger.log` is in the logger. In case one already exists, does nothing."

	self ensureFileLoggerNamed: TinyFileLogger defaultFileName
]

{ #category : 'public API' }
TinyLogger >> ensureFileLoggerNamed: aString [
	"Ensure a file logger to a file whose name is given as parameter is in the logger. In case one already exists, does nothing."

	^ self fileLoggers
		detect: [ :e | e fileName = aString ]
		ifNone: [ self addFileLoggerNamed: aString ]
]

{ #category : 'public API' }
TinyLogger >> ensureStdoutLogger [
	self stdoutLoggers ifEmpty: [ self addStdoutLogger ]
]

{ #category : 'public API' }
TinyLogger >> ensureTranscriptLogger [
	self transcriptLoggers ifEmpty: [ self addTranscriptLogger ]
]

{ #category : 'public API' }
TinyLogger >> execute: aBlock recordedAs: aBlockOrString [
	^ self
		  execute: aBlock
		  recordedAs: aBlockOrString
		  atLevel: TinyInfoLevel
		  recordingWith: [ :aString | self record: aString ]
]

{ #category : 'public API' }
TinyLogger >> execute: aBlock recordedAs: aBlockOrString atLevel: aTinyLogLevel [
	^ self
		  execute: aBlock
		  recordedAs: aBlockOrString
		  atLevel: aTinyLogLevel
		  recordingWith: [ :aString | self record: aString atLevel: aTinyLogLevel ]
]

{ #category : 'private' }
TinyLogger >> execute: aBlock recordedAs: aBlockOrString atLevel: aTinyLogLevel recordingWith: aRecordingBlock [
	| logMessage result errorMessage |
	(self hasLoggers and: [ self isEnabledFor: aTinyLogLevel ]) ifFalse: [
		^ self execute: aBlock withoutRecordingMessage: aBlockOrString ].
	logMessage := self recordMessageFrom: aBlockOrString.
	self indentExecutionBlock ifTrue: [ self increaseDepthLevel ].
	aRecordingBlock value: 'Begin: ' , logMessage.
	self increaseDepthLevel.
	[
		[ result := aBlock cull: logMessage ]
			on: Error
			do: [ :exception | "If there is an error, we keep the message and pass it. The message will be used in the #ifCurtailed: to ensure we keep the right indentation and print a better result to the user."
					errorMessage := exception printString.
					exception pass ] ] ifCurtailed: [ "If there is an unexpected termination of the execution, print that there was an error."
			self decreaseDepthLevel.
			aRecordingBlock value:
				'End with error: ' , logMessage , '.' , (errorMessage ifNil: [ '' ] ifNotNil: [ ' Error message: "' , errorMessage , '"' ]).
			self indentExecutionBlock ifTrue: [ self decreaseDepthLevel ] ].

	self decreaseDepthLevel.
	aRecordingBlock value: 'End: ' , logMessage.
	self indentExecutionBlock ifTrue: [ self decreaseDepthLevel ].
	^ result
]

{ #category : 'private' }
TinyLogger >> execute: aBlock withoutRecordingMessage: aBlockOrString [
	^ aBlock numArgs = 0
		  ifTrue: [ aBlock value ]
		  ifFalse: [ aBlock cull: (self recordMessageFrom: aBlockOrString) ]
]

{ #category : 'accessing - loggers' }
TinyLogger >> fileLoggers [
	^ self loggersMap at: TinyFileLogger kind ifAbsentPut: [ OrderedCollection new ]
]

{ #category : 'testing' }
TinyLogger >> hasLoggers [
	^ self loggersMap isNotEmpty
]

{ #category : 'nesting' }
TinyLogger >> increaseDepthLevel [
	self depth: self depth + 1
]

{ #category : 'accessing' }
TinyLogger >> indentExecutionBlock [
	"By setting this to true, it will add an extra indentation to #execute:recordedAs:  blocks.
	
	Setting to true: 
		
		2018-11-29T23:21:04.897775+01:00: 	Begin: Task
		2018-11-29T23:21:04.900775+01:00: 	  Log
		2018-11-29T23:21:04.909775+01:00: 	End: Task
	
	Setting to false: 
		
		2018-11-29T23:21:04.897775+01:00: Begin: Task
		2018-11-29T23:21:04.900775+01:00:   Log
		2018-11-29T23:21:04.909775+01:00: End: Task
	"
	^ indentExecutionBlock
]

{ #category : 'accessing' }
TinyLogger >> indentExecutionBlock: anObject [
	indentExecutionBlock := anObject
]

{ #category : 'accessing' }
TinyLogger >> indentationString [
	^ indentationString
]

{ #category : 'accessing' }
TinyLogger >> indentationString: aString [
	indentationString := aString
]

{ #category : 'initialization' }
TinyLogger >> initialize [
	super initialize.
	self depth: 0.
	self timestampFormatBlock: self defaultTimestampFormatBlock.
	self levelPrefixBlock: self defaultLevelPrefixBlock.
	self loggersMap: Dictionary new.
	self indentationString: String tab.
	self indentExecutionBlock: false.
	self level: TinyInfoLevel
]

{ #category : 'testing' }
TinyLogger >> isEnabledFor: aTinyLogLevel [
	^ self level allows: aTinyLogLevel
]

{ #category : 'accessing' }
TinyLogger >> level [
	^ level
]

{ #category : 'accessing' }
TinyLogger >> level: aTinyLogLevel [
	level := aTinyLogLevel
]

{ #category : 'accessing' }
TinyLogger >> levelPrefixBlock [
	^ levelPrefixBlock
]

{ #category : 'accessing' }
TinyLogger >> levelPrefixBlock: aBlock [
	levelPrefixBlock := aBlock
]

{ #category : 'accessing' }
TinyLogger >> loggers [
	"Since the loggers variable contains a dictionary of loggers, here we faltten the dictonary."
	^ self loggersMap values flatCollect: #yourself
]

{ #category : 'accessing' }
TinyLogger >> loggersMap [
	^ loggersMap
]

{ #category : 'accessing' }
TinyLogger >> loggersMap: anObject [
	loggersMap := anObject
]

{ #category : 'logging' }
TinyLogger >> record: aBlockOrString [
	"If a block is provided, it is only evaluated if a logger is present and its configured level accepts INFO.
	The block must return a string that will be recorded."
	| message |
	(self hasLoggers and: [ self isEnabledFor: TinyInfoLevel ]) ifFalse: [ ^ self ].
	message := self recordMessageFrom: aBlockOrString.
	self loggers do: [ :each | each record: message ]
]

{ #category : 'public API' }
TinyLogger >> record: aBlockOrString atLevel: aTinyLogLevel [
	"If a block is provided, it is only evaluated if a logger is present and the requested level is enabled.
	The block must return a string that will be recorded."
	| message |
	(self hasLoggers and: [ self isEnabledFor: aTinyLogLevel ]) ifFalse: [ ^ self ].
	message := self recordMessageFrom: aBlockOrString.
	self loggers do: [ :each | each record: message atLevel: aTinyLogLevel ]
]

{ #category : 'private' }
TinyLogger >> recordMessageFrom: aBlockOrString [
	^ aBlockOrString isBlock
		  ifTrue: [ aBlockOrString value ]
		  ifFalse: [ aBlockOrString ]
]

{ #category : 'public API' }
TinyLogger >> removeAllLoggers [
	self loggers do: [ :each | self removeLogger: each ]
]

{ #category : 'public API' }
TinyLogger >> removeFileLoggers [
	self fileLoggers removeAll
]

{ #category : 'public API' }
TinyLogger >> removeLogger: aLogger [
	(self loggersMap at: aLogger kind ifAbsentPut: [ OrderedCollection new ]) remove: aLogger
]

{ #category : 'public API' }
TinyLogger >> removeStdoutLoggers [
	self stdoutLoggers removeAll
]

{ #category : 'public API' }
TinyLogger >> removeTranscriptLoggers [
	self transcriptLoggers removeAll
]

{ #category : 'accessing - loggers' }
TinyLogger >> stdoutLoggers [
	^ self loggersMap at: TinyStdoutLogger kind ifAbsentPut: [ OrderedCollection new ]
]

{ #category : 'accessing' }
TinyLogger >> timestampFormatBlock [
	^ timestampFormatBlock
]

{ #category : 'accessing' }
TinyLogger >> timestampFormatBlock: anObject [
	timestampFormatBlock := anObject
]

{ #category : 'accessing - loggers' }
TinyLogger >> transcriptLoggers [
	^ self loggersMap at: TinyTranscriptLogger kind ifAbsentPut: [ OrderedCollection new ]
]

{ #category : 'public API' }
TinyLogger >> withDefaultLoggers [
	self
		removeAllLoggers;
		addTranscriptLogger;
		addStdoutLogger;
		addFileLogger
]
