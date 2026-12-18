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
		'accountsPresenter'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'actions' }
PortfolioWorthPresenter >> addTransferFromForm [
    | transferDate amountText amountInZar transfer accepted |

    portfolio ifNil: [ ^ self ].
    transferDate := self dateFromText: transferDateInput text.
    transferDate ifNil: [
        ^ self application inform: 'Enter a valid transfer date like 2026-10-02.' ].

    amountText := amountInput text trimBoth.
    (amountText matchesRegex: '[0-9]+(\.[0-9]{1,2})?') ifFalse: [
        ^ self application inform: 'Enter a rand amount like 500 or 500.50.' ].
    amountInZar := (amountText , 's2') asNumber asFraction.

    transfer := PortfolioTransfer
        from: fromAccountPicker selectedItem
        to: toAccountPicker selectedItem
        amountInZar: amountInZar
        transferDate: transferDate.

    accepted := [ portfolio addTransfer: transfer ]
        on: Error
        do: [ :error | ^ self application inform: error messageText ].
    accepted ifFalse: [
        ^ self application inform:
            'Transfer rejected. Check the amount, accounts and CSV price for that date.' ].

    self refreshPortfolio
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> connectPresenters [
    calculateButton action: [ self valuationForSelectedDate ].
    addTransferButton action: [ self addTransferFromForm ]
]

{ #category : 'private' }
PortfolioWorthPresenter >> dateFromText: input [
    | text date |
    text := input trimBoth.
    (text matchesRegex: '[0-9]{4}-[0-9]{2}-[0-9]{2}')
        ifFalse: [ ^ nil ].

    date := [ Date readFrom: text pattern: 'yyyy-mm-dd' ]
        on: DateError
        do: [ ^ nil ].

    date yyyymmdd = text ifFalse: [ ^ nil ].
    ^ date
]

{ #category : 'layout' }
PortfolioWorthPresenter >> defaultLayout [
    | tabs transfersPage |
    transfersPage := self instantiate: SpPresenter.
    transfersPage layout: self transfersAndWorthLayout.

    tabs := self newNotebook.
    tabs addPage: (SpNotebookPage
        title: 'Transfers & Worth' provider: [ transfersPage ]).
    tabs addPage: (SpNotebookPage
        title: 'Accounts' provider: [ accountsPresenter ]).

    ^ SpBoxLayout newTopToBottom
        add: tabs;
        yourself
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
    accountsPresenter := self instantiate: PortfolioAccountsPresenter
]

{ #category : 'initialization' }
PortfolioWorthPresenter >> initializeTransferForm [
    | accounts |
    accounts := Portfolio accountCodes.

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
PortfolioWorthPresenter >> newTransferTable [
    | table |
    table := self newTable.

    table addColumn: (SpIndexTableColumn title: 'Number').
    table addColumn: (SpStringTableColumn title: 'Date'
        evaluated: [ :transfer | transfer transferDate yyyymmdd ]).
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
    addTransferButton enabled: portfolio notNil.
    calculateButton enabled: portfolio notNil.
    self refreshPortfolio
]

{ #category : 'updating' }
PortfolioWorthPresenter >> refreshPortfolio [
    amountInput text: ''.

    transferTable items:
        (portfolio
            ifNil: [ #() ]
            ifNotNil: [ portfolio transfers ]).

    accountsPresenter portfolio: portfolio.
    self valuationForSelectedDate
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

{ #category : 'calculating' }
PortfolioWorthPresenter >> valuationForSelectedDate [
    | valuationDate valuation |
    portfolio ifNil: [ ^ worthOutput text: 'Add a user to start.' ].

    valuationDate := self dateFromText: valuationDateInput text.
    valuationDate ifNil: [
        ^ worthOutput text: 'Enter a valid valuation date as YYYY-MM-DD.' ].

    valuation := [ portfolio valuationOn: valuationDate ]
        on: Error
        do: [ :error | ^ worthOutput text: error messageText ].

    worthOutput text: (String streamContents: [ :output |
        valuation assetResultsDo: [ :assetCode :unitsHeld :worthInZar |
            output
                nextPutAll: assetCode;
                nextPutAll: ' worth: R';
                nextPutAll: (worthInZar printShowingDecimalPlaces: 2);
                nextPutAll: ' (';
                nextPutAll: (unitsHeld printShowingDecimalPlaces: 8);
                space;
                nextPutAll: assetCode;
                nextPutAll: ')';
                cr ].

            output
            nextPutAll: 'Luno balance: R';
            nextPutAll: (valuation lunoBalance printShowingDecimalPlaces: 2);
            cr;
            nextPutAll: 'Total worth: R';
            nextPutAll: (valuation totalWorth printShowingDecimalPlaces: 2).

        valuation priceFallbacksDo: [ :assetCode :priceDate |
            output cr.
            output nextPutAll: ('No {1} price on {2}. Last known price from {3} was used instead.'
                format: { assetCode. valuationDate yyyymmdd. priceDate yyyymmdd }) ] ])
]
