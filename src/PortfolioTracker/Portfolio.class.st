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
    aTransfer isDirectCryptoToBank ifTrue: [ ^ false ].
    transactions add: aTransfer.
    ^ true
]

{ #category : 'calculating' }
Portfolio >> btcBalanceUpTo: cutoffDate [
    | btcTransfers total priceInZar |
    btcTransfers := self transfersFor: 'BTC' upTo: cutoffDate.

    total := 0.
    btcTransfers do: [ :transfer |
        priceInZar := btcPrices at: transfer transactionDate.
        total := total + (transfer btcMovementAtPrice: priceInZar) ].

    ^ total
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
    | ethTransfers total priceInZar |
    ethTransfers := self transfersFor: 'ETH' upTo: cutoffDate.

    total := 0.
    ethTransfers do: [ :transfer |
        priceInZar := ethPrices at: transfer transactionDate.
        total := total + (transfer ethMovementAtPrice: priceInZar) ].

    ^ total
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
    | rows header rateText usdToZar |
    rows := file contents lines.

    header := rows first splitOn: $;.
    rateText := (header at: 11) copyWithout: $R.
    usdToZar := (rateText copyReplaceAll: ',' with: '.') asNumber.

    btcPrices := Dictionary new.
    ethPrices := Dictionary new.

    (rows allButFirst: 2) do: [ :line |
        | columns btcDate ethDate btcText ethText |
        columns := line splitOn: $;.
		  btcDate := Date readFrom: columns first pattern: 'yyyy/mm/dd'.
        ethDate := Date readFrom: (columns at: 6) pattern: 'yyyy/mm/dd'.

        btcText := ((columns at: 2) copyWithout: $$) copyWithout: $,.
        ethText := ((columns at: 7) copyWithout: $$) copyWithout: $,.
        btcPrices at: btcDate put: btcText asNumber * usdToZar.
        ethPrices at: ethDate put: ethText asNumber * usdToZar ]
]

{ #category : 'calculating' }
Portfolio >> lunoBalanceUpTo: valuationDate [
    ^ self netMovementFor: 'LUNO' upTo: valuationDate
]

{ #category : 'calculating' }
Portfolio >> netMovementFor: accountCode upTo: cutoffDate [
    | accountTransfers allMovements matchingMovements total |
    accountTransfers := self transfersFor: accountCode upTo: cutoffDate.

    allMovements := OrderedCollection new.
    accountTransfers do: [ :transfer |
        allMovements addAll: transfer movements ].

    matchingMovements := allMovements select: [ :movement |
        movement key = accountCode ].

    total := 0.
    matchingMovements do: [ :movement |
        total := total + movement value ].
    ^ total
]

{ #category : 'calculating' }
Portfolio >> totalWorthInZarOn: valuationDate [
    | lunoBalance btcWorth ethWorth |
    lunoBalance := self lunoBalanceUpTo: valuationDate.
    btcWorth := self btcWorthInZarOn: valuationDate.
    ethWorth := self ethWorthInZarOn: valuationDate.
    ^ lunoBalance + btcWorth + ethWorth
]

{ #category : 'calculating' }
Portfolio >> transferCountUpTo: cutoffDate [
    | matchingTransfers |
    matchingTransfers := transactions select: [ :transfer |
        transfer transactionDate <= cutoffDate ].
    ^ matchingTransfers size
]

{ #category : 'accessing' }
Portfolio >> transfers [
    ^ transactions copy
]

{ #category : 'accessing' }
Portfolio >> transfersFor: accountCode [
    ^ transactions select: [ :transfer |
        transfer involvesAccount: accountCode ]
]

{ #category : 'accessing' }
Portfolio >> transfersFor: accountCode upTo: cutoffDate [
    | accountTransfers |
    accountTransfers := self transfersFor: accountCode.
    ^ accountTransfers select: [ :transfer |
        transfer transactionDate <= cutoffDate ]
]
