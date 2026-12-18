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
        aBlock
            value: result first copy
            value: result second
            value: result third ]
]

{ #category : 'initialization' }
PortfolioValuation >> initializeAssetResults: results lunoBalance: aBalance [
    assetResults ifNotNil: [
        self error: 'Valuation already initialized.' ].

    assetResults := results collect: [ :result |
        result collect: [ :value | value copy ] ].

    lunoBalance := aBalance copy
]

{ #category : 'accessing' }
PortfolioValuation >> lunoBalance [
    ^ lunoBalance
]

{ #category : 'enumerating' }
PortfolioValuation >> priceFallbacksDo: aBlock [
    assetResults do: [ :result |
        result fourth ifNotNil: [ :fallbackDate |
            aBlock
                value: result first copy
                value: fallbackDate copy ] ]
]

{ #category : 'calculating' }
PortfolioValuation >> totalWorth [
    ^ lunoBalance + (assetResults sumNumbers: [ :result |
        result third ])
]
