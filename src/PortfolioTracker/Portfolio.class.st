"
Save all transactions
"
Class {
	#name : 'Portfolio',
	#superclass : 'Object',
	#instVars : [
		'transfers'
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
    | fromAccount toAccount accounts transferAssetCodes assetsByCode transferDate |

    aTransfer hasValidDetails ifFalse: [ ^ false ].

    fromAccount := aTransfer fromAccount.
    toAccount := aTransfer toAccount.
    accounts := self class accountCodes.
    (accounts includes: fromAccount) ifFalse: [ ^ false ].
    (accounts includes: toAccount) ifFalse: [ ^ false ].

    transferAssetCodes := self class assetCodes select: [ :assetCode |
        aTransfer involvesAccount: assetCode ].
    ((transferAssetCodes includes: fromAccount) and: [ toAccount = 'STDB' ])
        ifTrue: [ ^ false ].

    transferAssetCodes ifNotEmpty: [
        assetsByCode := self loadAssets.
        transferDate := aTransfer transferDate.
        (transferAssetCodes allSatisfy: [ :assetCode |
            (assetsByCode at: assetCode) hasPriceOn: transferDate ])
                ifFalse: [ ^ false ] ].

    transfers add: aTransfer.
    ^ true
]

{ #category : 'initialization' }
Portfolio >> initialize [
    super initialize.
    transfers := OrderedCollection new
]

{ #category : 'loading' }
Portfolio >> loadAssets [
    ^ PortfolioPriceLoader
        loadAssetsFrom: FileLocator imageDirectory
        assetCodes: self class assetCodes
]

{ #category : 'calculating' }
Portfolio >> lunoBalanceUpTo: valuationDate [
    ^ (self transfersFor: 'LUNO' upTo: valuationDate)
        sumNumbers: [ :transfer |
            transfer amountInZarForAccount: 'LUNO' ]
]

{ #category : 'removing' }
Portfolio >> removeLastTransfer [
    transfers removeLast
]

{ #category : 'as yet unclassified' }
Portfolio >> restoreTransfers: savedTransfers [
    transfers := OrderedCollection withAll: savedTransfers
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
    | assetsByCode assetResults |
    assetsByCode := self loadAssets.
    assetResults := assetsByCode keys sorted collect: [ :assetCode |
        (assetsByCode at: assetCode)
            resultOn: valuationDate
            fromTransfers: (self transfersFor: assetCode upTo: valuationDate) ].

    ^ PortfolioValuation
        assetResults: assetResults
        lunoBalance: (self lunoBalanceUpTo: valuationDate)
]
