Class {
	#name : 'RMHandElementTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Bloc-Tests',
	#package : 'Riichi-Bloc-Tests'
}

{ #category : 'tests' }
RMHandElementTest >> testOneTileElementPerTile [

	| element |
	element := RMHandElement hand: RMHand instanceSevenPairs.
	self assert: (element tileElements collect: [ :each | each tile ] as: Array) equals: RMHand instanceSevenPairs tiles.
	element tileElements do: [ :each | self deny: each isHighlighted ]
]

{ #category : 'tests' }
RMHandElementTest >> testWinningTileIsSetApartAndHighlighted [

	| element tiles last |
	element := RMHandElement hand: RMHand instanceSevenPairs winningTile: (RMTile fromString: '1m').
	element asForm.
	tiles := element tileElements.
	last := tiles last.
	self assert: last tile equals: (RMTile fromString: '1m').
	self assert: last isHighlighted.
	tiles allButLast do: [ :each | self deny: each isHighlighted ].
	self assert: (tiles allButLast collect: [ :each | each tile ]) size equals: 13.
	self assert: last position x - (tiles allButLast last position x + RMTileElement tileExtent x) > (RMHandElement tileSpacing * 2)
]
