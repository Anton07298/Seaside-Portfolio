"
Contains the different pages of my application
"
Class {
	#name : 'PortfolioWebApp',
	#superclass : 'WAComponent',
	#instVars : [
		'usersComponent',
		'homePage',
		'worthPage',
		'accountsPage',
		'activePage'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'testing' }
PortfolioWebApp class >> canBeRoot [
    ^ true
]

{ #category : 'class initialization' }
PortfolioWebApp class >> initialize [
    WAAdmin register: self asApplicationAt: 'portfolio'
]

{ #category : 'styling' }
PortfolioWebApp >> accountsStyle [
    ^ '
.amount-incoming {
    color: #166534;
}

.amount-outgoing {
    color: #b91c1c;
}

.accounts-layout {
    background-color: white;
    padding: 20px;
    overflow-x: auto;
}

.accounts-layout form {
    margin-bottom: 20px;
}

.accounts-layout select {
    margin-left: 8px;
    min-width: 120px;
}
'
]

{ #category : 'hooks' }
PortfolioWebApp >> children [
    ^ Array with: usersComponent with: activePage
]

{ #category : 'styling' }
PortfolioWebApp >> formStyle [
    ^ '
.add-user-form {
    display: flex;
    flex-direction: column;
    gap: 10px;
    max-width: 350px;
    margin: 30px auto;
    padding: 20px;
    background-color: white;
}

button, input[type="submit"], input[type="button"] {
    background-color: #24558a;
    color: white;
    border: none;
    padding: 8px 16px;
    border-radius: 4px;
    cursor: pointer;
}
'
]

{ #category : 'styling' }
PortfolioWebApp >> globalStyle [
    ^ '
body {
    margin: 0;
    padding: 20px;
    background-color: #f4f7fb;
    color: #25364a;
    font-family: Arial, sans-serif;
    line-height: 1.5;
}

h1, h2, h3 {
    color: #142b49;
}

button, input, select {
    font: inherit;
    padding: 5px;
}
'
]

{ #category : 'styling' }
PortfolioWebApp >> headerStyle [
    ^ '
header {
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    align-items: center;
    background-color: #142b49;
    color: white;
    padding: 15px;
}

header h1 {
    grid-column: 2;
    margin: 0;
    color: white;
    font-size: 26px;
}

header h3 {
    color: white;
    font-size: 16px;
    margin: 0 0 6px;
    text-align: right;
}

header form {
    grid-column: 3;
    text-align: right;
    margin: 0;
}

header select {
    max-width: 150px;
}
'
]

{ #category : 'initialization' }
PortfolioWebApp >> initialize [
    super initialize.

    usersComponent := PortfolioWebUsers new.

    homePage := PortfolioWebHome usersComponent: usersComponent.
    worthPage := PortfolioWebWorth new.
    accountsPage := PortfolioWebAccounts new.

    activePage := homePage
]

{ #category : 'styling' }
PortfolioWebApp >> navigationStyle [
    ^ '
nav {
    text-align: center;
    background-color: white;
    padding: 12px;
}

nav a, nav strong {
    margin: 0 15px;
    color: #142b49;
}

nav a {
    text-decoration: none;
}

nav a:hover {
    text-decoration: underline;
}
'
]

{ #category : 'rendering' }
PortfolioWebApp >> renderContentOn: html [
    self updatePagePortfolios.

    self renderHeaderOn: html.
    self renderNavigationOn: html.
    html render: activePage
]

{ #category : 'rendering' }
PortfolioWebApp >> renderHeaderOn: html [
    html header: [
        html heading: 'Portfolio Tracker'.
        html render: usersComponent ]
]

{ #category : 'rendering' }
PortfolioWebApp >> renderNavigationItem: aLabel for: aPage on: html [
    aPage == activePage ifTrue: [
        ^ html strong: aLabel ].

    html anchor
        callback: [ self showPage: aPage ];
        with: aLabel
]

{ #category : 'rendering' }
PortfolioWebApp >> renderNavigationOn: html [
    html navigation: [
        self renderNavigationItem: 'Home' for: homePage on: html.
        html space.
        self renderNavigationItem: 'Worth' for: worthPage on: html.
        html space.
        self renderNavigationItem: 'Accounts' for: accountsPage on: html ]
]

{ #category : 'styling' }
PortfolioWebApp >> responsiveStyle [
    ^ '
@media (max-width: 750px) {
    header {
        display: block;
        text-align: center;
    }

    header form {
        text-align: center;
        margin-top: 10px;
    }

    .worth-layout {
        grid-template-columns: 1fr;
    }
}
'
]

{ #category : 'actions' }
PortfolioWebApp >> showPage: aPage [
    activePage == aPage ifTrue: [ ^ self ].

    activePage := aPage.

    activePage == worthPage ifTrue: [
        worthPage refreshPrices ]
]

{ #category : 'hooks' }
PortfolioWebApp >> style [
    ^ self globalStyle ,
      self headerStyle ,
      self navigationStyle ,
      self formStyle ,
      self worthStyle ,
      self tableStyle ,
      self accountsStyle ,
      self responsiveStyle
]

{ #category : 'styling' }
PortfolioWebApp >> tableStyle [
    ^ '
table {
    width: 100%;
    border-collapse: collapse;
    background-color: white;
}

th, td {
    padding: 10px;
    text-align: left;
    border-bottom: 1px solid #ddd;
}

th {
    background-color: #142b49;
    color: white;
}

th:last-child, td:last-child {
    text-align: right;
}
'
]

{ #category : 'updating' }
PortfolioWebApp >> updatePagePortfolios [
    | selectedPortfolio |

    selectedPortfolio := usersComponent selectedPortfolio.

    worthPage portfolio: selectedPortfolio.
    accountsPage portfolio: selectedPortfolio
]

{ #category : 'styling' }
PortfolioWebApp >> worthStyle [
    ^ '
.worth-layout {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 20px;
}

.worth-layout > div {
    background-color: white;
    padding: 20px;
    min-width: 0;
}

.worth-layout h3:first-child {
    margin-top: 0;
}

.worth-layout label {
    display: block;
}

.worth-layout input, .worth-layout select {
    margin-bottom: 10px;
}

.transfer-history {
    grid-column: 1 / -1;
    overflow-x: auto;
}
'
]
