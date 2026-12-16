"
Presenter for accounts tab
"
Class {
	#name : 'PortfolioAccountsPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'portfolio',
		'accountPicker',
		'accountTransferTable'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'private' }
PortfolioAccountsPresenter >> accountAmountColorFor: transfer [
    | amount |
    amount := transfer amountInZarForAccount: accountPicker selectedItem.
    amount > 0 ifTrue: [ ^ Color green ].
    amount < 0 ifTrue: [ ^ Color red lighter ].
    ^ nil
]

{ #category : 'private' }
PortfolioAccountsPresenter >> accountAmountTextFor: transfer [
    | amount text |
    amount := transfer amountInZarForAccount: accountPicker selectedItem.
    text := amount abs printShowingDecimalPlaces: 2.
    amount > 0 ifTrue: [ ^ '+R', text ].
    amount < 0 ifTrue: [ ^ '-R', text ].
    ^ 'R', text
]

{ #category : 'initialization' }
PortfolioAccountsPresenter >> connectPresenters [
    accountPicker whenSelectedItemChangedDo: [ self refreshTransfers ]
]

{ #category : 'layout' }
PortfolioAccountsPresenter >> defaultLayout [
    ^ SpBoxLayout newTopToBottom
        spacing: 8;
        add: 'Account' expand: false;
        add: accountPicker expand: false;
        add: accountTransferTable;
        yourself
]

{ #category : 'initialization' }
PortfolioAccountsPresenter >> initializePresenters [
    accountPicker := self newDropList.
    accountPicker items: Portfolio accountCodes.
    accountPicker selectItem: 'STDB'.
    accountTransferTable := self newAccountTransferTable
]

{ #category : 'private' }
PortfolioAccountsPresenter >> newAccountTransferTable [
    | table amountColumn |
    table := self newTable.

    table addColumn: (SpIndexTableColumn title: 'Number').
    table addColumn: (SpStringTableColumn title: 'Date'
        evaluated: [ :transfer | transfer transferDate yyyymmdd ]).
    table addColumn: (SpStringTableColumn title: 'Description'
        evaluated: [ :transfer |
            transfer descriptionForAccount: accountPicker selectedItem ]).

    amountColumn := SpStringTableColumn title: 'Amount'
        evaluated: [ :transfer | self accountAmountTextFor: transfer ].
    amountColumn displayColor: [ :transfer | self accountAmountColorFor: transfer ].
    table addColumn: amountColumn.

    table showColumnHeaders.
    ^ table
]

{ #category : 'accessing' }
PortfolioAccountsPresenter >> portfolio: aPortfolio [
    portfolio := aPortfolio.
    self refreshTransfers
]

{ #category : 'updating' }
PortfolioAccountsPresenter >> refreshTransfers [
    | accountCode |
    accountCode := accountPicker selectedItem.
    (portfolio isNil or: [ accountCode isNil ]) ifTrue: [
        ^ accountTransferTable items: #() ].

    accountTransferTable items: (portfolio transfersFor: accountCode upTo: Date today)
]
