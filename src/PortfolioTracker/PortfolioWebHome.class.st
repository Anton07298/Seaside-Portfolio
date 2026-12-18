Class {
	#name : 'PortfolioWebHome',
	#superclass : 'WAComponent',
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'testing' }
PortfolioWebHome class >> canBeRoot [
    ^ true
]

{ #category : 'rendering' }
PortfolioWebHome >> renderContentOn: html [
    | date portfolio transfer valuation |

    date := Date readFrom: '2026-10-01' pattern: 'yyyy-mm-dd'.
    portfolio := Portfolio new.
    transfer := PortfolioTransfer
        from: 'STDB'
        to: 'LUNO'
        amountInZar: 100
        transferDate: date.

    (portfolio addTransfer: transfer)
        ifFalse: [ self error: 'Demo transfer rejected' ].

    valuation := portfolio valuationOn: date.
    html heading: 'Portfolio Tracker'.
    html paragraph: ('Total worth: R',
        (valuation totalWorth printShowingDecimalPlaces: 2))
]
