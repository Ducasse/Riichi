"
I am the Bloc view of a row of tiles: an `RMHand`, or any tiles given to `showTiles:`. Built with `RMHandElement class>>hand:winningTile:`, I lay the winning tile apart after a gap and highlight it, as a winning hand is shown on the table.

## Examples

```
RMHandElement exampleWinningHands
```

## Usage

`RMWinElement` creates me for the hand of a win, and `RMTileElement class>>exampleAllKinds` uses me for each row of tiles. `tileElements` answers my `RMTileElement` children in order, without the gap.
"
Class {
	#name : 'RMHandElement',
	#superclass : 'BlElement',
	#instVars : [
		'tileElements'
	],
	#category : 'Riichi-Bloc',
	#package : 'Riichi-Bloc'
}

{ #category : 'examples' }
RMHandElement class >> exampleWinningHands [
	"The three winning shapes, each with its winning tile set apart."

	<example>
	| board |
	board := BlElement new
		         layout: (BlLinearLayout vertical cellSpacing: 10);
		         padding: (BlInsets all: 10);
		         background: Color white;
		         constraintsDo: [ :c |
			         c horizontal fitContent.
			         c vertical fitContent ];
		         yourself.
	board addChild: (self hand: RMHand instanceStandardWin winningTile: (RMTile fromString: '3m')).
	board addChild: self instanceSevenPairs.
	board addChild: (self hand: RMHand instanceThirteenOrphans winningTile: (RMTile fromString: '7z')).
	^ board openInSpace
]

{ #category : 'instance creation' }
RMHandElement class >> hand: aHand [

	^ self new
		  showTiles: aHand tiles;
		  yourself
]

{ #category : 'instance creation' }
RMHandElement class >> hand: aHand winningTile: aTile [
	"Answer a row showing aHand with aTile set apart and highlighted, as a winning hand is laid down."

	| rest |
	rest := aHand tiles asOrderedCollection.
	rest remove: aTile.
	^ self new
		  showTiles: rest;
		  showWinningTile: aTile;
		  yourself
]

{ #category : 'instances' }
RMHandElement class >> instanceSevenPairs [

	<sampleInstance>
	^ self hand: RMHand instanceSevenPairs winningTile: (RMTile fromString: '9s')
]

{ #category : 'accessing' }
RMHandElement class >> tileSpacing [

	^ 3
]

{ #category : 'private' }
RMHandElement >> addTileElement: aTileElement [

	tileElements add: aTileElement.
	self addChild: aTileElement
]

{ #category : 'initialization' }
RMHandElement >> initialize [

	super initialize.
	tileElements := OrderedCollection new.
	self
		layout: (BlLinearLayout horizontal cellSpacing: self class tileSpacing);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ]
]

{ #category : 'adding' }
RMHandElement >> showTiles: someTiles [

	someTiles do: [ :each | self addTileElement: (RMTileElement tile: each) ]
]

{ #category : 'adding' }
RMHandElement >> showWinningTile: aTile [
	"Add aTile after a gap, highlighted."

	self addChild: (BlElement new
		 extent: 12 @ 1;
		 background: Color transparent;
		 yourself).
	self addTileElement: ((RMTileElement tile: aTile)
		 beHighlighted;
		 yourself)
]

{ #category : 'accessing' }
RMHandElement >> tileElements [

	^ tileElements copy
]
