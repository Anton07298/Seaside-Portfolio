"
Records a transfer between two accounts and calculates each account’s change in rand.
"
Class {
	#name : 'PortfolioTransfer',
	#superclass : 'Object',
	#instVars : [
		'fromAccount',
		'toAccount',
		'amountInZar',
		'transactionDate'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'instance creation' }
PortfolioTransfer >> from: sender to: receiver amountInZar: randAmount transactionDate: aDate [
    fromAccount := sender.
    toAccount := receiver.
    amountInZar := randAmount.
    transactionDate := aDate
]

{ #category : 'testing' }
PortfolioTransfer >> involvesAccount: accountCode [
    ^ (fromAccount = accountCode) or: [ toAccount = accountCode ]
]

{ #category : 'testing' }
PortfolioTransfer >> isDirectCryptoToBank [
    | senderIsCrypto |
    senderIsCrypto := #('BTC' 'ETH') includes: fromAccount.
    ^ senderIsCrypto and: [ toAccount = 'STDB' ]
]

{ #category : 'instance creation' }
PortfolioTransfer >> movements [
    ^ { fromAccount -> amountInZar negated.
        toAccount -> amountInZar }
]

{ #category : 'accessing' }
PortfolioTransfer >> transactionDate [
    ^ transactionDate
]
