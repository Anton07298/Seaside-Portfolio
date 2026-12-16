"
Window for creating presenter application
"
Class {
	#name : 'PortfolioWorthPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'portfolio',
		'valuationDateInput',
		'calculateButton',
		'worthOutput',
		'transferDateInput',
		'fromAccountPicker',
		'toAccountPicker',
		'amountInput',
		'addTransferButton',
		'transferTable',
		'accountPicker',
		'accountTransferTable'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'private' }
PortfolioWorthPresenter >> accountAmountColorFor: transfer [
    | amount |
    amount := transfer amountInZarForAccount: accountPicker selectedItem.
    amount > 0 ifTrue: [ ^ Color green ].
    amount < 0 ifTrue: [ ^ Color red lighter ].
    ^ nil
]

{ #category : 'private' }
PortfolioWorthPresenter >> accountAmountTextFor: transfer [
    | amount text |
    amount := transfer amountInZarForAccount: accountPicker selectedItem.
    text := amount abs printShowingDecimalPlaces: 2.
    amount > 0 ifTrue: [ ^ '+R', text ].
    amount < 0 ifTrue: [ ^ '-R', text ].
    ^ 'R', text
]

{ #category : 'actions' }
PortfolioWorthPresenter >> addTransferFromForm [
    | transferDate amountInZar transfer amountStream|
    transferDate := [
    Date readFrom: transferDateInput text pattern: 'yyyy-mm-dd' ]
    on: DateError
    do: [ nil ].

		transferDate ifNil: [
    	^ self application inform: 'Enter a valid transfer date like 2026-10-02.' ].

    amountStream := amountInput text trimBoth readStream.
	 amountInZar := Number readFrom: amountStream ifFail: [ nil ].
	 (amountInZar isNil or: [ amountStream atEnd not ]) ifTrue: [
    ^ self application inform: 'Enter a rand amount like 500 or 500.50.' ].

    transfer := PortfolioTransfer new.
    transfer
        from: fromAccountPicker selectedItem
        to: toAccountPicker selectedItem
        amountInZar: amountInZar
        transactionDate: transferDate.
    self saveTransferFromForm: transfer
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> calculateWorth [
    | valuationDate btcHeld ethHeld btcWorthInZar ethWorthInZar lunoBalance totalWorth valuation|
    portfolio ifNil: [ ^ worthOutput text: 'Add a user to start.' ].

    valuationDate := [ Date readFrom: valuationDateInput text pattern: 'yyyy-mm-dd' ]
        on: Error
        do: [ nil ].
    valuationDate ifNil: [ ^ worthOutput text: 'Enter a valuation date as YYYY-MM-DD.' ].
valuation := [ portfolio valuationOn: valuationDate ]
    on: Error
    do: [ :error | ^ worthOutput text: error messageText ].

btcHeld := valuation at: #btcHeld.
ethHeld := valuation at: #ethHeld.
btcWorthInZar := valuation at: #btcWorthInZar.
ethWorthInZar := valuation at: #ethWorthInZar.
lunoBalance := valuation at: #lunoBalance.
totalWorth := valuation at: #totalWorth.
    worthOutput text:
        'BTC worth: R', (btcWorthInZar printShowingDecimalPlaces: 2),
        ' (', (btcHeld printShowingDecimalPlaces: 8), ' BTC)', String cr,
        'ETH worth: R', (ethWorthInZar printShowingDecimalPlaces: 2),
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
        add: accountTransferTable;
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
    accountPicker items: fromAccountPicker items.
    accountPicker selectItem: 'STDB'.

    accountTransferTable := self newAccountTransferTable
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializePresenters [
    valuationDateInput := self newTextInput.
    valuationDateInput text: '2026-10-02'.

    calculateButton := self newButton.
    calculateButton label: 'Calculate'.

    worthOutput := self newText.
    worthOutput beNotEditable.

    self initializeTransferForm.
    self initializeAccountsView.
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializeTransferForm [
    | accounts |
    accounts := #('STDB' 'LUNO' 'BTC' 'ETH').

    transferDateInput := self newTextInput.
    transferDateInput text: '2026-10-02'.

    fromAccountPicker := self newDropList.
    fromAccountPicker  items: accounts.
    fromAccountPicker  selectItem: 'STDB'.

    toAccountPicker := self newDropList.
    toAccountPicker items: accounts.
    toAccountPicker selectItem: 'LUNO'.

    amountInput := self newTextInput.
    addTransferButton := self newButton.
    addTransferButton label: 'Add transfer'.

    transferTable := self newTransferTable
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
PortfolioWorthPresenter >> portfolio: aPortfolio [
    portfolio := aPortfolio.
    amountInput text: ''.
    addTransferButton enabled: portfolio notNil.
    calculateButton enabled: portfolio notNil.
    self refreshTransferTable.
    self calculateWorth
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshAccountTransfers [
    | accountCode |
    accountCode := accountPicker selectedItem.
    (portfolio isNil or: [ accountCode isNil ]) ifTrue: [
        ^ accountTransferTable items: #() ].

    accountTransferTable items: (portfolio transfersFor: accountCode upTo: Date today)
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshTransferTable [
    transferTable items: (portfolio ifNil: [ #() ] ifNotNil: [ portfolio transfers ]).
    self refreshAccountTransfers
]

{ #category : 'private' }
PortfolioWorthPresenter >> saveTransferFromForm: transfer [
    portfolio ifNil: [ ^ self ].

    (portfolio addTransfer: transfer) ifFalse: [
        ^ self application inform:
            'Transfer rejected. Check the amount, accounts and CSV price for that date.' ].

    amountInput text: ''.
    self refreshTransferTable.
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
        add: fromAccountPicker expand: false;
        add: 'To' expand: false;
        add: toAccountPicker expand: false;
        add: 'Amount in rand' expand: false;
        add: amountInput expand: false;
        add: addTransferButton expand: false;
        add: transferTable;
        yourself.

    worthPanel := SpBoxLayout newTopToBottom
        spacing: 8;
        add: 'Valuation date (YYYY-MM-DD)' expand: false;
        add: valuationDateInput expand: false;
        add: calculateButton expand: false;
        add: worthOutput;
        yourself.

    ^ SpBoxLayout newLeftToRight
        spacing: 20;
        add: transferForm;
        add: worthPanel;
        yourself
]
