"
For adding and selecting users to application
"
Class {
	#name : 'PortfolioWebUsers',
	#superclass : 'WAComponent',
	#instVars : [
		'users',
		'selectedUser',
		'newUsername'
	],
	#category : 'PortfolioTracker',
	#package : 'PortfolioTracker'
}

{ #category : 'actions' }
PortfolioWebUsers >> addUserFromForm [
    selectedUser := [ users addNamed: newUsername ]
        on: Error
        do: [ :error | ^ self inform: error messageText ].

    newUsername := ''
]

{ #category : 'initialization' }
PortfolioWebUsers >> initialize [
    super initialize.
    users := PortfolioUsers new.
    newUsername := ''
]

{ #category : 'rendering' }
PortfolioWebUsers >> renderAddUserFormOn: html [
    | inputId |

    inputId := html nextId.

    html form
        class: 'add-user-form';
        with: [
            html label
                for: inputId;
                with: 'New username'.

            html textInput
                id: inputId;
                value: newUsername;
                callback: [ :value | newUsername := value ].

            html submitButton
                callback: [ self addUserFromForm ];
                with: 'Add user' ]
]

{ #category : 'rendering' }
PortfolioWebUsers >> renderContentOn: html [
    self renderUserPickerOn: html
]

{ #category : 'rendering' }
PortfolioWebUsers >> renderUserPickerOn: html [
    | availableUsers pickerId |

    availableUsers := users allUsers.
    availableUsers ifEmpty: [ ^ self ].
    pickerId := html nextId.

    html form: [
        html label
            for: pickerId;
            with: 'User '.

        html select
            id: pickerId;
            list: availableUsers;
            labels: [ :user | user username ];
            selected: selectedUser;
            onChange: 'this.form.requestSubmit()';
            callback: [ :user | selectedUser := user ] ]
]

{ #category : 'accessing' }
PortfolioWebUsers >> selectedPortfolio [
    ^ selectedUser ifNotNil: [ selectedUser portfolio ]
]
