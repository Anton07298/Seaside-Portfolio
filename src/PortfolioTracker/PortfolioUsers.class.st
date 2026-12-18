"
Saves all different users inside a list
"
Class {
	#name : 'PortfolioUsers',
	#superclass : 'Object',
	#instVars : [
		'users'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'adding' }
PortfolioUsers >> addNamed: aUsername [
    | username user |

    username := aUsername trimBoth.
    self validateUsername: username.

    user := PortfolioUser named: username portfolio: Portfolio new.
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

{ #category : 'private' }
PortfolioUsers >> validateUsername: aUsername [

    aUsername isEmpty ifTrue: [
        self error: 'Enter a username.' ].

    (users anySatisfy: [ :existingUser |
        existingUser username sameAs: aUsername ]) ifTrue: [
            self error: 'That username already exists.' ]
]
