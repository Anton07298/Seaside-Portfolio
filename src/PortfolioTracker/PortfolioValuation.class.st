"
Does Valuation on specific date for finding total value of portfolio
"
Class {
	#name : 'PortfolioValuation',
	#superclass : 'Object',
	#instVars : [
		'assetResults',
		'lunoBalance'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'instance creation' }
PortfolioValuation class >> assetResults: results lunoBalance: aBalance [
    ^ self new
        initializeAssetResults: results
        lunoBalance: aBalance
]

{ #category : 'enumerating' }
PortfolioValuation >> assetResultsDo: aBlock [
    assetResults do: [ :result |
        aBlock value: result first value: result second value: result third ]
]

{ #category : 'initialization' }
PortfolioValuation >> initializeAssetResults: results lunoBalance: aBalance [
    assetResults := results.
    lunoBalance := aBalance
]

{ #category : 'accessing' }
PortfolioValuation >> lunoBalance [
    ^ lunoBalance
]

{ #category : 'enumerating' }
PortfolioValuation >> priceFallbacksDo: aBlock [
    assetResults do: [ :result |
        (result at: 4 ifAbsent: [ nil ]) ifNotNil: [ :fallbackDate |
            aBlock value: result first value: fallbackDate ] ]
]

{ #category : 'calculating' }
PortfolioValuation >> totalWorth [
    | total |
    total := lunoBalance.

    assetResults do: [ :result |
        total := total + result third ].

    ^ total
]
