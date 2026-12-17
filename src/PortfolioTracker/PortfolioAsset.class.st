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
PortfolioAsset >> assetCode: aCode [
    assetCode := aCode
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

{ #category : 'accessing' }
PortfolioAsset >> lastPriceDateOnOrBefore: aDate [
    | availableDates |
    availableDates := pricesByDate keys select: [ :priceDate |
        priceDate <= aDate ].
    availableDates ifEmpty: [
        self error: ('No {1} price on or before {2}'
            format: { assetCode. aDate yyyymmdd }) ].
    ^ availableDates max
]

{ #category : 'accessing' }
PortfolioAsset >> priceOn: aDate [
    ^ pricesByDate at: aDate ifAbsent: [
        self error: ('Missing {1} price for {2}'
            format: { assetCode . aDate yyyymmdd }) ]
]

{ #category : 'accessing' }
PortfolioAsset >> priceOn: aDate put: randPrice [
    pricesByDate at: aDate put: randPrice
]

{ #category : 'calculating' }
PortfolioAsset >> priceOnOrBefore: aDate [
    | availableDates |
    availableDates := pricesByDate keys select: [ :priceDate |
        priceDate <= aDate ].
    availableDates ifEmpty: [
        self error: ('No {1} price on or before {2}'
            format: { assetCode. aDate yyyymmdd }) ].
    ^ self priceOn: availableDates max
]

{ #category : 'calculating' }
PortfolioAsset >> resultOn: valuationDate fromTransfers: accountTransfers [
    | unitsHeld priceDate worthInZar fallbackDate |
    unitsHeld := self unitsFrom: accountTransfers.
    unitsHeld isZero ifTrue: [ ^ { assetCode. 0. 0. nil } ].

    priceDate := self lastPriceDateOnOrBefore: valuationDate.
    worthInZar := unitsHeld * (self priceOn: priceDate).
    fallbackDate := priceDate = valuationDate
        ifTrue: [ nil ]
        ifFalse: [ priceDate ].
    ^ { assetCode. unitsHeld. worthInZar. fallbackDate }
]

{ #category : 'calculating' }
PortfolioAsset >> unitsFrom: accountTransfers [
    ^ accountTransfers sumNumbers: [ :each |
        (each amountInZarForAccount: assetCode)
            / (self priceOn: each transferDate) ]
]
