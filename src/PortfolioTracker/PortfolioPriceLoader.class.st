"
Loadprices for the respective assets
"
Class {
	#name : 'PortfolioPriceLoader',
	#superclass : 'Object',
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'loading' }
PortfolioPriceLoader class >> loadAssetsFrom: folder assetCodes: assetCodes [
    | rates assets |
    rates := self readDatedNumbersFrom: (folder / 'usdzar.csv').
    assets := Dictionary new.

    assetCodes do: [ :assetCode |
        | asset csvName usdPrices |
        asset := PortfolioAssets new.
        asset assetCode: assetCode.
        csvName := '{1}.csv' format: { assetCode asLowercase }.
        usdPrices := self readDatedNumbersFrom: (folder / csvName).

        usdPrices keysAndValuesDo: [ :day :usdPrice |
            | rate |
            rate := rates at: day ifAbsent: [
                self error: ('Missing USD/ZAR rate for {1}'
                    format: { day yyyymmdd }) ].
            asset priceOn: day put: usdPrice * rate ].

        assets at: assetCode put: asset ].

    ^ assets
]

{ #category : 'private' }
PortfolioPriceLoader class >> readDatedNumbersFrom: file [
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
