Class {
	#name : 'Portfolio',
	#superclass : 'Object',
	#instVars : [
		'transactions'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'adding' }
Portfolio >> addTransfer: aTransfer [
    transactions add: aTransfer
]

{ #category : 'initialization' }
Portfolio >> initialize [
    super initialize.
    transactions := OrderedCollection new
]

{ #category : 'accessing' }
Portfolio >> transfers [
    ^ transactions copy
]
