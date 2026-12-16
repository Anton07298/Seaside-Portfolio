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
    ^ self addNamed: aUsername portfolio: nil
]

{ #category : 'adding' }
PortfolioUsers >> addNamed: aUsername portfolio: anExistingPortfolio [
    | name userPortfolio user |
    name := aUsername trimBoth.
    name isEmpty ifTrue: [ self error: 'Enter a username.' ].
    (userRegistry anySatisfy: [ :each | each username sameAs: name ])
        ifTrue: [ self error: 'That username already exists.' ].
    (userRegistry anySatisfy: [ :each | each portfolio == anExistingPortfolio ])
        ifTrue: [ self error: 'That portfolio already belongs to a user.' ].

    userPortfolio := anExistingPortfolio ifNil: [ Portfolio new ].
    user := PortfolioUser new.
	 user initializeNamed: name portfolio: userPortfolio.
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
