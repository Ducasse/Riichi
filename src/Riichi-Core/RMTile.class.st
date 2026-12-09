"
I represent one kind of Riichi Mahjong tile: a suit (`#man` characters, `#pin` circles, `#sou` bamboos, or `#honor`) and a number. Honors are numbered 1 to 7: East, South, West, North, White, Green, Red. I read and print the mpsz notation (`5m`, `7z`) with `RMTile class>>fromString:` and `printOn:`.

## Examples

```
RMTile exampleTiles
```

## Design Rationale

- I am a value object: two tiles of the same suit and number are equal. The four physical copies of a kind are not told apart, because no rule of the core game needs it (red fives will need a flag when scoring arrives).
- Honors are a fifth suit with numbers rather than a separate class, so the mpsz notation, sorting (`rank`) and counting work the same for every tile.
- `successor` answers nil for honors and nines: it is what keeps honors out of runs in `RMHand`.

## Usage

`RMWall` creates 4 copies of each of the 34 kinds (`RMTile class>>allKinds`), and `RMHand class>>fromString:` creates tiles from text. `RMHand` sorts and counts them. Instances are immutable and can be shared.

## Invariants and Assumptions

- `RMTile class>>suit:number:` signals `RMError` for an unknown suit or a number out of range, so every instance is a real tile.
"
Class {
	#name : 'RMTile',
	#superclass : 'Object',
	#instVars : [
		'suit',
		'number'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'instance creation' }
RMTile class >> allKinds [
	"Answer one tile of each of the 34 kinds, sorted."

	^ self suits flatCollect: [ :suit | (1 to: (self maxNumberOf: suit)) collect: [ :number | self suit: suit number: number ] ]
]

{ #category : 'examples' }
RMTile class >> exampleTiles [
	"A simple tile and an honor tile, side by side in an inspector."

	<example>
	^ {
		  self instanceFiveOfCircles.
		  self instanceRedDragon } inspect
]

{ #category : 'instance creation' }
RMTile class >> fromString: aString [
	"Answer the tile written in mpsz notation, such as '5m' or '7z'."

	| suitIndex |
	(aString size = 2 and: [ aString first isDigit ]) ifFalse: [ RMError signal: 'Not a tile: ' , aString ].
	suitIndex := self suitLetters indexOf: aString second.
	suitIndex = 0 ifTrue: [ RMError signal: 'Unknown suit letter in ' , aString ].
	^ self suit: (self suits at: suitIndex) number: aString first digitValue
]

{ #category : 'instances' }
RMTile class >> instanceFiveOfCircles [

	<sampleInstance>
	^ self suit: #pin number: 5
]

{ #category : 'instances' }
RMTile class >> instanceRedDragon [

	<sampleInstance>
	^ self suit: #honor number: 7
]

{ #category : 'accessing' }
RMTile class >> maxNumberOf: aSuit [
	"Honors are numbered 1 to 7 (East, South, West, North, White, Green, Red), the other suits 1 to 9."

	^ aSuit = #honor
		  ifTrue: [ 7 ]
		  ifFalse: [ 9 ]
]

{ #category : 'instance creation' }
RMTile class >> suit: aSymbol number: anInteger [

	(self suits includes: aSymbol) ifFalse: [ RMError signal: 'Unknown suit: ' , aSymbol printString ].
	(anInteger between: 1 and: (self maxNumberOf: aSymbol)) ifFalse: [
		RMError signal: ('No tile {1} in suit {2}' format: {
			 anInteger.
			 aSymbol }) ].
	^ self new setSuit: aSymbol number: anInteger
]

{ #category : 'accessing' }
RMTile class >> suitLetters [
	"Answer the letters of the mpsz notation, in the order of my suits."

	^ 'mpsz'
]

{ #category : 'accessing' }
RMTile class >> suits [
	"Answer the suits in the conventional order: characters, circles, bamboos, then honors."

	^ #( #man #pin #sou #honor )
]

{ #category : 'comparing' }
RMTile >> < aTile [

	^ self rank < aTile rank
]

{ #category : 'comparing' }
RMTile >> <= aTile [

	^ self rank <= aTile rank
]

{ #category : 'comparing' }
RMTile >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ suit = anObject suit and: [ number = anObject number ]
]

{ #category : 'comparing' }
RMTile >> hash [

	^ suit hash bitXor: number hash
]

{ #category : 'testing' }
RMTile >> isDragon [

	^ self isHonor and: [ number >= 5 ]
]

{ #category : 'testing' }
RMTile >> isGreen [
	"Green tiles are the ones used by ryuuiisou: 2, 3, 4, 6 and 8 of bamboos and the green dragon."

	suit = #sou ifTrue: [ ^ #( 2 3 4 6 8 ) includes: number ].
	^ suit = #honor and: [ number = 6 ]
]

{ #category : 'testing' }
RMTile >> isHonor [

	^ suit = #honor
]

{ #category : 'testing' }
RMTile >> isSimple [
	"Simples are the 2 to 8 of the numbered suits."

	^ self isHonor not and: [ self isTerminal not ]
]

{ #category : 'testing' }
RMTile >> isTerminal [
	"Terminals are the 1 and 9 of the numbered suits."

	^ self isHonor not and: [ #( 1 9 ) includes: number ]
]

{ #category : 'testing' }
RMTile >> isTerminalOrHonor [

	^ self isSimple not
]

{ #category : 'testing' }
RMTile >> isWind [

	^ self isHonor and: [ number <= 4 ]
]

{ #category : 'accessing' }
RMTile >> number [

	^ number
]

{ #category : 'printing' }
RMTile >> printOn: aStream [

	aStream
		print: number;
		nextPut: (self class suitLetters at: (self class suits indexOf: suit))
]

{ #category : 'accessing' }
RMTile >> rank [
	"Answer my position among the 34 kinds, used to sort tiles in the conventional order."

	| suitOffset |
	suitOffset := (self class suits indexOf: suit) - 1.
	^ suitOffset * 9 + number
]

{ #category : 'converting' }
RMTile >> runOrNil [
	"Answer the run starting at me, or nil when none can: honors, eights and nines."

	(self successor isNil or: [ self successor successor isNil ]) ifTrue: [ ^ nil ].
	^ RMMeld run: self
]

{ #category : 'initialization' }
RMTile >> setSuit: aSymbol number: anInteger [

	suit := aSymbol.
	number := anInteger
]

{ #category : 'accessing' }
RMTile >> successor [
	"Answer the tile following me in a run (3m after 2m), or nil: honors and nines have none."

	(self isHonor or: [ number = 9 ]) ifTrue: [ ^ nil ].
	^ self class suit: suit number: number + 1
]

{ #category : 'accessing' }
RMTile >> suit [

	^ suit
]
