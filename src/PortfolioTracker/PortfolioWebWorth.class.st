"
Handles the portfolio worth features
"
Class {
	#name : 'PortfolioWebWorth',
	#superclass : 'WAComponent',
	#instVars : [
		'portfolio',
		'valuationDateText',
		'transferForm'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'hooks' }
PortfolioWebWorth >> children [
    ^ Array with: transferForm
]

{ #category : 'initialization' }
PortfolioWebWorth >> initialize [
    super initialize.

    valuationDateText := Date today yyyymmdd.
    transferForm := PortfolioWebTransferForm new
]

{ #category : 'accessing' }
PortfolioWebWorth >> portfolio: aPortfolio [
    portfolio := aPortfolio.
    transferForm portfolio: aPortfolio
]

{ #category : 'actions' }
PortfolioWebWorth >> refreshPrices [
    portfolio ifNotNil: [ portfolio resetAssets ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderAssetResults: aValuation on: html [
    aValuation assetResultsDo: [ :assetCode :unitsHeld :worthInZar |
        html paragraph: ('{1} {2} worth R{3}' format: {
            unitsHeld printShowingDecimalPlaces: 8.
            assetCode.
            worthInZar printShowingDecimalPlaces: 2 }) ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderContentOn: html [
    html heading level2; with: 'Portfolio Worth'.

   portfolio ifNil: [
    ^ html paragraph: 'Please select a user from the header or add one on the Home page.' ].

    html div
        class: 'worth-layout';
        with: [
            html div: [ html render: transferForm ].

            html div: [
                html heading level3; with: 'Portfolio valuation'.
                self renderValuationDateFormOn: html.
                self renderWorthOn: html ].

            html div
                class: 'transfer-history';
                with: [ self renderTransferHistoryOn: html ] ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderPriceFallbacks: aValuation on: html [
    aValuation priceFallbacksDo: [ :assetCode :priceDate |
        html paragraph: ('{1} valued using the price from {2}.' format: {
            assetCode.
            priceDate yyyymmdd }) ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderTransferHistoryOn: html [
    | transfers |

    html heading level3; with: 'Transfer history'.

    transfers := portfolio transfers.
    transfers ifEmpty: [
        ^ html paragraph: 'No transfers yet.' ].

    html table: [
        self renderTransferTableHeaderOn: html.

        transfers withIndexDo: [ :transfer :index |
            self renderTransferRow: transfer index: index on: html ] ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderTransferRow: aTransfer index: anIndex on: html [

    html tableRow: [
        html tableData: anIndex asString.
        html tableData: aTransfer transferDate yyyymmdd.
        html tableData: aTransfer fromAccount.
        html tableData: aTransfer toAccount.
        html tableData: ('R', (aTransfer amountInZar printShowingDecimalPlaces: 2)) ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderTransferTableHeaderOn: html [

    html tableRow: [
        html tableHeading: 'Number'.
        html tableHeading: 'Date'.
        html tableHeading: 'From'.
        html tableHeading: 'To'.
        html tableHeading: 'Amount' ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderValuationDateFormOn: html [
    | valuationDateInputId |

    valuationDateInputId := html nextId.

    html form: [
        html label
            for: valuationDateInputId;
            with: 'Valuation date '.

        html dateInput5
            id: valuationDateInputId;
            value: valuationDateText;
            required;
            callback: [ :dateText | valuationDateText := dateText ].

        html space.

        html submitButton: 'Calculate' ]
]

{ #category : 'rendering' }
PortfolioWebWorth >> renderWorthOn: html [
    | valuation |

    valuation := [ self valuationForSelectedDate ]
        on: FileDoesNotExistException
        do: [ :error |
            ^ html paragraph: ('The required price file {1} could not be found.'
                format: { error fileName asFileReference basename }) ].

    valuation ifNil: [
        ^ html paragraph: 'Please select a valid valuation date.' ].

    html heading
        level3;
        with: ('Total worth R', (valuation totalWorth printShowingDecimalPlaces: 2)).

    html paragraph: ('LUNO balance R',
        (valuation lunoBalance printShowingDecimalPlaces: 2)).

    self renderAssetResults: valuation on: html.
    self renderPriceFallbacks: valuation on: html
]

{ #category : 'calculating' }
PortfolioWebWorth >> valuationForSelectedDate [
    | valuationDate |

    portfolio ifNil: [ ^ nil ].

    valuationDate := Date fromPortfolioText: valuationDateText.
    valuationDate ifNil: [ ^ nil ].

    ^ portfolio valuationOn: valuationDate
]
