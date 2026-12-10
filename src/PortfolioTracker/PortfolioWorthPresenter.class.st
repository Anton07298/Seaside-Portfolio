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
		'btcLabel',
		'ethLabel',
		'totalLabel',
		'transferDateInput',
		'fromList',
		'toList',
		'amountInput',
		'addTransferButton',
		'transferList',
		'lunoLabel',
		'transferCountLabel',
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
    transferDate := self transferDateFromForm.

    randAmount := self transferAmountFromForm.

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
    | valuationDate btcAmount ethAmount btcWorth ethWorth totalWorth |
    valuationDate := [ Date readFrom: dateInput text pattern: 'yyyy-mm-dd' ]
        on: Error do: [ :error | nil ].
    valuationDate ifNil: [
        ^ self application inform: 'Enter a date like 2026-10-02.' ].

    transferCountLabel label: 'Transfers through date: ',
        (portfolio transferCountUpTo: valuationDate) asString.

    (portfolio hasPricesOn: valuationDate) ifFalse: [
        ^ self application inform: 'Your CSV has no prices for this date.' ].

    btcAmount := portfolio btcBalanceUpTo: valuationDate.
    ethAmount := portfolio ethBalanceUpTo: valuationDate.
    btcWorth := portfolio btcWorthInZarOn: valuationDate.
    ethWorth := portfolio ethWorthInZarOn: valuationDate.
    totalWorth := portfolio totalWorthInZarOn: valuationDate.

    btcLabel label: 'BTC worth: R', (btcWorth printShowingDecimalPlaces: 2),
        ' (', (btcAmount printShowingDecimalPlaces: 8), ' BTC)'.
    ethLabel label: 'ETH worth: R', (ethWorth printShowingDecimalPlaces: 2),
        ' (', (ethAmount printShowingDecimalPlaces: 8), ' ETH)'.
    lunoLabel label: 'Luno balance: R',
        ((portfolio lunoBalanceUpTo: valuationDate) printShowingDecimalPlaces: 2).
    totalLabel label: 'Total worth: R', (totalWorth printShowingDecimalPlaces: 2)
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

    btcLabel := self newLabel.
    btcLabel label: 'BTC worth'.

    ethLabel := self newLabel.
    ethLabel label: 'ETH worth'.

    lunoLabel := self newLabel.
    lunoLabel label: 'Luno balance'.

    totalLabel := self newLabel.
    totalLabel label: 'Total worth'.

    transferCountLabel := self newLabel.
    self initializeTransferForm.
    self initializeAccountsView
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

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializeWindow: aWindow [
    super initializeWindow: aWindow.
    aWindow title: 'Portfolio Worth'.
    aWindow initialExtent: 760 @ 500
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
    self refreshTransferList
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshAccountTransfers [
    | accountCode |
    portfolio ifNil: [ ^ self ].
    accountCode := accountPicker selectedItem.
    accountCode ifNil: [ ^ accountTransferList items: #() ].
    accountTransferList items: (portfolio transfersFor: accountCode)
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshTransferList [
    transferList items: portfolio transfers.
    self refreshAccountTransfers
]

{ #category : 'private' }
PortfolioWorthPresenter >> saveTransferFromForm: transfer [
    | usesCrypto |
    transfer amountInZar <= 0 ifTrue: [ ^ self ].

    usesCrypto := (transfer involvesAccount: 'BTC') or: [ transfer involvesAccount: 'ETH' ].
    (usesCrypto and: [ (portfolio hasPricesOn: transfer transactionDate) not ]) ifTrue: [
        ^ self application inform: 'Your CSV has no crypto prices for that transfer date.' ].

    (portfolio addTransfer: transfer) ifFalse: [ ^ self ].

    amountInput text: ''.
    self refreshTransferList.
    self calculateWorth
]

{ #category : 'private' }
PortfolioWorthPresenter >> transferAmountFromForm [
    | amountStream randAmount |
    amountStream := amountInput text trimBoth readStream.
    randAmount := Number readFrom: amountStream ifFail: [ 0 ].
    ^ randAmount
]

{ #category : 'private' }
PortfolioWorthPresenter >> transferDateFromForm [
    ^ Date readFrom: transferDateInput text pattern: 'yyyy-mm-dd'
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
        add: btcLabel expand: false;
        add: ethLabel expand: false;
        add: lunoLabel expand: false;
        add: totalLabel expand: false;
        add: transferCountLabel expand: false;
        yourself.

    ^ SpBoxLayout newLeftToRight
        spacing: 20;
        add: transferForm;
        add: worthPanel;
        yourself
]
