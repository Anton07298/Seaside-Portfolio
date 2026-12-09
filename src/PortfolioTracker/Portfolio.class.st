"
Save all transactions
"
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
    aTransfer isDirectCryptoToBank ifTrue: [ ^ false ].
    transactions add: aTransfer.
    ^ true
]

{ #category : 'initialization' }
Portfolio >> initialize [
    super initialize.
    transactions := OrderedCollection new
]

{ #category : 'calculating' }
Portfolio >> netMovementFor: accountCode [
    | allMovements matchingMovements total |
    allMovements := OrderedCollection new.
    transactions do: [ :transfer |
        allMovements addAll: transfer movements ].

    matchingMovements := allMovements select: [ :movement |
        movement key = accountCode ].

    total := 0.
    matchingMovements do: [ :movement |
        total := total + movement value ].
    ^ total
]

{ #category : 'accessing' }
Portfolio >> transfers [
    ^ transactions copy
]

{ #category : 'accessing' }
Portfolio >> transfersFor: accountCode [
    ^ transactions select: [ :transfer |
        transfer involvesAccount: accountCode ]
]
