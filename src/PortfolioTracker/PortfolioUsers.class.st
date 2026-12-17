"
Saves all different users inside a list
"
Class {
	#name : 'PortfolioUsers',
	#superclass : 'Object',
	#instVars : [
		'userRegistry'
	],
	#classVars : [
		'Default'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
PortfolioUsers class >> default [
    Default ifNil: [ Default := self new ].
    ^ Default
]

{ #category : 'adding' }
PortfolioUsers >> addNamed: aUsername [
    | username user |
    username := aUsername trimBoth.
    username isEmpty ifTrue: [
        self error: 'Enter a username.' ].

    (userRegistry anySatisfy: [ :existingUser |
        existingUser username sameAs: username ])
            ifTrue: [ self error: 'That username already exists.' ].

    user := PortfolioUser
        named: username
        portfolio: Portfolio new.
    userRegistry add: user.
    ^ user
]

{ #category : 'accessing' }
PortfolioUsers >> allUsers [
    ^ userRegistry copy
]

{ #category : 'initialization' }
PortfolioUsers >> initialize [
    super initialize.
    userRegistry := OrderedCollection new
]
