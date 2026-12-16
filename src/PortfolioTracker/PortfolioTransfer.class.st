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
		'transferDate'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
PortfolioTransfer >> amountInZar [
    ^ amountInZar
]

{ #category : 'calculating' }
PortfolioTransfer >> amountInZarForAccount: accountCode [
    fromAccount = toAccount ifTrue: [ ^ 0 ].
    fromAccount = accountCode ifTrue: [ ^ amountInZar negated ].
    toAccount = accountCode ifTrue: [ ^ amountInZar ].
    ^ 0
]

{ #category : 'accessing' }
PortfolioTransfer >> descriptionForAccount: accountCode [
    accountCode = fromAccount ifTrue: [ ^ toAccount ].
    ^ fromAccount
]

{ #category : 'instance creation' }
PortfolioTransfer >> from: sender to: receiver amountInZar: anAmountInZar transactionDate: aDate [
    fromAccount := sender.
    toAccount := receiver.
    amountInZar := anAmountInZar.
    transferDate := aDate
]

{ #category : 'instance creation' }
PortfolioTransfer >> from: sender to: receiver amountInZar: anAmountInZar transferDate: aDate [
    fromAccount := sender.
    toAccount := receiver.
    amountInZar := anAmountInZar.
    transferDate := aDate
]

{ #category : 'accessing' }
PortfolioTransfer >> fromAccount [
    ^ fromAccount
]

{ #category : 'testing' }
PortfolioTransfer >> involvesAccount: accountCode [
    ^ (fromAccount = accountCode) or: [ toAccount = accountCode ]
]

{ #category : 'accessing' }
PortfolioTransfer >> toAccount [
    ^ toAccount
]

{ #category : 'accessing' }
PortfolioTransfer >> transferDate [
    ^ transferDate
]
