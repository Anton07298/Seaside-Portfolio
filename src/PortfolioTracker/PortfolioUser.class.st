"
Creates one user and their collection of transactions
"
Class {
	#name : 'PortfolioUser',
	#superclass : 'Object',
	#instVars : [
		'username',
		'portfolio'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'initialization' }
PortfolioUser >> initializeNamed: aUsername portfolio: aPortfolio [
    username := aUsername.
    portfolio := aPortfolio
]

{ #category : 'accessing' }
PortfolioUser >> portfolio [
    ^ portfolio
]

{ #category : 'accessing' }
PortfolioUser >> username [
    ^ username
]
