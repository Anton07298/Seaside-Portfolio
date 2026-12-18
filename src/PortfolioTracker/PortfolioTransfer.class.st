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
PortfolioTransfer class >> from: sourceAccount to: destinationAccount amountInZar: anAmount transferDate: aDate [
    ^ self new
        initializeFrom: sourceAccount
        to: destinationAccount
        amountInZar: anAmount
        transferDate: aDate
]

{ #category : 'accessing' }
PortfolioTransfer >> amountInZar [
    ^ amountInZar copy
]

{ #category : 'calculating' }
PortfolioTransfer >> amountInZarForAccount: accountCode [
    fromAccount = toAccount ifTrue: [ ^ 0 ].

    fromAccount = accountCode ifTrue: [
        ^ self amountInZar negated ].

    toAccount = accountCode ifTrue: [
        ^ self amountInZar ].

    ^ 0
]

{ #category : 'accessing' }
PortfolioTransfer >> descriptionForAccount: accountCode [
    accountCode = fromAccount ifTrue: [ ^ self toAccount ].
    accountCode = toAccount ifTrue: [ ^ self fromAccount ].
    ^ nil
]

{ #category : 'accessing' }
PortfolioTransfer >> fromAccount [
    ^ fromAccount copy
]

{ #category : 'private' }
PortfolioTransfer >> hasValidAmount [
    amountInZar isNumber ifFalse: [ ^ false ].
    amountInZar isInfinite ifTrue: [ ^ false ].
    amountInZar > 0 ifFalse: [ ^ false ].

    ^ (amountInZar asFraction * 100) isInteger
]

{ #category : 'testing' }
PortfolioTransfer >> hasValidDetails [
    (transferDate isKindOf: Date) ifFalse: [ ^ false ].
    fromAccount isString ifFalse: [ ^ false ].
    toAccount isString ifFalse: [ ^ false ].
    fromAccount = toAccount ifTrue: [ ^ false ].

    ^ self hasValidAmount
]

{ #category : 'initialization' }
PortfolioTransfer >> initializeFrom: sourceAccount to: destinationAccount amountInZar: anAmount transferDate: aDate [
    fromAccount ifNotNil: [
        self error: 'Transfer already initialized.' ].

    fromAccount := sourceAccount copy.
    toAccount := destinationAccount copy.
    amountInZar := anAmount copy.
    transferDate := aDate copy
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
    ^ transferDate copy
]
