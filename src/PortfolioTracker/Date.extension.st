Extension { #name : 'Date' }

{ #category : '*PortfolioTracker' }
Date class >> fromPortfolioText: aString [
    | dateText date |

    aString ifNil: [ ^ nil ].
    dateText := aString trimBoth.

    date := [ self readFrom: dateText pattern: 'yyyy-mm-dd' ]
        on: DateError
        do: [ ^ nil ].

    date yyyymmdd = dateText ifFalse: [ ^ nil ].

    ^ date
]
