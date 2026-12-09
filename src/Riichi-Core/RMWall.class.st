"
I represent the wall of a Riichi Mahjong round: the 136 tiles (4 copies of each of the 34 `RMTile` kinds) that players draw from with `draw`.

## Examples

```
RMWall exampleDrawStartingHand
```

## Design Rationale

- Shuffling takes the random generator as an argument (`shuffleWith:`), so a deal can be replayed with a seeded `Random`.
- I do not model the dead wall, dora indicators nor the breaking point yet: the wall is a single queue.

## Usage

A new instance is in sorted order: send `shuffleWith:` before dealing. I am mutable and consumed by one round: each `draw` removes a tile, and drawing from an empty wall signals `RMError`. `tiles` answers a copy.
"
Class {
	#name : 'RMWall',
	#superclass : 'Object',
	#instVars : [
		'tiles'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'examples' }
RMWall class >> exampleDrawStartingHand [
	"The 13 tiles a player draws from a shuffled wall at the start of a round, sorted."

	<example>
	| wall |
	wall := self instanceShuffled.
	^ ((1 to: 13) collect: [ :each | wall draw ]) sorted inspect
]

{ #category : 'instances' }
RMWall class >> instanceShuffled [

	<sampleInstance>
	^ self new
		  shuffleWith: (Random seed: 42);
		  yourself
]

{ #category : 'operations' }
RMWall >> draw [
	"Remove and answer the next tile of the wall."

	self isEmpty ifTrue: [ RMError signal: 'The wall is empty' ].
	^ tiles removeFirst
]

{ #category : 'initialization' }
RMWall >> initialize [

	super initialize.
	tiles := OrderedCollection new.
	RMTile allKinds do: [ :kind | 4 timesRepeat: [ tiles add: kind ] ]
]

{ #category : 'testing' }
RMWall >> isEmpty [

	^ tiles isEmpty
]

{ #category : 'operations' }
RMWall >> shuffleWith: aRandom [
	"Shuffle my tiles with aRandom; give a seeded generator to replay a deal."

	tiles shuffleBy: aRandom
]

{ #category : 'accessing' }
RMWall >> size [

	^ tiles size
]

{ #category : 'accessing' }
RMWall >> tiles [

	^ tiles copy
]
