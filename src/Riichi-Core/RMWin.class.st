"
I represent a won hand together with the circumstances of the win, which scoring needs: the winning tile, ron or tsumo (`beTsumo`), the seat and round winds, riichi (`beRiichi`, `beIppatsu`) and the number of dora (`doraCount:`). `score` answers the `RMScore` of the win.

## Examples

```
RMWin exampleScores
```

## Design Rationale

- A hand can often be read several ways: different splits into melds, and different melds the winning tile may have completed. `readings` lists them all as `RMReading` objects and `score` keeps the best one, which is the rule of the game.
- By default the win is a ron by a South player in an East round. The dealer is the player whose seat wind is East (`isDealer`).
- Every hand is treated as closed: called melds are not modelled yet.

## Usage

1. A client creates me with `RMWin class>>hand:winningTile:` and sets the circumstances.
2. `score` builds an `RMReading` for each reading, asks each one for its `RMScore`, and answers the best score that has at least one yaku.

I am mutable while being set up. `score` signals `RMError` when the hand is not complete or has no yaku.

## Invariants and Assumptions

- The winning tile is one of the 14 tiles of the hand: `RMWin class>>hand:winningTile:` checks it.
"
Class {
	#name : 'RMWin',
	#superclass : 'Object',
	#instVars : [
		'hand',
		'winningTile',
		'isTsumo',
		'seatWind',
		'roundWind',
		'isRiichi',
		'isIppatsu',
		'doraCount'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'examples' }
RMWin class >> exampleScores [
	"The scores of two wins: a pinfu tsumo and a riichi seven pairs with two dora."

	<example>
	^ {
		  self instancePinfuTsumo score.
		  self instanceRiichiWithDora score } inspect
]

{ #category : 'instance creation' }
RMWin class >> hand: aHand winningTile: aTile [
	"Answer the win of aHand, whose 14 tiles include aTile, the tile that completed it. By default it is won by ron, by a South player, in an East round."

	(aHand tiles includes: aTile) ifFalse: [ RMError signal: 'The winning tile must be in the hand' ].
	^ self new setHand: aHand winningTile: aTile
]

{ #category : 'instances' }
RMWin class >> instancePinfuTsumo [

	<sampleInstance>
	^ (self hand: (RMHand fromString: '234567m345p55678s') winningTile: (RMTile fromString: '2m'))
		  beTsumo;
		  yourself
]

{ #category : 'instances' }
RMWin class >> instanceRiichiWithDora [

	<sampleInstance>
	^ (self hand: RMHand instanceSevenPairs winningTile: (RMTile fromString: '9s'))
		  beRiichi;
		  doraCount: 2;
		  yourself
]

{ #category : 'setting' }
RMWin >> beIppatsu [
	"The win came within one turn of declaring riichi, which ippatsu requires."

	isRiichi := true.
	isIppatsu := true
]

{ #category : 'setting' }
RMWin >> beRiichi [

	isRiichi := true
]

{ #category : 'setting' }
RMWin >> beTsumo [
	"The winner drew the winning tile from the wall."

	isTsumo := true
]

{ #category : 'accessing' }
RMWin >> doraCount [

	^ doraCount
]

{ #category : 'accessing' }
RMWin >> doraCount: anInteger [

	doraCount := anInteger
]

{ #category : 'accessing' }
RMWin >> hand [

	^ hand
]

{ #category : 'initialization' }
RMWin >> initialize [

	super initialize.
	isTsumo := false.
	isRiichi := false.
	isIppatsu := false.
	doraCount := 0.
	seatWind := RMTile suit: #honor number: 2.
	roundWind := RMTile suit: #honor number: 1
]

{ #category : 'testing' }
RMWin >> isDealer [
	"The dealer is the player sitting East."

	^ seatWind number = 1
]

{ #category : 'accessing' }
RMWin >> isIppatsu [

	^ isIppatsu
]

{ #category : 'accessing' }
RMWin >> isRiichi [

	^ isRiichi
]

{ #category : 'accessing' }
RMWin >> isTsumo [

	^ isTsumo
]

{ #category : 'scoring' }
RMWin >> readings [
	"Answer every way to read the hand: each split into melds, with each meld the winning tile may have completed, plus the seven pairs and thirteen orphans shapes."

	| readings |
	hand isWinning ifFalse: [ RMError signal: 'Not a winning hand: ' , hand printString ].
	readings := OrderedCollection new.
	hand decompositions do: [ :melds |
		melds
			select: [ :each | each includes: winningTile ]
			thenDo: [ :each | readings add: (RMReading win: self melds: melds winningMeld: each) ] ].
	hand isSevenPairs ifTrue: [ readings add: (RMReading sevenPairsOf: self) ].
	hand isThirteenOrphans ifTrue: [ readings add: (RMReading thirteenOrphansOf: self) ].
	^ readings
]

{ #category : 'accessing' }
RMWin >> roundWind [

	^ roundWind
]

{ #category : 'accessing' }
RMWin >> roundWind: aTile [

	roundWind := aTile
]

{ #category : 'scoring' }
RMWin >> score [
	"Answer the best score among my readings. A hand without yaku cannot win."

	| scores |
	scores := self readings collect: [ :each | each score ] thenSelect: [ :each | each yakuNames isNotEmpty ].
	scores ifEmpty: [ RMError signal: 'No yaku: ' , hand printString ].
	^ scores detectMax: [ :each | each points * 100 + each han ]
]

{ #category : 'accessing' }
RMWin >> seatWind [

	^ seatWind
]

{ #category : 'accessing' }
RMWin >> seatWind: aTile [

	seatWind := aTile
]

{ #category : 'initialization' }
RMWin >> setHand: aHand winningTile: aTile [

	hand := aHand.
	winningTile := aTile
]

{ #category : 'accessing' }
RMWin >> winningTile [

	^ winningTile
]
