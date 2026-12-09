Class {
	#name : 'RMWallTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Tests',
	#package : 'Riichi-Tests'
}

{ #category : 'tests - errors' }
RMWallTest >> testDrawFromEmptyWallRaisesError [

	| wall |
	wall := RMWall new.
	136 timesRepeat: [ wall draw ].
	self should: [ wall draw ] raise: RMError
]

{ #category : 'tests' }
RMWallTest >> testDrawRemovesTile [

	| wall tile |
	wall := RMWall new.
	tile := wall draw.
	self assert: (tile isKindOf: RMTile).
	self assert: wall size equals: 135
]

{ #category : 'tests' }
RMWallTest >> testNewWallHasFourCopiesOfEachKind [

	| wall |
	wall := RMWall new.
	self assert: wall size equals: 136.
	RMTile allKinds do: [ :kind | self assert: (wall tiles occurrencesOf: kind) equals: 4 ]
]

{ #category : 'tests' }
RMWallTest >> testShuffleWithSameSeedGivesSameOrder [

	self assert: (RMWall new shuffleWith: (Random seed: 42)) tiles equals: (RMWall new shuffleWith: (Random seed: 42)) tiles
]
