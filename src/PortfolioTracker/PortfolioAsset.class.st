"
For Asset Prices 
"
Class {
	#name : 'PortfolioAsset',
	#superclass : 'Object',
	#instVars : [
		'assetCode',
		'pricesByDate'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
PortfolioAsset class >> code: anAssetCode [
    ^ self new initializeCode: anAssetCode
]

{ #category : 'testing' }
PortfolioAsset >> hasPriceOn: aDate [
    ^ pricesByDate includesKey: aDate
]

{ #category : 'initialization' }
PortfolioAsset >> initialize [
    super initialize.
    pricesByDate := Dictionary new
]

{ #category : 'initialization' }
PortfolioAsset >> initializeCode: anAssetCode [
    assetCode ifNotNil: [
        self error: 'Asset already initialized.' ].

    anAssetCode ifNil: [
        self error: 'An asset code is required.' ].

    assetCode := anAssetCode copy
]

{ #category : 'accessing' }
PortfolioAsset >> lastPriceDateOnOrBefore: aDate [
    | availableDates |
    availableDates := pricesByDate keys select: [ :priceDate |
        priceDate <= aDate ].
    availableDates ifEmpty: [
        self error: ('No {1} price on or before {2}'
            format: { assetCode. aDate yyyymmdd }) ].
       ^ availableDates max copy
]

{ #category : 'accessing' }
PortfolioAsset >> priceOn: aDate [
    | price |

    price := pricesByDate at: aDate ifAbsent: [
        self error: ('Missing {1} price for {2}'
            format: { assetCode. aDate yyyymmdd }) ].

    ^ price copy
]

{ #category : 'accessing' }
PortfolioAsset >> priceOn: aDate put: randPrice [
    (randPrice > 0 and: [ randPrice isInfinite not ]) ifFalse: [
        self error: 'The price must be positive and finite.' ].

    pricesByDate at: aDate copy put: randPrice copy
]

{ #category : 'calculating' }
PortfolioAsset >> unitsFrom: accountTransfers [
    ^ accountTransfers sumNumbers: [ :transfer |
        (transfer amountInZarForAccount: assetCode)
            / (self priceOn: transfer transferDate) ]
]

{ #category : 'calculating' }
PortfolioAsset >> valuationOn: valuationDate fromTransfers: accountTransfers [
    | unitsHeld priceDate worthInZar fallbackDate |
    unitsHeld := self unitsFrom: accountTransfers.
   unitsHeld isZero ifTrue: [ ^ { assetCode copy. 0. 0. nil } ].

    priceDate := self lastPriceDateOnOrBefore: valuationDate.
    worthInZar := unitsHeld * (self priceOn: priceDate).
    fallbackDate := priceDate = valuationDate
        ifTrue: [ nil ]
        ifFalse: [ priceDate ].
   ^ { assetCode copy. unitsHeld. worthInZar. fallbackDate }
]
