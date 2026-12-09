"
I represent the tiles held by a Riichi Mahjong player, kept sorted, and I tell whether they form a winning hand (`isWinning`). I read and print the mpsz notation, such as `123m456p789s11122z`, with `RMHand class>>fromString:`.

## Examples

```
RMHand exampleWinningShapes
```

## Design Rationale

- A hand wins in three shapes: four melds and a pair (`isFourMeldsAndPair`), seven distinct pairs (`isSevenPairs`) and thirteen orphans (`isThirteenOrphans`).
- `decompositions` (through `meldSplitsOf:`) is a backtracking search: the lowest remaining tile must open a meld, so trying a triplet then a run on it covers every split (e.g. `111222333m` as triplets or runs). Hands have 14 tiles, so the search stays small.
- Only concealed tiles are modelled; called melds (chi, pon, kan) will come with the game flow.

## Usage

Instances are created with `RMHand class>>fromString:` or `RMHand class>>tiles:`, and never change: `tiles` answers a copy.

## Invariants and Assumptions

- My tiles are always sorted by `RMTile>>rank`, which `printOn:` relies on to group digits by suit.
"
Class {
	#name : 'RMHand',
	#superclass : 'Object',
	#instVars : [
		'tiles'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'examples' }
RMHand class >> exampleWinningShapes [
	"The three shapes of a winning hand: four melds and a pair, seven pairs, thirteen orphans."

	<example>
	^ {
		  self instanceStandardWin.
		  self instanceSevenPairs.
		  self instanceThirteenOrphans } inspect
]

{ #category : 'instance creation' }
RMHand class >> fromString: aString [
	"Answer the hand written in mpsz notation, such as '123m456p789s11122z': digits followed by their suit letter."

	| groups |
	groups := aString allRegexMatches: '\d+[a-z]'.
	(groups inject: 0 into: [ :sum :each | sum + each size ]) = aString size ifFalse: [
		RMError signal: 'Not a hand in mpsz notation: ' , aString ].
	^ self tiles: (groups flatCollect: [ :group |
		   group allButLast collect: [ :digit | RMTile fromString: (String with: digit with: group last) ] as: Array ])
]

{ #category : 'instances' }
RMHand class >> instanceSevenPairs [

	<sampleInstance>
	^ self fromString: '1133m5577p99s1122z'
]

{ #category : 'instances' }
RMHand class >> instanceStandardWin [

	<sampleInstance>
	^ self fromString: '123m456p789s11122z'
]

{ #category : 'instances' }
RMHand class >> instanceThirteenOrphans [

	<sampleInstance>
	^ self fromString: '19m19p19s12345677z'
]

{ #category : 'instance creation' }
RMHand class >> tiles: aCollection [

	^ self new setTiles: aCollection
]

{ #category : 'accessing' }
RMHand >> decompositions [
	"Answer every way to read my 14 tiles as a pair followed by four melds, each an Array of RMMeld."

	| counts |
	tiles size = 14 ifFalse: [ ^ #(  ) ].
	counts := tiles asBag.
	^ (tiles asSet asSortedCollection select: [ :each | (counts occurrencesOf: each) >= 2 ]) flatCollect: [ :pairTile |
		  | rest |
		  rest := tiles asOrderedCollection.
		  2 timesRepeat: [ rest remove: pairTile ].
		  (self meldSplitsOf: rest) collect: [ :melds | { (RMMeld pair: pairTile) } , melds ] ]
]

{ #category : 'testing' }
RMHand >> isFourMeldsAndPair [

	^ self decompositions isNotEmpty
]

{ #category : 'testing' }
RMHand >> isSevenPairs [

	| counts |
	tiles size = 14 ifFalse: [ ^ false ].
	counts := tiles asBag.
	^ counts asSet size = 7 and: [ counts asSet allSatisfy: [ :each | (counts occurrencesOf: each) = 2 ] ]
]

{ #category : 'testing' }
RMHand >> isThirteenOrphans [

	tiles size = 14 ifFalse: [ ^ false ].
	^ (tiles allSatisfy: [ :each | each isTerminalOrHonor ]) and: [ tiles asSet size = 13 ]
]

{ #category : 'testing' }
RMHand >> isWinning [
	"Answer whether my 14 tiles make a complete hand, in any of the three winning shapes."

	tiles size = 14 ifFalse: [ ^ false ].
	^ self isFourMeldsAndPair or: [ self isSevenPairs or: [ self isThirteenOrphans ] ]
]

{ #category : 'private' }
RMHand >> meldSplitsOf: sortedTiles [
	"Answer every way to read sortedTiles as triplets and runs. The lowest tile must open a meld, so trying a triplet then a run on it explores every split."

	sortedTiles ifEmpty: [ ^ { #(  ) } ].
	^ (self splitsOf: sortedTiles opening: (RMMeld triplet: sortedTiles first))
	  , (self splitsOf: sortedTiles opening: sortedTiles first runOrNil)
]

{ #category : 'printing' }
RMHand >> printOn: aStream [
	"Print me in mpsz notation, one suit letter after each group of digits."

	tiles withIndexDo: [ :tile :index |
		aStream print: tile number.
		(index = tiles size or: [ (tiles at: index + 1) suit ~= tile suit ]) ifTrue: [
			aStream nextPut: (RMTile suitLetters at: (RMTile suits indexOf: tile suit)) ] ]
]

{ #category : 'initialization' }
RMHand >> setTiles: aCollection [

	tiles := aCollection asArray sort
]

{ #category : 'accessing' }
RMHand >> size [

	^ tiles size
]

{ #category : 'private' }
RMHand >> splitsOf: sortedTiles opening: aMeld [
	"Answer the splits of sortedTiles that start with aMeld, none when aMeld is nil or its tiles are missing."

	| rest |
	aMeld ifNil: [ ^ #(  ) ].
	rest := sortedTiles copy.
	aMeld tiles do: [ :each | rest remove: each ifAbsent: [ ^ #(  ) ] ].
	^ (self meldSplitsOf: rest) collect: [ :melds | { aMeld } , melds ]
]

{ #category : 'accessing' }
RMHand >> tiles [

	^ tiles copy
]
