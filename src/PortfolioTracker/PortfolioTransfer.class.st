"
Records a transfer between two accounts and calculates each account’s change in rand.
"
Class {
	#name : 'PortfolioTransfer',
	#superclass : 'Object',
	#instVars : [
		'fromAccount',
		'toAccount',
		'amountInZar'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'instance creation' }
PortfolioTransfer >> from: sender to: receiver amountInZar: randAmount [
    fromAccount := sender.
    toAccount := receiver.
    amountInZar := randAmount
]

{ #category : 'instance creation' }
PortfolioTransfer >> movements [
    ^ { fromAccount -> amountInZar negated.
        toAccount -> amountInZar }
]
