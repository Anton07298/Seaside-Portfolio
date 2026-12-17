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
PortfolioTransfer >> from: sender to: receiver amountInZar: anAmountInZar transferDate: aDate [
   fromAccount ifNotNil: [
    self error: 'Transfer already initialized.' ].

	fromAccount := sender copy.
	toAccount := receiver copy.
	amountInZar := anAmountInZar.
	transferDate := aDate
]

{ #category : 'accessing' }
PortfolioTransfer >> fromAccount [
    ^ fromAccount copy
]

{ #category : 'testing' }
PortfolioTransfer >> involvesAccount: accountCode [
    ^ (fromAccount = accountCode) or: [ toAccount = accountCode ]
]

{ #category : 'accessing' }
PortfolioTransfer >> toAccount [
    ^ toAccount copy
]

{ #category : 'accessing' }
PortfolioTransfer >> transferDate [
    ^ transferDate
]
