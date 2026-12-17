"
Save all transactions
"
Class {
	#name : 'Portfolio',
	#superclass : 'Object',
	#instVars : [
		'transfers',
		'assets'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
Portfolio class >> accountCodes [
    ^ #('STDB' 'LUNO') , self assetCodes
]

{ #category : 'accessing' }
Portfolio class >> assetCodes [
    ^ #('BTC' 'ETH')
]

{ #category : 'adding' }
Portfolio >> addTransfer: aTransfer [
    | fromAccount toAccount accounts transferDate missingCryptoPrice |
    aTransfer hasValidDetails ifFalse: [ ^ false ].

    fromAccount := aTransfer fromAccount.
    toAccount := aTransfer toAccount.
    accounts := self class accountCodes.

    (accounts includes: fromAccount) ifFalse: [ ^ false ].
    (accounts includes: toAccount) ifFalse: [ ^ false ].

    ((assets includesKey: fromAccount) and: [ toAccount = 'STDB' ])
        ifTrue: [ ^ false ].

    transferDate := aTransfer transferDate.
    missingCryptoPrice := self class assetCodes anySatisfy: [ :assetCode |
        (aTransfer involvesAccount: assetCode) and: [
            | asset |
            asset := assets at: assetCode ifAbsent: [ nil ].
            asset isNil or: [ (asset hasPriceOn: transferDate) not ] ] ].
    missingCryptoPrice ifTrue: [ ^ false ].

    transfers add: aTransfer.
    ^ true
]

{ #category : 'testing' }
Portfolio >> hasPricesOn: aDate [
    ^ assets values allSatisfy: [ :asset | asset hasPriceOn: aDate ]
]

{ #category : 'initialization' }
Portfolio >> initialize [
    | folder |
    super initialize.
    transfers := OrderedCollection new.
    folder := FileLocator imageDirectory.
    assets := PortfolioPriceLoader
        loadAssetsFrom: folder
        assetCodes: self class assetCodes
]

{ #category : 'calculating' }
Portfolio >> lunoBalanceUpTo: valuationDate [
    | lunoTransfers total |
    lunoTransfers := self transfersFor: 'LUNO' upTo: valuationDate.
    total := 0.

    lunoTransfers do: [ :transfer |
        total := total + (transfer amountInZarForAccount: 'LUNO') ].

    ^ total
]

{ #category : 'accessing' }
Portfolio >> transfers [
    ^ transfers copy
]

{ #category : 'accessing' }
Portfolio >> transfersFor: accountCode upTo: cutoffDate [
    ^ transfers select: [ :transfer |
        (transfer involvesAccount: accountCode)
            and: [ transfer transferDate <= cutoffDate ] ]
]

{ #category : 'calculating' }
Portfolio >> valuationOn: valuationDate [
    | assetResults |

    (self hasPricesOn: valuationDate) ifFalse: [
        self error: 'Your CSV has no prices for this date.' ].

    assetResults := assets keys sorted collect: [ :assetCode |
        (assets at: assetCode)
            resultOn: valuationDate
            fromTransfers: (self transfersFor: assetCode
                upTo: valuationDate) ].

    ^ PortfolioValuation
        on: valuationDate
        assetResults: assetResults
        lunoBalance: (self lunoBalanceUpTo: valuationDate)
]
