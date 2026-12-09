"
I represent a group of tiles inside a winning hand: a run of three consecutive tiles (`123m`), a triplet (`777z`) or a pair (`55s`). I am known by my kind and my lowest tile.

## Examples

```
RMMeld exampleMelds
```

## Design Rationale

- A pair is a meld here, so a reading of a hand is a plain collection of five melds, and yaku such as chanta can check ""every meld and the pair"" with one `allSatisfy:`.
- `RMMeld class>>run:` signals `RMError` when no run starts at the tile (honors, 8 and 9).

## Usage

`RMHand>>decompositions` creates me when it splits a hand, and `RMReading` asks me for my kind, suit and tiles to find yaku and fu. Instances are immutable value objects.
"
Class {
	#name : 'RMMeld',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'tile'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'examples' }
RMMeld class >> exampleMelds [
	"A run and a triplet, the two kinds of melds of a winning hand."

	<example>
	^ {
		  self instanceRun.
		  self instanceDragonTriplet } inspect
]

{ #category : 'instances' }
RMMeld class >> instanceDragonTriplet [

	<sampleInstance>
	^ self triplet: RMTile instanceRedDragon
]

{ #category : 'instances' }
RMMeld class >> instanceRun [

	<sampleInstance>
	^ self run: (RMTile fromString: '3p')
]

{ #category : 'instance creation' }
RMMeld class >> pair: aTile [

	^ self new setKind: #pair tile: aTile
]

{ #category : 'instance creation' }
RMMeld class >> run: aTile [
	"Answer the run of three consecutive tiles starting at aTile."

	(aTile successor isNil or: [ aTile successor successor isNil ]) ifTrue: [
		RMError signal: 'No run starts at ' , aTile printString ].
	^ self new setKind: #run tile: aTile
]

{ #category : 'instance creation' }
RMMeld class >> triplet: aTile [

	^ self new setKind: #triplet tile: aTile
]

{ #category : 'comparing' }
RMMeld >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	self class = anObject class ifFalse: [ ^ false ].
	^ kind = anObject kind and: [ tile = anObject tile ]
]

{ #category : 'testing' }
RMMeld >> hasTerminal [

	^ self tiles anySatisfy: [ :each | each isTerminal ]
]

{ #category : 'testing' }
RMMeld >> hasTerminalOrHonor [

	^ self tiles anySatisfy: [ :each | each isTerminalOrHonor ]
]

{ #category : 'comparing' }
RMMeld >> hash [

	^ kind hash bitXor: tile hash
]

{ #category : 'testing' }
RMMeld >> includes: aTile [

	^ self tiles includes: aTile
]

{ #category : 'testing' }
RMMeld >> isPair [

	^ kind = #pair
]

{ #category : 'testing' }
RMMeld >> isRun [

	^ kind = #run
]

{ #category : 'testing' }
RMMeld >> isTriplet [

	^ kind = #triplet
]

{ #category : 'accessing' }
RMMeld >> kind [

	^ kind
]

{ #category : 'printing' }
RMMeld >> printOn: aStream [

	self tiles do: [ :each | aStream print: each number ].
	aStream nextPut: (RMTile suitLetters at: (RMTile suits indexOf: tile suit))
]

{ #category : 'initialization' }
RMMeld >> setKind: aSymbol tile: aTile [

	kind := aSymbol.
	tile := aTile
]

{ #category : 'accessing' }
RMMeld >> suit [

	^ tile suit
]

{ #category : 'accessing' }
RMMeld >> tile [
	"Answer my lowest tile."

	^ tile
]

{ #category : 'accessing' }
RMMeld >> tiles [

	self isRun ifTrue: [
		^ {
			  tile.
			  tile successor.
			  tile successor successor } ].
	^ Array
		  new: (self isPair
			   ifTrue: [ 2 ]
			   ifFalse: [ 3 ])
		  withAll: tile
]
