"
Seaside application interface for the portfolio tracker 
"
Class {
	#name : 'PortfolioWebHome',
	#superclass : 'WAComponent',
	#instVars : [
		'usersComponent'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
PortfolioWebHome class >> usersComponent: aUsersComponent [
    ^ self new initializeUsersComponent: aUsersComponent
]

{ #category : 'initialization' }
PortfolioWebHome >> initializeUsersComponent: aUsersComponent [
    usersComponent := aUsersComponent
]

{ #category : 'rendering' }
PortfolioWebHome >> renderContentOn: html [
    usersComponent renderAddUserFormOn: html
]
