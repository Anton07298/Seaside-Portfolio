"
Page for seprate accounts and trabnsactions in each for respecrive users
"
Class {
	#name : 'PortfolioWebAccounts',
	#superclass : 'WAComponent',
	#instVars : [
		'portfolio',
		'selectedAccountCode'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'private' }
PortfolioWebAccounts >> accountAmountClassFor: aTransfer [
    | amount |

    amount := aTransfer amountInZarForAccount: selectedAccountCode.

    amount > 0 ifTrue: [ ^ 'amount-incoming' ].
    amount < 0 ifTrue: [ ^ 'amount-outgoing' ].

    ^ 'amount-neutral'
]

{ #category : 'private' }
PortfolioWebAccounts >> accountAmountTextFor: aTransfer [
    | amount text |

    amount := aTransfer amountInZarForAccount: selectedAccountCode.
    text := amount abs printShowingDecimalPlaces: 2.

    amount > 0 ifTrue: [ ^ '+R', text ].
    amount < 0 ifTrue: [ ^ '-R', text ].

    ^ 'R', text
]

{ #category : 'initialization' }
PortfolioWebAccounts >> initialize [
    super initialize.

    selectedAccountCode := 'STDB'
]

{ #category : 'accessing' }
PortfolioWebAccounts >> portfolio: aPortfolio [
    portfolio := aPortfolio
]

{ #category : 'rendering' }
PortfolioWebAccounts >> renderAccountPickerOn: html [
    | pickerId |

    pickerId := html nextId.

    html form: [
        html label
            for: pickerId;
            with: 'Account '.

        html select
            id: pickerId;
            list: Portfolio accountCodes;
            selected: selectedAccountCode;
            onChange: 'this.form.requestSubmit()';
            callback: [ :accountCode | selectedAccountCode := accountCode ] ]
]

{ #category : 'rendering' }
PortfolioWebAccounts >> renderAccountRow: aTransfer index: anIndex on: html [

    html tableRow: [
        html tableData: anIndex asString.
        html tableData: aTransfer transferDate yyyymmdd.
        html tableData: (aTransfer descriptionForAccount: selectedAccountCode).

        html tableData
            class: (self accountAmountClassFor: aTransfer);
            with: (self accountAmountTextFor: aTransfer) ]
]

{ #category : 'rendering' }
PortfolioWebAccounts >> renderAccountTableHeaderOn: html [

    html tableRow: [
        html tableHeading: 'Number'.
        html tableHeading: 'Date'.
        html tableHeading: 'Description'.
        html tableHeading: 'Amount' ]
]

{ #category : 'rendering' }
PortfolioWebAccounts >> renderAccountTransfersOn: html [
    | transfers |

    transfers := self selectedAccountTransfers.
    transfers ifEmpty: [
        ^ html paragraph: 'No transfers for this account.' ].

    html table: [
        self renderAccountTableHeaderOn: html.

        transfers withIndexDo: [ :transfer :index |
            self renderAccountRow: transfer index: index on: html ] ]
]

{ #category : 'rendering' }
PortfolioWebAccounts >> renderContentOn: html [
    html heading level2; with: 'Portfolio Accounts'.

    portfolio ifNil: [
        ^ html paragraph: 'Please add or select a user on the Home page.' ].

    html div
        class: 'accounts-layout';
        with: [
            self renderAccountPickerOn: html.
            self renderAccountTransfersOn: html ]
]

{ #category : 'accessing' }
PortfolioWebAccounts >> selectedAccountTransfers [
    (portfolio isNil or: [ selectedAccountCode isNil ])
        ifTrue: [ ^ #() ].

    ^ portfolio transfersFor: selectedAccountCode upTo: Date today
]
