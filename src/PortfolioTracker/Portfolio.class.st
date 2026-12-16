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
    ^ #('STDB' 'LUNO' 'BTC' 'ETH')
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
    super initialize.
    transfers := OrderedCollection new.
    self loadAssetsFrom:
        'C:/Users/buddy/OneDrive/Desktop/Vacation Work' asFileReference
]

{ #category : 'initialization' }
Portfolio >> loadAssetsFrom: folder [
    | rates newAssets |
    rates := self readDatedNumbersFrom: (folder / 'usdzar.csv').
    newAssets := Dictionary new.

    #('BTC' 'ETH') do: [ :assetCode |
        | asset usdPrices |
        asset := PortfolioAssets new.
        asset assetCode: assetCode.
        usdPrices := self readDatedNumbersFrom:
            (folder / ('{1}.csv' format: { assetCode asLowercase })).

        usdPrices keysAndValuesDo: [ :day :usdPrice |
            | rate |
            rate := rates at: day ifAbsent: [
                self error: ('Missing USD/ZAR rate for {1}'
                    format: { day yyyymmdd }) ].
            asset priceOn: day put: usdPrice * rate ].

        newAssets at: assetCode put: asset ].

    assets := newAssets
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

{ #category : 'private' }
Portfolio >> readDatedNumbersFrom: file [
    | numbers |
    numbers := Dictionary new.
    file contents lines do: [ :line |
        | columns day numberText |
        columns := line splitOn: $;.
        day := Date readFrom: columns first pattern: 'yyyy/mm/dd'.
        numberText := (columns second copyWithout: $$) copyWithout: $,.
        numbers at: day put: numberText asNumber ].
    ^ numbers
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
    | btc eth btcHeld ethHeld btcWorthInZar ethWorthInZar lunoBalance |
    (self hasPricesOn: valuationDate) ifFalse: [
        self error: 'Your CSV has no prices for this date.' ].

    btc := assets at: 'BTC'.
    eth := assets at: 'ETH'.

    btcHeld := self cryptoBalanceFor: btc upTo: valuationDate.
    ethHeld := self cryptoBalanceFor: eth upTo: valuationDate.
    btcWorthInZar := btcHeld * (btc priceOn: valuationDate).
    ethWorthInZar := ethHeld * (eth priceOn: valuationDate).
    lunoBalance := self lunoBalanceUpTo: valuationDate.

    ^ Dictionary newFrom: {
        #btcHeld -> btcHeld.
        #ethHeld -> ethHeld.
        #btcWorthInZar -> btcWorthInZar.
        #ethWorthInZar -> ethWorthInZar.
        #lunoBalance -> lunoBalance.
        #totalWorth -> (btcWorthInZar + ethWorthInZar + lunoBalance) }
]
