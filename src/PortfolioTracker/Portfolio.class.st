"
Save all transactions
"
Class {
	#name : 'Portfolio',
	#superclass : 'Object',
	#instVars : [
		'transactions',
		'btcPrices',
		'ethPrices'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'adding' }
Portfolio >> addTransfer: aTransfer [
	 aTransfer amountInZar <= 0 ifTrue: [ ^ false ].
    aTransfer isDirectCryptoToBank ifTrue: [ ^ false ].
    transactions add: aTransfer.
    ^ true
]

{ #category : 'calculating' }
Portfolio >> btcBalanceUpTo: cutoffDate [
    | btcTransfers totalBtc randPriceOnTransferDate signedRandAmount |
    btcTransfers := self transfersFor: 'BTC' upTo: cutoffDate.

    totalBtc := 0.
    btcTransfers do: [ :transfer |
        randPriceOnTransferDate := btcPrices at: transfer transactionDate.
        signedRandAmount := transfer amountForAccount: 'BTC'.
        totalBtc := totalBtc + (signedRandAmount / randPriceOnTransferDate asFloat) ].

    ^ totalBtc
]

{ #category : 'calculating' }
Portfolio >> btcWorthInZarOn: valuationDate [
    | balance price |
    balance := self btcBalanceUpTo: valuationDate.
    price := btcPrices at: valuationDate.
    ^ balance * price
]

{ #category : 'calculating' }
Portfolio >> ethBalanceUpTo: cutoffDate [
    | ethTransfers totalEth randPriceOnTransferDate signedRandAmount |
    ethTransfers := self transfersFor: 'ETH' upTo: cutoffDate.

    totalEth := 0.
    ethTransfers do: [ :transfer |
        randPriceOnTransferDate := ethPrices at: transfer transactionDate.
        signedRandAmount := transfer amountForAccount: 'ETH'.
        totalEth := totalEth + (signedRandAmount / randPriceOnTransferDate asFloat) ].

    ^ totalEth
]

{ #category : 'calculating' }
Portfolio >> ethWorthInZarOn: valuationDate [
    | balance price |
    balance := self ethBalanceUpTo: valuationDate.
    price := ethPrices at: valuationDate.
    ^ balance * price
]

{ #category : 'testing' }
Portfolio >> hasPricesOn: aDate [
    ^ (btcPrices includesKey: aDate) and: [ ethPrices includesKey: aDate ]
]

{ #category : 'initialization' }
Portfolio >> initialize [
    | priceFile |
    super initialize.
    transactions := OrderedCollection new.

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
        total := total + (transfer amountForAccount: 'LUNO') ].

    ^ total
]

{ #category : 'accessing' }
Portfolio >> transfers [
    ^ transactions copy
]

{ #category : 'accessing' }
Portfolio >> transfersFor: accountCode upTo: cutoffDate [
    | accountTransfers |
    accountTransfers := transactions select: [ :transfer |
        transfer involvesAccount: accountCode ].

    ^ accountTransfers select: [ :transfer |
        transfer transactionDate <= cutoffDate ]
]
