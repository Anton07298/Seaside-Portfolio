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

{ #category : 'calculating' }
PortfolioTransfer >> amountForAccount: accountCode [
    fromAccount = toAccount ifTrue: [ ^ 0 ].
    fromAccount = accountCode ifTrue: [ ^ amountInZar negated ].
    toAccount = accountCode ifTrue: [ ^ amountInZar ].
    ^ 0
]

{ #category : 'accessing' }
PortfolioTransfer >> amountInZar [
    ^ amountInZar
]

{ #category : 'accessing' }
PortfolioTransfer >> descriptionForAccount: accountCode [
    accountCode = fromAccount ifTrue: [ ^ toAccount ].
    ^ fromAccount
]

{ #category : 'instance creation' }
PortfolioTransfer >> from: sender to: receiver amountInZar: randAmount transactionDate: aDate [
    fromAccount := sender.
    toAccount := receiver.
    amountInZar := randAmount.
    transactionDate := aDate
]

{ #category : 'accessing' }
PortfolioTransfer >> fromAccount [
    ^ fromAccount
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

{ #category : 'accessing' }
PortfolioTransfer >> toAccount [
    ^ toAccount
]

{ #category : 'accessing' }
PortfolioTransfer >> transactionDate [
    ^ transactionDate
]
