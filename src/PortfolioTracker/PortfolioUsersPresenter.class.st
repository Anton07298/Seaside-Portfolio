"
Creates dropdown and add user buttons.
"
Class {
	#name : 'PortfolioUsersPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'users',
		'usernameInput',
		'addUserButton',
		'userPicker',
		'worthPresenter'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'opening' }
PortfolioUsersPresenter class >> openPortfolio [
    ^ self new open
]

{ #category : 'actions' }
PortfolioUsersPresenter >> addUserFromForm [
    | newUser |
    newUser := [ users addNamed: usernameInput text ]
        on: Error
        do: [ :error | ^ self application inform: error messageText ].

    usernameInput text: ''.
    userPicker items: users allUsers.
    userPicker selectItem: newUser
]

{ #category : 'initialization' }
PortfolioUsersPresenter >> connectPresenters [
    addUserButton action: [ self addUserFromForm ].
    userPicker whenSelectedItemChangedDo: [ self showSelectedUser ].
    self showSelectedUser
]

{ #category : 'layout' }
PortfolioUsersPresenter >> defaultLayout [
    | userBar |
    userBar := SpBoxLayout newLeftToRight
        spacing: 8;
        add: 'User' expand: false;
        add: userPicker;
        add: usernameInput;
        add: addUserButton expand: false;
        yourself.

    ^ SpBoxLayout newTopToBottom
        spacing: 8;
        add: userBar expand: false;
        add: worthPresenter;
        yourself
]

{ #category : 'initialization' }
PortfolioUsersPresenter >> initializePresenters [
    users := PortfolioUsers default.

    usernameInput := self newTextInput.
    usernameInput placeholder: 'New username'.
    addUserButton := self newButton.
    addUserButton label: 'Add user'.

    userPicker := self newDropList.
    userPicker display: [ :user | user username ].
    userPicker items: users allUsers.
    userPicker items ifNotEmpty: [ userPicker selectIndex: 1 ].

    worthPresenter := self instantiate: PortfolioWorthPresenter
]

{ #category : 'initialization' }
PortfolioUsersPresenter >> initializeWindow: aWindow [
    super initializeWindow: aWindow.
    aWindow title: 'Portfolio Worth'.
    aWindow initialExtent: 760 @ 550
]

{ #category : 'updating' }
PortfolioUsersPresenter >> showSelectedUser [
    | user |
    user := userPicker selectedItem.
    worthPresenter portfolio: (user ifNotNil: [ user portfolio ])
]
