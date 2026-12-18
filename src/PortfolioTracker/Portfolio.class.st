"
Save all transactions
"
Class {
	#name : 'Portfolio',
	#superclass : 'Object',
	#instVars : [
		'transfers',
		'assetsByCode'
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

    aTransfer hasValidDetails ifFalse: [ ^ false ].
    (self hasValidAccountsFor: aTransfer) ifFalse: [ ^ false ].
    (self hasRequiredPricesFor: aTransfer) ifFalse: [ ^ false ].

    transfers add: aTransfer.
    ^ true
]

{ #category : 'private' }
Portfolio >> assetsByCode [
    ^ assetsByCode ifNil: [
        assetsByCode := PortfolioPriceLoader
            loadAssetsFor: self class assetCodes ]
]

{ #category : 'private' }
Portfolio >> hasRequiredPricesFor: aTransfer [
    | transferAssetCodes assets transferDate |

    transferAssetCodes := self class assetCodes select: [ :assetCode |
        aTransfer involvesAccount: assetCode ].

    transferAssetCodes ifEmpty: [ ^ true ].

    assets := self assetsByCode.
    transferDate := aTransfer transferDate.

    ^ transferAssetCodes allSatisfy: [ :assetCode |
        (assets at: assetCode) hasPriceOn: transferDate ]
]

{ #category : 'private' }
Portfolio >> hasValidAccountsFor: aTransfer [
    | fromAccount toAccount accounts |

    fromAccount := aTransfer fromAccount.
    toAccount := aTransfer toAccount.
    accounts := self class accountCodes.

    (accounts includes: fromAccount) ifFalse: [ ^ false ].
    (accounts includes: toAccount) ifFalse: [ ^ false ].

    ((self class assetCodes includes: fromAccount)
        and: [ toAccount = 'STDB' ])
        ifTrue: [ ^ false ].

    ^ true
]

{ #category : 'initialization' }
Portfolio >> initialize [
    super initialize.
    transfers := OrderedCollection new
]

{ #category : 'calculating' }
Portfolio >> lunoBalanceUpTo: cutoffDate [
    ^ (self transfersFor: 'LUNO' upTo: cutoffDate)
        sumNumbers: [ :transfer |
            transfer amountInZarForAccount: 'LUNO' ]
]

{ #category : 'updating' }
Portfolio >> resetAssets [
    assetsByCode := nil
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
    | assets assetResults |

    assets := self assetsByCode.

    assetResults := assets keys sorted collect: [ :assetCode |
        (assets at: assetCode)
            valuationOn: valuationDate
            fromTransfers: (self transfersFor: assetCode upTo: valuationDate) ].

    ^ PortfolioValuation
        assetResults: assetResults
        lunoBalance: (self lunoBalanceUpTo: valuationDate)
]
