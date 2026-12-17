"
Saves all different users inside a list
"
Class {
	#name : 'PortfolioUsers',
	#superclass : 'Object',
	#instVars : [
		'userRegistry',
		'saveFile',
		'saveSession',
		'writeLock'
	],
	#classVars : [
		'Default'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
PortfolioUsers class >> default [
    (Default isNil or: [ Default isCurrentSession not ]) ifTrue: [
        Default := self new
            loadFrom: (FileLocator imageDirectory / 'portfolio-users.ston') ].
    ^ Default
]

{ #category : 'accessing' }
PortfolioUsers >> addNamed: aUsername [
    ^ writeLock critical: [
        | username user |
        username := aUsername trimBoth.
        username isEmpty ifTrue: [
            self error: 'Enter a username.' ].

        (userRegistry anySatisfy: [ :existingUser |
            existingUser username sameAs: username ])
                ifTrue: [ self error: 'That username already exists.' ].

        user := PortfolioUser named: username portfolio: Portfolio new.
        userRegistry add: user.
        [ self save ] on: Error do: [ :error |
            userRegistry removeLast.
            error pass ].
        user ]
]

{ #category : 'accessing' }
PortfolioUsers >> addTransfer: aTransfer toPortfolio: aPortfolio [
    ^ writeLock critical: [
        (userRegistry anySatisfy: [ :user | user portfolio == aPortfolio ])
            ifFalse: [ self error: 'Close and reopen Portfolio Worth to select the current user.' ].
        (aPortfolio addTransfer: aTransfer) ifFalse: [ ^ false ].

        [ self save ] on: Error do: [ :error |
            aPortfolio removeLastTransfer.
            error pass ].
        true ]
]

{ #category : 'accessing' }
PortfolioUsers >> allUsers [
    ^ userRegistry copy
]

{ #category : 'initialization' }
PortfolioUsers >> initialize [
    super initialize.
    userRegistry := OrderedCollection new.
    writeLock := Mutex new
]

{ #category : 'accessing' }
PortfolioUsers >> isCurrentSession [
    ^ saveSession == SessionManager default currentSession
]

{ #category : 'accessing' }
PortfolioUsers >> loadFrom: aFile [
    | source records |
    saveFile := aFile.
    saveSession := SessionManager default currentSession.
    writeLock ifNil: [ writeLock := Mutex new ].

    source := aFile exists
        ifTrue: [ aFile ]
        ifFalse: [ aFile withExtension: 'bak' ].
    source exists ifFalse: [ ^ self ].

    records := STON fromString: source contents.
    userRegistry := records collect: [ :record |
        | portfolio |
        portfolio := Portfolio new.
        portfolio restoreTransfers: record second.
        PortfolioUser named: record first portfolio: portfolio ]
        as: OrderedCollection.
    ^ self
]

{ #category : 'accessing' }
PortfolioUsers >> save [
    | records temporary backup |
    saveFile ifNil: [ ^ self ].
    self isCurrentSession ifFalse: [
        self error: 'Close and reopen Portfolio Worth before saving.' ].

    records := userRegistry collect: [ :user |
        { user username. user portfolio transfers } ].
    temporary := saveFile withExtension: 'tmp'.
    temporary ensureDelete.
    temporary writeStreamDo: [ :stream |
        STON put: records onStream: stream ].

    backup := saveFile withExtension: 'bak'.
    saveFile exists ifTrue: [
        backup ensureDelete.
        saveFile copy moveTo: backup ].
    temporary moveTo: saveFile
]
