"
Does Valuation on specific date for finding total value of portfolio
"
Class {
	#name : 'PortfolioValuation',
	#superclass : 'Object',
	#instVars : [
		'valuationDate',
		'assetResults',
		'lunoBalance'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'instance creation' }
PortfolioValuation class >> on: aDate assetResults: results lunoBalance: aBalance [
    ^ self new
        initializeOn: aDate
        assetResults: results
        lunoBalance: aBalance
]

{ #category : 'enumerating' }
PortfolioValuation >> assetResultsDo: aBlock [
    assetResults do: [ :result |
        aBlock value: result first value: result second value: result third ]
]

{ #category : 'initialization' }
PortfolioValuation >> initializeOn: aDate assetResults: results lunoBalance: aBalance [
    valuationDate := aDate.
    assetResults := results.
    lunoBalance := aBalance
]

{ #category : 'accessing' }
PortfolioValuation >> lunoBalance [
    ^ lunoBalance
]

{ #category : 'calculating' }
PortfolioValuation >> totalWorth [
    | total |
    total := lunoBalance.

    assetResults do: [ :result |
        total := total + result third ].

    ^ total
]
