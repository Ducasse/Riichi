"
I represent one way to read a won hand: its shape (`#standard`, `#sevenPairs` or `#thirteenOrphans`), its melds, and the meld that the winning tile completed. From that I find the wait (`wait`), the fu (`fu`), the yaku (`yaku`) and the yakuman (`yakuman`) of the reading, and build its `RMScore` (`score`).

## Examples

```
RMReading exampleReadings
```

## Design Rationale

- The same tiles can score differently depending on the reading: whether the winning tile completed a run or a triplet changes the wait, the fu, pinfu and whether the triplet is concealed. A reading fixes these choices so that each rule reads as a simple test.
- Yaku are split by what they depend on: the kinds of tiles (`addTileYakuTo:`, which also applies to seven pairs), the runs (`addRunYakuTo:`), the triplets (`addTripletYakuTo:`) and terminals in every meld (`addOutsideHandTo:`).
- Yaku are name -> han associations rather than objects: the names are all that scoring and display need so far.

## Usage

`RMWin>>readings` creates me through `RMReading class>>win:melds:winningMeld:`, `RMReading class>>sevenPairsOf:` and `RMReading class>>thirteenOrphansOf:`. `RMWin>>score` asks me for my `score` and then forgets me. I am immutable.

## Implementation Notes

- A triplet completed by a ron counts as open (`isConcealedTriplet:`): it is worth fewer fu and does not count towards sanankou or suuankou.
- Yaku values are those of a closed hand, since only closed hands are modelled.
"
Class {
	#name : 'RMReading',
	#superclass : 'Object',
	#instVars : [
		'win',
		'shape',
		'melds',
		'winningMeld'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'examples' }
RMReading class >> exampleReadings [
	"The readings of a hand whose winning tile, 1m, completes either a triplet or a run: each gives its own fu."

	<example>
	^ (RMWin hand: (RMHand fromString: '111222333m45699p') winningTile: (RMTile fromString: '1m')) readings inspect
]

{ #category : 'instances' }
RMReading class >> instanceClosedWait [

	<sampleInstance>
	| win melds |
	win := RMWin hand: (RMHand fromString: '234567m345p55678s') winningTile: (RMTile fromString: '3m').
	melds := win hand decompositions first.
	^ self win: win melds: melds winningMeld: (melds detect: [ :each | each includes: win winningTile ])
]

{ #category : 'instance creation' }
RMReading class >> sevenPairsOf: aWin [

	^ self new
		  setWin: aWin
		  shape: #sevenPairs
		  melds: (aWin hand tiles asSet asSortedCollection collect: [ :each | RMMeld pair: each ] as: Array)
		  winningMeld: (RMMeld pair: aWin winningTile)
]

{ #category : 'instance creation' }
RMReading class >> thirteenOrphansOf: aWin [

	^ self new
		  setWin: aWin
		  shape: #thirteenOrphans
		  melds: #(  )
		  winningMeld: nil
]

{ #category : 'instance creation' }
RMReading class >> win: aWin melds: aCollection winningMeld: aMeld [
	"Answer the reading of aWin as a pair and four melds, aMeld being the one the winning tile completed."

	^ self new
		  setWin: aWin
		  shape: #standard
		  melds: aCollection
		  winningMeld: aMeld
]

{ #category : 'yaku' }
RMReading >> addMeldYakuTo: result [
	"Add the yaku that depend on how the tiles are read as melds."

	self addRunYakuTo: result.
	self addTripletYakuTo: result.
	self addOutsideHandTo: result
]

{ #category : 'yaku' }
RMReading >> addMeldYakumanTo: result [
	"Add the yakuman made of concealed, dragon or wind triplets."

	| winds |
	self concealedTripletCount = 4 ifTrue: [ result add: 'Suuankou' ].
	(self triplets count: [ :each | each tile isDragon ]) = 3 ifTrue: [ result add: 'Daisangen' ].
	winds := self triplets count: [ :each | each tile isWind ].
	winds = 4 ifTrue: [ result add: 'Daisuushii' ].
	(winds = 3 and: [ self pair tile isWind ]) ifTrue: [ result add: 'Shousuushii' ]
]

{ #category : 'yaku' }
RMReading >> addOutsideHandTo: result [
	"Chanta: every meld and the pair hold a terminal or an honor, with at least one run. Junchan: the same with terminals only."

	self runs ifEmpty: [ ^ self ].
	(melds allSatisfy: [ :each | each hasTerminal ]) ifTrue: [
		result add: 'Junchan' -> 3.
		^ self ].
	(melds allSatisfy: [ :each | each hasTerminalOrHonor ]) ifTrue: [ result add: 'Chanta' -> 2 ]
]

{ #category : 'yaku' }
RMReading >> addRunYakuTo: result [

	| doubleRuns |
	self isPinfu ifTrue: [ result add: 'Pinfu' -> 1 ].
	doubleRuns := self runs asSet inject: 0 into: [ :sum :each | sum + ((self runs occurrencesOf: each) // 2) ].
	doubleRuns = 2 ifTrue: [ result add: 'Ryanpeikou' -> 3 ].
	doubleRuns = 1 ifTrue: [ result add: 'Iipeikou' -> 1 ].
	(self hasInAllSuits: self runs) ifTrue: [ result add: 'Sanshoku Doujun' -> 2 ].
	self isFullStraight ifTrue: [ result add: 'Ittsu' -> 2 ]
]

{ #category : 'yaku' }
RMReading >> addTileYakuTo: result [
	"Add the yaku that depend only on the kinds of tiles, whatever the melds."

	| hasHonors |
	(self tiles allSatisfy: [ :each | each isSimple ]) ifTrue: [ result add: 'Tanyao' -> 1 ].
	(self tiles allSatisfy: [ :each | each isTerminalOrHonor ]) ifTrue: [ result add: 'Honroutou' -> 2 ].
	hasHonors := self tiles anySatisfy: [ :each | each isHonor ].
	self numberedSuits size = 1 ifTrue: [
		result add: (hasHonors
			 ifTrue: [ 'Honitsu' -> 3 ]
			 ifFalse: [ 'Chinitsu' -> 6 ]) ]
]

{ #category : 'yaku' }
RMReading >> addTileYakumanTo: result [
	"Add the yakuman that depend only on the kinds of tiles."

	(self tiles allSatisfy: [ :each | each isHonor ]) ifTrue: [ result add: 'Tsuuiisou' ].
	(self tiles allSatisfy: [ :each | each isTerminal ]) ifTrue: [ result add: 'Chinroutou' ].
	(self tiles allSatisfy: [ :each | each isGreen ]) ifTrue: [ result add: 'Ryuuiisou' ].
	self isNineGates ifTrue: [ result add: 'Chuuren Poutou' ]
]

{ #category : 'yaku' }
RMReading >> addTripletYakuTo: result [

	result addAll: (self triplets flatCollect: [ :each | self valueYakuOf: each tile ]).
	self triplets size = 4 ifTrue: [ result add: 'Toitoi' -> 2 ].
	self concealedTripletCount = 3 ifTrue: [ result add: 'Sanankou' -> 2 ].
	(self hasInAllSuits: self triplets) ifTrue: [ result add: 'Sanshoku Doukou' -> 2 ].
	((self triplets count: [ :each | each tile isDragon ]) = 2 and: [ self pair tile isDragon ]) ifTrue: [
		result add: 'Shousangen' -> 2 ]
]

{ #category : 'accessing' }
RMReading >> concealedTripletCount [

	^ melds count: [ :each | self isConcealedTriplet: each ]
]

{ #category : 'fu' }
RMReading >> fu [
	"Answer the fu: 25 for seven pairs, a fixed 20 or 30 for pinfu, else 20 plus the win, melds, pair and wait, rounded up to 10."

	| fu |
	shape = #sevenPairs ifTrue: [ ^ 25 ].
	shape = #thirteenOrphans ifTrue: [ ^ 30 ].
	self isPinfu ifTrue: [
		^ win isTsumo
			  ifTrue: [ 20 ]
			  ifFalse: [ 30 ] ].
	fu := 20 + (win isTsumo
		       ifTrue: [ 2 ]
		       ifFalse: [ 10 ]).
	fu := fu + (self triplets inject: 0 into: [ :sum :each | sum + (self tripletFu: each) ]).
	fu := fu + self pairFu.
	(#( #tanki #kanchan #penchan ) includes: self wait) ifTrue: [ fu := fu + 2 ].
	^ (fu / 10) ceiling * 10
]

{ #category : 'yaku' }
RMReading >> hasInAllSuits: someMelds [
	"Answer whether someMelds hold the same number in characters, circles and bamboos."

	^ (1 to: 9) anySatisfy: [ :number |
		  #( #man #pin #sou ) allSatisfy: [ :suit |
			  someMelds anySatisfy: [ :each | each suit = suit and: [ each tile number = number ] ] ] ]
]

{ #category : 'testing' }
RMReading >> isConcealedTriplet: aMeld [
	"A triplet completed by another player's discard counts as open, even in a closed hand."

	^ aMeld isTriplet and: [ win isTsumo or: [ aMeld ~~ winningMeld ] ]
]

{ #category : 'yaku' }
RMReading >> isFullStraight [
	"Answer whether the runs hold 123, 456 and 789 of one suit."

	^ #( #man #pin #sou ) anySatisfy: [ :suit |
		  #( 1 4 7 ) allSatisfy: [ :number | self runs anySatisfy: [ :each | each suit = suit and: [ each tile number = number ] ] ] ]
]

{ #category : 'yaku' }
RMReading >> isNineGates [
	"Answer whether the tiles are 1112345678999 of one suit plus any tile of that suit."

	| counts |
	(self tiles anySatisfy: [ :each | each isHonor ]) ifTrue: [ ^ false ].
	self numberedSuits size = 1 ifFalse: [ ^ false ].
	counts := self tiles collect: [ :each | each number ] as: Bag.
	^ (1 to: 9) allSatisfy: [ :number |
		  | needed |
		  needed := (#( 1 9 ) includes: number)
			            ifTrue: [ 3 ]
			            ifFalse: [ 1 ].
		  (counts occurrencesOf: number) >= needed ]
]

{ #category : 'yaku' }
RMReading >> isPinfu [

	^ self isStandard and: [ self runs size = 4 and: [ self pairFu = 0 and: [ self wait = #ryanmen ] ] ]
]

{ #category : 'testing' }
RMReading >> isStandard [

	^ shape = #standard
]

{ #category : 'accessing' }
RMReading >> melds [

	^ melds
]

{ #category : 'yaku' }
RMReading >> numberedSuits [

	^ (self tiles reject: [ :each | each isHonor ]) collect: [ :each | each suit ] as: Set
]

{ #category : 'accessing' }
RMReading >> pair [

	^ melds detect: [ :each | each isPair ]
]

{ #category : 'fu' }
RMReading >> pairFu [
	"A pair of dragons, of the seat wind or of the round wind is worth 2 fu each."

	| tile |
	tile := self pair tile.
	^ (tile isDragon
		   ifTrue: [ 2 ]
		   ifFalse: [ 0 ]) + (tile = win seatWind
		   ifTrue: [ 2 ]
		   ifFalse: [ 0 ]) + (tile = win roundWind
		   ifTrue: [ 2 ]
		   ifFalse: [ 0 ])
]

{ #category : 'printing' }
RMReading >> printOn: aStream [

	aStream nextPutAll: shape.
	melds do: [ :each |
		aStream space.
		each == winningMeld ifTrue: [ aStream nextPut: $* ].
		aStream print: each ]
]

{ #category : 'accessing' }
RMReading >> runs [

	^ melds select: [ :each | each isRun ]
]

{ #category : 'scoring' }
RMReading >> score [

	| yakuman |
	yakuman := self yakuman.
	^ RMScore new
		  yaku: (yakuman ifEmpty: [ self yaku ] ifNotEmpty: [ #(  ) ]);
		  yakuman: yakuman;
		  fu: self fu;
		  doraCount: (yakuman ifEmpty: [ win doraCount ] ifNotEmpty: [ 0 ]);
		  isDealer: win isDealer;
		  isTsumo: win isTsumo;
		  yourself
]

{ #category : 'initialization' }
RMReading >> setWin: aWin shape: aSymbol melds: aCollection winningMeld: aMeld [

	win := aWin.
	shape := aSymbol.
	melds := aCollection.
	winningMeld := aMeld
]

{ #category : 'accessing' }
RMReading >> shape [
	"Answer #standard, #sevenPairs or #thirteenOrphans."

	^ shape
]

{ #category : 'accessing' }
RMReading >> tiles [

	^ win hand tiles
]

{ #category : 'fu' }
RMReading >> tripletFu: aMeld [

	| fu |
	fu := (self isConcealedTriplet: aMeld)
		      ifTrue: [ 4 ]
		      ifFalse: [ 2 ].
	^ aMeld tile isTerminalOrHonor
		  ifTrue: [ fu * 2 ]
		  ifFalse: [ fu ]
]

{ #category : 'accessing' }
RMReading >> triplets [

	^ melds select: [ :each | each isTriplet ]
]

{ #category : 'yaku' }
RMReading >> valueYakuOf: aTile [
	"Answer the yakuhai of a triplet of aTile: 1 han for a dragon, for the seat wind and for the round wind."

	| result |
	result := OrderedCollection new.
	aTile isDragon ifTrue: [ result add: ('Yakuhai: {1} Dragon' format: { (#( 'White' 'Green' 'Red' ) at: aTile number - 4) }) -> 1 ].
	aTile = win seatWind ifTrue: [ result add: 'Yakuhai: Seat Wind' -> 1 ].
	aTile = win roundWind ifTrue: [ result add: 'Yakuhai: Round Wind' -> 1 ].
	^ result
]

{ #category : 'accessing' }
RMReading >> wait [
	"Answer the shape of the wait the winning tile completed: #tanki, #shanpon, #kanchan, #penchan or #ryanmen."

	| tile low |
	self isStandard ifFalse: [ ^ #tanki ].
	winningMeld isPair ifTrue: [ ^ #tanki ].
	winningMeld isTriplet ifTrue: [ ^ #shanpon ].
	tile := win winningTile.
	low := winningMeld tile.
	tile = low successor ifTrue: [ ^ #kanchan ].
	((tile = low and: [ low number = 7 ]) or: [ tile number = 3 and: [ low number = 1 ] ]) ifTrue: [ ^ #penchan ].
	^ #ryanmen
]

{ #category : 'accessing' }
RMReading >> winningMeld [

	^ winningMeld
]

{ #category : 'yaku' }
RMReading >> yaku [
	"Answer the yaku of this reading as name -> han associations, for a closed hand."

	| result |
	result := OrderedCollection new.
	win isRiichi ifTrue: [ result add: 'Riichi' -> 1 ].
	win isIppatsu ifTrue: [ result add: 'Ippatsu' -> 1 ].
	win isTsumo ifTrue: [ result add: 'Menzen Tsumo' -> 1 ].
	self addTileYakuTo: result.
	shape = #sevenPairs ifTrue: [ result add: 'Chiitoitsu' -> 2 ].
	self isStandard ifTrue: [ self addMeldYakuTo: result ].
	^ result
]

{ #category : 'yaku' }
RMReading >> yakuman [
	"Answer the names of the yakuman of this reading."

	| result |
	shape = #thirteenOrphans ifTrue: [ ^ #( 'Kokushi Musou' ) ].
	result := OrderedCollection new.
	self addTileYakumanTo: result.
	self isStandard ifTrue: [ self addMeldYakumanTo: result ].
	^ result
]
