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

{ #category : 'instance creation' }
PortfolioTransfer class >> from: sender to: receiver amountInZar: anAmount transferDate: aDate [
    ^ self new
        initializeFrom: sender
        to: receiver
        amountInZar: anAmount
        transferDate: aDate
]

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
    accountCode = fromAccount ifTrue: [ ^ self toAccount ].
    accountCode = toAccount ifTrue: [ ^ self fromAccount ].
    ^ ''
]

{ #category : 'accessing' }
PortfolioTransfer >> fromAccount [
    ^ fromAccount copy
]

{ #category : 'testing' }
PortfolioTransfer >> hasValidDetails [
    (transferDate isKindOf: Date) ifFalse: [ ^ false ].

    (fromAccount isString and: [ toAccount isString ])
        ifFalse: [ ^ false ].

    fromAccount = toAccount ifTrue: [ ^ false ].

    ^ amountInZar isNumber and: [
        amountInZar > 0 and: [
            amountInZar isInfinite not ] ]
]

{ #category : 'initialization' }
PortfolioTransfer >> initializeFrom: sender to: receiver amountInZar: anAmount transferDate: aDate [
    fromAccount ifNotNil: [
        self error: 'Transfer already initialized.' ].

    fromAccount := sender copy.
    toAccount := receiver copy.
    amountInZar := anAmount.
    transferDate := aDate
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
