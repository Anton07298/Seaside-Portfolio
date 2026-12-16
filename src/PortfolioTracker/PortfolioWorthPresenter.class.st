"
Window for creating presenter application
"
Class {
	#name : 'PortfolioWorthPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'portfolio',
		'dateInput',
		'calculateButton',
		'worthOutput',
		'transferDateInput',
		'fromList',
		'toList',
		'amountInput',
		'addTransferButton',
		'transferList',
		'accountPicker',
		'accountTransferList'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'private' }
PortfolioWorthPresenter >> accountAmountColorFor: transfer [
    | amount |
    amount := transfer amountForAccount: accountPicker selectedItem.
    amount > 0 ifTrue: [ ^ Color green ].
    amount < 0 ifTrue: [ ^ Color red lighter ].
    ^ nil
]

{ #category : 'private' }
PortfolioWorthPresenter >> accountAmountTextFor: transfer [
    | amount text |
    amount := transfer amountForAccount: accountPicker selectedItem.
    text := amount abs printShowingDecimalPlaces: 2.
    amount > 0 ifTrue: [ ^ '+R', text ].
    amount < 0 ifTrue: [ ^ '-R', text ].
    ^ 'R', text
]

{ #category : 'actions' }
PortfolioWorthPresenter >> addTransferFromForm [
    | transferDate randAmount transfer |
    transferDate := Date readFrom: transferDateInput text pattern: 'yyyy-mm-dd'.

    randAmount := amountInput text trimBoth asNumber.

    transfer := PortfolioTransfer new.
    transfer
        from: fromList selectedItem
        to: toList selectedItem
        amountInZar: randAmount
        transactionDate: transferDate.
    self saveTransferFromForm: transfer
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> calculateWorth [
    | valuationDate btcHeld ethHeld btcWorthInRand ethWorthInRand lunoBalance totalWorth |
    portfolio ifNil: [ ^ worthOutput text: 'Add a user to start.' ].

    valuationDate := [ Date readFrom: dateInput text pattern: 'yyyy-mm-dd' ]
        on: Error
        do: [ nil ].
    valuationDate ifNil: [ ^ worthOutput text: 'Enter a valuation date as YYYY-MM-DD.' ].
    (portfolio hasPricesOn: valuationDate) ifFalse: [
        ^ worthOutput text: 'Your CSV has no prices for this date.' ].

    btcHeld := portfolio btcBalanceUpTo: valuationDate.
    ethHeld := portfolio ethBalanceUpTo: valuationDate.
    btcWorthInRand := portfolio btcWorthInZarOn: valuationDate.
    ethWorthInRand := portfolio ethWorthInZarOn: valuationDate.
    lunoBalance := portfolio lunoBalanceUpTo: valuationDate.
    totalWorth := lunoBalance + btcWorthInRand + ethWorthInRand.

    worthOutput text:
        'BTC worth: R', (btcWorthInRand printShowingDecimalPlaces: 2),
        ' (', (btcHeld printShowingDecimalPlaces: 8), ' BTC)', String cr,
        'ETH worth: R', (ethWorthInRand printShowingDecimalPlaces: 2),
        ' (', (ethHeld printShowingDecimalPlaces: 8), ' ETH)', String cr,
        'Luno balance: R', (lunoBalance printShowingDecimalPlaces: 2), String cr,
        'Total worth: R', (totalWorth printShowingDecimalPlaces: 2)
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> connectPresenters [
    calculateButton action: [ self calculateWorth ].
    addTransferButton action: [ self addTransferFromForm ].
    accountPicker whenSelectedItemChangedDo: [ self refreshAccountTransfers ]
]

{ #category : 'layout' }
PortfolioWorthPresenter >> defaultLayout [
    | tabs transfersPage accountsPage |
    transfersPage := self instantiate: SpPresenter.
    transfersPage layout: self transfersAndWorthLayout.

    accountsPage := self instantiate: SpPresenter.
    accountsPage layout: (SpBoxLayout newTopToBottom
        spacing: 8;
        add: 'Account' expand: false;
        add: accountPicker expand: false;
        add: accountTransferList;
        yourself).

    tabs := self newNotebook.
    tabs addPage: (SpNotebookPage title: 'Transfers & Worth' provider: [ transfersPage ]).
    tabs addPage: (SpNotebookPage title: 'Accounts' provider: [ accountsPage ]).

    ^ SpBoxLayout newTopToBottom
        add: tabs;
        yourself
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializeAccountsView [
    accountPicker := self newDropList.
    accountPicker items: fromList items.
    accountPicker selectItem: 'STDB'.

    accountTransferList := self newAccountTransferTable
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializePresenters [
    dateInput := self newTextInput.
    dateInput text: '2026-10-02'.

    calculateButton := self newButton.
    calculateButton label: 'Calculate'.

    worthOutput := self newText.
    worthOutput beNotEditable.

    self initializeTransferForm.
    self initializeAccountsView.
    self portfolio: nil
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializeTransferForm [
    | accounts |
    accounts := #('STDB' 'LUNO' 'BTC' 'ETH').

    transferDateInput := self newTextInput.
    transferDateInput text: '2026-10-02'.

    fromList := self newDropList.
    fromList items: accounts.
    fromList selectItem: 'STDB'.

    toList := self newDropList.
    toList items: accounts.
    toList selectItem: 'LUNO'.

    amountInput := self newTextInput.
    addTransferButton := self newButton.
    addTransferButton label: 'Add transfer'.

    transferList := self newTransferTable
]

{ #category : 'private' }
PortfolioWorthPresenter >> newAccountTransferTable [
    | table amountColumn |
    table := self newTable.

    table addColumn: (SpIndexTableColumn title: 'Number').
    table addColumn: (SpStringTableColumn title: 'Date'
        evaluated: [ :transfer | transfer transactionDate yyyymmdd ]).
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

{ #category : 'private' }
PortfolioWorthPresenter >> newTransferTable [
    | table |
    table := self newTable.

    table addColumn: (SpIndexTableColumn title: 'Number').
    table addColumn: (SpStringTableColumn title: 'Date'
        evaluated: [ :transfer | transfer transactionDate yyyymmdd ]).
    table addColumn: (SpStringTableColumn title: 'From'
        evaluated: [ :transfer | transfer fromAccount ]).
    table addColumn: (SpStringTableColumn title: 'TO'
        evaluated: [ :transfer | transfer toAccount ]).
    table addColumn: (SpStringTableColumn title: 'Amount'
        evaluated: [ :transfer |
            'R', (transfer amountInZar printShowingDecimalPlaces: 2) ]).

    table showColumnHeaders.
    ^ table
]

{ #category : 'accessing' }
PortfolioWorthPresenter >> portfolio [
    ^ portfolio
]

{ #category : 'accessing' }
PortfolioWorthPresenter >> portfolio: aPortfolio [
    portfolio := aPortfolio.
    amountInput text: ''.
    addTransferButton enabled: portfolio notNil.
    calculateButton enabled: portfolio notNil.
    self refreshTransferList.
    self calculateWorth
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshAccountTransfers [
    | accountCode |
    accountCode := accountPicker selectedItem.
    (portfolio isNil or: [ accountCode isNil ]) ifTrue: [
        ^ accountTransferList items: #() ].

    accountTransferList items: (portfolio transfersFor: accountCode upTo: Date today)
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshTransferList [
    transferList items: (portfolio ifNil: [ #() ] ifNotNil: [ portfolio transfers ]).
    self refreshAccountTransfers
]

{ #category : 'private' }
PortfolioWorthPresenter >> saveTransferFromForm: transfer [
    | usesCrypto |
    portfolio ifNil: [ ^ self ].

    usesCrypto := (transfer involvesAccount: 'BTC') or: [ transfer involvesAccount: 'ETH' ].
    (usesCrypto and: [ (portfolio hasPricesOn: transfer transactionDate) not ]) ifTrue: [
        ^ self application inform: 'Your CSV has no crypto prices for that transfer date.' ].

    (portfolio addTransfer: transfer) ifFalse: [ ^ self ].

    amountInput text: ''.
    self refreshTransferList.
    self calculateWorth
]

{ #category : 'layout' }
PortfolioWorthPresenter >> transfersAndWorthLayout [
    | transferForm worthPanel |
    transferForm := SpBoxLayout newTopToBottom
        spacing: 6;
        add: 'New transfer' expand: false;
        add: 'Transfer date (YYYY-MM-DD)' expand: false;
        add: transferDateInput expand: false;
        add: 'From' expand: false;
        add: fromList expand: false;
        add: 'To' expand: false;
        add: toList expand: false;
        add: 'Amount in rand' expand: false;
        add: amountInput expand: false;
        add: addTransferButton expand: false;
        add: transferList;
        yourself.

    worthPanel := SpBoxLayout newTopToBottom
        spacing: 8;
        add: 'Valuation date (YYYY-MM-DD)' expand: false;
        add: dateInput expand: false;
        add: calculateButton expand: false;
        add: worthOutput;
        yourself.

    ^ SpBoxLayout newLeftToRight
        spacing: 20;
        add: transferForm;
        add: worthPanel;
        yourself
]
