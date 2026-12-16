"
Save all transactions
"
Class {
	#name : 'Portfolio',
	#superclass : 'Object',
	#instVars : [
		'transfers',
		'btcPrices',
		'ethPrices'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'adding' }
Portfolio >> addTransfer: aTransfer [
    | transferDate missingCryptoPrice |
    aTransfer amountInZar <= 0 ifTrue: [ ^ false ].
    aTransfer isDirectCryptoToBank ifTrue: [ ^ false ].

    transferDate := aTransfer transactionDate.
    missingCryptoPrice := { 'BTC' -> btcPrices. 'ETH' -> ethPrices }
        anySatisfy: [ :asset |
            (aTransfer involvesAccount: asset key) and: [
                (asset value includesKey: transferDate) not ] ].

    			missingCryptoPrice ifTrue: [ ^ false ].

    transfers add: aTransfer.
    ^ true
]

{ #category : 'private' }
Portfolio >> cryptoBalanceFor: accountCode prices: prices upTo: cutoffDate [
    | total |
    total := 0.
    (self transfersFor: accountCode upTo: cutoffDate) do: [ :transfer |
        | price |
        price := prices at: transfer transactionDate ifAbsent: [
            self error: 'Missing ', accountCode, ' price for ',
                transfer transactionDate yyyymmdd ].
        total := total + ((transfer amountInZarForAccount: accountCode) / price asFloat) ].
    ^ total
]

{ #category : 'testing' }
Portfolio >> hasPricesOn: aDate [
    ^ (btcPrices includesKey: aDate) and: [ ethPrices includesKey: aDate ]
]

{ #category : 'initialization' }
Portfolio >> initialize [
    | priceFile |
    super initialize.
    transfers := OrderedCollection new.

    priceFile := 'C:/Users/buddy/OneDrive/Desktop/Vacation Work/Portfolio_Transactions_Tracker.csv' asFileReference.
    self loadPricesFrom: priceFile
]

{ #category : 'initialization' }
Portfolio >> loadPricesFrom: file [
    | rows headerColumns exchangeRateText randPerDollar |
    rows := file contents lines.

    headerColumns := rows first splitOn: $;.
    exchangeRateText := (headerColumns at: 11) copyWithout: $R.
    randPerDollar := (exchangeRateText copyReplaceAll: ',' with: '.') asNumber.

    btcPrices := Dictionary new.
    ethPrices := Dictionary new.

    (rows allButFirst: 2) do: [ :line |
        | columns btcDate ethDate btcPriceInUsd ethPriceInUsd |
        columns := line splitOn: $;.
        btcDate := Date readFrom: columns first pattern: 'yyyy/mm/dd'.
        ethDate := Date readFrom: (columns at: 6) pattern: 'yyyy/mm/dd'.

	     btcPriceInUsd := (((columns at: 2) copyWithout: $$) copyWithout: $,) asNumber.
		  ethPriceInUsd := (((columns at: 7) copyWithout: $$) copyWithout: $,) asNumber.

				btcPrices at: btcDate put: btcPriceInUsd * randPerDollar.
				ethPrices at: ethDate put: ethPriceInUsd * randPerDollar. ]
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
        transfer transactionDate <= cutoffDate ]
]

{ #category : 'calculating' }
Portfolio >> valuationOn: valuationDate [
    | btcHeld ethHeld btcWorthInZar ethWorthInZar lunoBalance |
    (self hasPricesOn: valuationDate) ifFalse: [
        self error: 'Your CSV has no prices for this date.' ].

    btcHeld := self cryptoBalanceFor: 'BTC' prices: btcPrices upTo: valuationDate.
    ethHeld := self cryptoBalanceFor: 'ETH' prices: ethPrices upTo: valuationDate.
    btcWorthInZar := btcHeld * (btcPrices at: valuationDate).
    ethWorthInZar := ethHeld * (ethPrices at: valuationDate).
    lunoBalance := self lunoBalanceUpTo: valuationDate.

    ^ Dictionary newFrom: {

		#btcWorthInZar -> btcWorthInZar.
		#ethWorthInZar -> ethWorthInZar.
        #btcHeld -> btcHeld.
        #ethHeld -> ethHeld.
        #lunoBalance -> lunoBalance.
		  #totalWorth -> (btcWorthInZar + ethWorthInZar + lunoBalance).}
]
