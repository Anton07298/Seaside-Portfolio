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
    | transferDate missingCryptoPrice |
    aTransfer amountInZar <= 0 ifTrue: [ ^ false ].
    ((assets includesKey: aTransfer fromAccount)
        and: [ aTransfer toAccount = 'STDB' ]) ifTrue: [ ^ false ].

	 aTransfer fromAccount = aTransfer toAccount ifTrue: [ ^ false ].

    transferDate := aTransfer transferDate.
    missingCryptoPrice := assets values anySatisfy: [ :asset |
        (aTransfer involvesAccount: asset assetCode) and: [
            (asset hasPriceOn: transferDate) not ] ].
    missingCryptoPrice ifTrue: [ ^ false ].

    transfers add: aTransfer.
    ^ true
]

{ #category : 'private' }
Portfolio >> cryptoBalanceFor: asset upTo: cutoffDate [
    | accountCode total |
    accountCode := asset assetCode.
    total := 0.
    (self transfersFor: accountCode upTo: cutoffDate) do: [ :transfer |
        | price |
        price := asset priceOn: transfer transferDate.
        total := total + ((transfer amountInZarForAccount: accountCode) / price asFloat) ].
    ^ total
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
    folder := 'C:/Users/buddy/OneDrive/Desktop/Vacation Work' asFileReference.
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
    | accountTransfers |
    accountTransfers := transfers select: [ :transfer |
        transfer involvesAccount: accountCode ].

    ^ accountTransfers select: [ :transfer |
        transfer transferDate <= cutoffDate ]
]

{ #category : 'calculating' }
Portfolio >> valuationOn: valuationDate [
    | assetResults valuation |
    (self hasPricesOn: valuationDate) ifFalse: [
        self error: 'Your CSV has no prices for this date.' ].

    assetResults := OrderedCollection new.
    assets keys asSortedCollection do: [ :assetCode |
        | asset unitsHeld worthInZar |
        asset := assets at: assetCode.
        unitsHeld := self cryptoBalanceFor: asset upTo: valuationDate.
        worthInZar := unitsHeld * (asset priceOn: valuationDate).
        assetResults add: { assetCode. unitsHeld. worthInZar } ].

    valuation := PortfolioValuation new.
    valuation
        initializeOn: valuationDate
        assetResults: assetResults
        lunoBalance: (self lunoBalanceUpTo: valuationDate).
    ^ valuation
]
