"
For Asset Prices 
"
Class {
	#name : 'PortfolioAssets',
	#superclass : 'Object',
	#instVars : [
		'assetCode',
		'pricesByDate'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'accessing' }
PortfolioAssets >> assetCode [
    ^ assetCode
]

{ #category : 'accessing' }
PortfolioAssets >> assetCode: aCode [
    assetCode := aCode
]

{ #category : 'testing' }
PortfolioAssets >> hasPriceOn: aDate [
    ^ pricesByDate includesKey: aDate
]

{ #category : 'initialization' }
PortfolioAssets >> initialize [
    super initialize.
    pricesByDate := Dictionary new
]

{ #category : 'accessing' }
PortfolioAssets >> priceOn: aDate [
    ^ pricesByDate at: aDate ifAbsent: [
        self error: ('Missing {1} price for {2}'
            format: { assetCode . aDate yyyymmdd }) ]
]

{ #category : 'accessing' }
PortfolioAssets >> priceOn: aDate put: randPrice [
    pricesByDate at: aDate put: randPrice
]

{ #category : 'calculating' }
PortfolioAssets >> resultOn: aDate fromTransfers: accountTransfers [
    | units |
    units := self unitsFrom: accountTransfers.
    ^ { assetCode. units. units * (self priceOn: aDate) }
]

{ #category : 'calculating' }
PortfolioAssets >> unitsFrom: accountTransfers [
    ^ accountTransfers sumNumbers: [ :each |
        (each amountInZarForAccount: assetCode)
            / (self priceOn: each transferDate) ]
]
