"
I am the error signalled by the Riichi Mahjong model when it is asked something that breaks the rules of the game: a tile that does not exist (`RMTile class>>suit:number:`), text that is not mpsz notation (`RMHand class>>fromString:`), or a draw from an empty wall (`RMWall>>draw`).

## Design Rationale

- A dedicated class lets clients and tests catch the game's own errors without also catching programming errors such as `MessageNotUnderstood`.
"
Class {
	#name : 'RMError',
	#superclass : 'Error',
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'instances' }
RMError class >> instanceEmptyWall [

	<sampleInstance>
	^ self new
		  messageText: 'The wall is empty';
		  yourself
]
