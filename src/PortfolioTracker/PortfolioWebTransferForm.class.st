"
Create transfer form for web applications
"
Class {
	#name : 'PortfolioWebTransferForm',
	#superclass : 'WAComponent',
	#instVars : [
		'portfolio',
		'transferDateText',
		'fromAccount',
		'toAccount',
		'amountInZarText'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'actions' }
PortfolioWebTransferForm >> addTransferFromForm [
    | transferDate amountInZar transfer transferAdded |

    portfolio ifNil: [ ^ self inform: 'Please select a user.' ].

    transferDate := Date fromPortfolioText: transferDateText.
    transferDate ifNil: [
        ^ self inform: 'Enter a valid transfer date.' ].

    amountInZar := self amountInZarFromText: amountInZarText.
    amountInZar ifNil: [
        ^ self inform: 'Enter a positive amount like 500 or 500.50.' ].

    transfer := PortfolioTransfer
        from: fromAccount
        to: toAccount
        amountInZar: amountInZar
        transferDate: transferDate.

    transferAdded := [ portfolio addTransfer: transfer ]
        on: FileDoesNotExistException
        do: [ :error |
            ^ self inform: ('The required price file {1} could not be found.'
                format: { error fileName asFileReference basename }) ].

    transferAdded ifFalse: [
        ^ self inform: 'Check the accounts and price availability for that date.' ].

    amountInZarText := ''
]

{ #category : 'private' }
PortfolioWebTransferForm >> amountInZarFromText: aString [
    | amountText amountInZar |

    aString ifNil: [ ^ nil ].
    amountText := aString trimBoth.

    (self hasValidAmountFormat: amountText)
        ifFalse: [ ^ nil ].

    amountInZar := (amountText , 's2') asNumber asFraction.
    amountInZar <= 0 ifTrue: [ ^ nil ].

    ^ amountInZar
]

{ #category : 'private' }
PortfolioWebTransferForm >> hasValidAmountFormat: amountText [
    | parts |

    parts := amountText splitOn: '.'.

    parts first isAllDigits ifFalse: [ ^ false ].
    parts size = 1 ifTrue: [ ^ true ].
    parts size = 2 ifFalse: [ ^ false ].

    ^ parts second isAllDigits
        and: [ parts second size <= 2 ]
]

{ #category : 'initialization' }
PortfolioWebTransferForm >> initialize [
    super initialize.
    self resetTransferForm
]

{ #category : 'accessing' }
PortfolioWebTransferForm >> portfolio: aPortfolio [
    portfolio == aPortfolio ifTrue: [ ^ self ].

    portfolio := aPortfolio.
    self resetTransferForm
]

{ #category : 'rendering' }
PortfolioWebTransferForm >> renderAccountPicker: aLabel selected: selectedAccount callback: aBlock on: html [
    | pickerId |

    pickerId := html nextId.

    html label
        for: pickerId;
        with: aLabel.

    html select
        id: pickerId;
        list: Portfolio accountCodes;
        selected: selectedAccount;
        callback: aBlock
]

{ #category : 'rendering' }
PortfolioWebTransferForm >> renderAmountInputOn: html [
    | inputId |

    inputId := html nextId.

    html label
        for: inputId;
        with: 'Amount (ZAR) '.

    html numberInput
        id: inputId;
        min: '0.01';
        step: '0.01';
        value: amountInZarText;
        required;
        callback: [ :amountText | amountInZarText := amountText ].

    html break
]

{ #category : 'rendering' }
PortfolioWebTransferForm >> renderContentOn: html [
    html heading level3; with: 'New transfer'.

    html form: [
        self renderTransferDateInputOn: html.
        self renderTransferAccountsOn: html.
        self renderAmountInputOn: html.

        html submitButton
            callback: [ self addTransferFromForm ];
            with: 'Add transfer' ]
]

{ #category : 'rendering' }
PortfolioWebTransferForm >> renderTransferAccountsOn: html [
    self
        renderAccountPicker: 'From account '
        selected: fromAccount
        callback: [ :accountCode | fromAccount := accountCode ]
        on: html.
    html break.

    self
        renderAccountPicker: 'To account '
        selected: toAccount
        callback: [ :accountCode | toAccount := accountCode ]
        on: html.
    html break
]

{ #category : 'rendering' }
PortfolioWebTransferForm >> renderTransferDateInputOn: html [
    | inputId |

    inputId := html nextId.

    html label
        for: inputId;
        with: 'Transfer date '.

    html dateInput5
        id: inputId;
        value: transferDateText;
        required;
        callback: [ :dateText | transferDateText := dateText ].

    html break
]

{ #category : 'initialization' }
PortfolioWebTransferForm >> resetTransferForm [
    transferDateText := Date today yyyymmdd.
    fromAccount := 'STDB'.
    toAccount := 'LUNO'.
    amountInZarText := ''
]
