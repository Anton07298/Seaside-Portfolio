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
    | matchingMovements total |
    matchingMovements := self movements select: [ :movement |
        movement key = accountCode ].
    total := 0.
    matchingMovements do: [ :movement |
        total := total + movement value ].
    ^ total
]

{ #category : 'accessing' }
PortfolioTransfer >> amountInZar [
    ^ amountInZar
]

{ #category : 'calculating' }
PortfolioTransfer >> btcMovementAtPrice: priceInZar [
    | btcMovements randMovement |
    btcMovements := self movements select: [ :movement |
        movement key = 'BTC' ].

    randMovement := 0.
    btcMovements do: [ :movement |
        randMovement := randMovement + movement value ].

    ^ randMovement / priceInZar asFloat
]

{ #category : 'accessing' }
PortfolioTransfer >> descriptionForAccount: accountCode [
    accountCode = fromAccount ifTrue: [ ^ toAccount ].
    ^ fromAccount
]

{ #category : 'calculating' }
PortfolioTransfer >> ethMovementAtPrice: priceInZar [
    | btcMovements randMovement |
    btcMovements := self movements select: [ :movement |
        movement key = 'ETH' ].

    randMovement := 0.
    btcMovements do: [ :movement |
        randMovement := randMovement + movement value ].

    ^ randMovement / priceInZar asFloat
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

{ #category : 'instance creation' }
PortfolioTransfer >> movements [
    ^ { fromAccount -> amountInZar negated.
        toAccount -> amountInZar }
]

{ #category : 'accessing' }
PortfolioTransfer >> toAccount [
    ^ toAccount
]

{ #category : 'accessing' }
PortfolioTransfer >> transactionDate [
    ^ transactionDate
]
