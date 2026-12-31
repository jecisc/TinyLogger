"
I open a terminal that follows the log file of a `TinyFileLogger`. `TinyFileLogger>>#open` uses me.

I only support Windows, where I open a PowerShell that prints the new records of the file. I do nothing on the other platforms.

## Variables

### Instance variables

- **logger** (`TinyFileLogger`): the logger whose file is followed in the terminal.
"
Class {
	#name : 'TinyOpenTerminalVisitor',
	#superclass : 'OSPlatformVisitor',
	#instVars : [
		'logger'
	],
	#category : 'TinyLogger-System',
	#package : 'TinyLogger',
	#tag : 'System'
}

{ #category : 'as yet unclassified' }
TinyOpenTerminalVisitor class >> openTerminalForFileLogger: aTinyFileLogger [

	^ self new
		  logger: aTinyFileLogger;
		  visit
]

{ #category : 'accessing' }
TinyOpenTerminalVisitor >> logger [

	^ logger
]

{ #category : 'accessing' }
TinyOpenTerminalVisitor >> logger: anObject [

	logger := anObject
]

{ #category : 'accessing' }
TinyOpenTerminalVisitor >> visitWindows: aPlatform [

	LibC runCommand:
		'start powershell -noexit -noprofil -command "& { Get-Content -wait '
		, self logger fileReference pathString , ' }"'
]
