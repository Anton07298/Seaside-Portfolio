"
Saves all different users inside a list
"
Class {
	#name : 'PortfolioUsers',
	#superclass : 'Object',
	#instVars : [
		'users'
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
    (users anySatisfy: [ :each | each username sameAs: name ])
        ifTrue: [ self error: 'That username already exists.' ].
    (users anySatisfy: [ :each | each portfolio == anExistingPortfolio ])
        ifTrue: [ self error: 'That portfolio already belongs to a user.' ].

    userPortfolio := anExistingPortfolio ifNil: [ Portfolio new ].
    user := PortfolioUser named: name portfolio: userPortfolio.
    users add: user.
    ^ user
]

{ #category : 'accessing' }
PortfolioUsers >> allUsers [
    ^ users copy
]

{ #category : 'initialization' }
PortfolioUsers >> initialize [
    super initialize.
    users := OrderedCollection new
]
