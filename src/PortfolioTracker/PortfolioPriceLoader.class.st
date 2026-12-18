"
Loadprices for the respective assets
"
Class {
	#name : 'PortfolioPriceLoader',
	#superclass : 'Object',
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'private' }
PortfolioPriceLoader class >> loadAsset: assetCode from: folder exchangeRates: exchangeRates [
    | asset fileName usdPrices |

    asset := PortfolioAsset code: assetCode.
    fileName := '{1}.csv' format: { assetCode asLowercase }.
    usdPrices := self readDatedNumbersFrom: (folder / fileName).

    usdPrices keysAndValuesDo: [ :date :usdPrice |
        exchangeRates at: date ifPresent: [ :rate |
            asset priceOn: date put: usdPrice * rate ] ].

    ^ asset
]

{ #category : 'loading' }
PortfolioPriceLoader class >> loadAssetsFor: assetCodes [
    ^ self
        loadAssetsFrom: FileLocator imageDirectory
        assetCodes: assetCodes
]

{ #category : 'loading' }
PortfolioPriceLoader class >> loadAssetsFrom: folder assetCodes: assetCodes [
    | exchangeRates assetsByCode |

    exchangeRates := self readDatedNumbersFrom: (folder / 'usdzar.csv').
    assetsByCode := Dictionary new.

    assetCodes do: [ :assetCode |
        | asset |
        asset := self
            loadAsset: assetCode
            from: folder
            exchangeRates: exchangeRates.

        assetsByCode at: assetCode put: asset ].

    ^ assetsByCode
]

{ #category : 'private' }
PortfolioPriceLoader class >> numberFromText: aString [
    | text groups parts |

    text := aString trimBoth.
    (text beginsWith: '$') ifTrue: [
        text := text allButFirst trimBoth ].

    parts := text splitOn: '.'.
    (parts size between: 1 and: 2) ifFalse: [
        self error: 'Invalid number' ].

    groups := parts first splitOn: ','.
    self validateThousandsGrouping: groups.

    parts at: 1 put: (groups joinUsing: '').
    parts do: [ :part |
        (part isNotEmpty and: [ part allSatisfy: #isDigit ]) ifFalse: [
            self error: 'Invalid number' ] ].

    ^ ((parts joinUsing: '.') , 's') asNumber asFraction
]

{ #category : 'private' }
PortfolioPriceLoader class >> readDatedNumbersFrom: file [
    | numbersByDate |

    numbersByDate := Dictionary new.

    file contents lines withIndexDo: [ :line :lineNumber |
        line trimBoth ifNotEmpty: [ :text |
            | columns date number |

            columns := (text splitOn: $;) collect: #trimBoth.

            (columns size ~= 2 or: [ columns includes: '' ]) ifTrue: [
                self error: ('Expected a date and a number in {1} on line {2}.'
                    format: { file basename. lineNumber }) ].

            date := Date readFrom: columns first pattern: 'yyyy/mm/dd'.
            number := self numberFromText: columns second.

            numbersByDate at: date put: number ] ].

    ^ numbersByDate
]

{ #category : 'private' }
PortfolioPriceLoader class >> validateThousandsGrouping: groups [
    groups size <= 1 ifTrue: [ ^ self ].

    (groups first size between: 1 and: 3) ifFalse: [
        self error: 'Invalid thousands separator' ].

    groups allButFirst do: [ :group |
        group size = 3 ifFalse: [
            self error: 'Invalid thousands separator' ] ]
]
