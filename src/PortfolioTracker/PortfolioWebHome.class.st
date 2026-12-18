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

{ #category : 'rendering' }
PortfolioWebHome >> renderContentOn: html [
    usersComponent renderAddUserFormOn: html
]

{ #category : 'accessing' }
PortfolioWebHome >> usersComponent: aUsersComponent [
    usersComponent := aUsersComponent
]
