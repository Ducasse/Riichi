Class {
	#name : 'RMTileTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Tests',
	#package : 'Riichi-Tests'
}

{ #category : 'tests' }
RMTileTest >> testAllKinds [

	self assert: RMTile allKinds size equals: 34.
	self assert: RMTile allKinds asSet size equals: 34
]

{ #category : 'tests' }
RMTileTest >> testCategories [

	self assert: (RMTile fromString: '1z') isHonor.
	self deny: (RMTile fromString: '1m') isHonor.
	self assert: (RMTile fromString: '9s') isTerminal.
	self deny: (RMTile fromString: '1z') isTerminal.
	self assert: (RMTile fromString: '5p') isSimple.
	self deny: (RMTile fromString: '1p') isSimple.
	self deny: (RMTile fromString: '5z') isSimple
]

{ #category : 'tests' }
RMTileTest >> testEquality [

	self assert: (RMTile suit: #pin number: 3) equals: (RMTile fromString: '3p').
	self assert: (RMTile suit: #pin number: 3) hash equals: (RMTile fromString: '3p') hash.
	self deny: (RMTile fromString: '3p') equals: (RMTile fromString: '3s')
]

{ #category : 'tests' }
RMTileTest >> testFromStringAndPrintString [

	self assert: (RMTile fromString: '5m') printString equals: '5m'.
	self assert: (RMTile fromString: '7z') printString equals: '7z'
]

{ #category : 'tests - errors' }
RMTileTest >> testFromStringWithUnknownSuitRaisesError [

	self should: [ RMTile fromString: '5x' ] raise: RMError
]

{ #category : 'tests' }
RMTileTest >> testHonorKinds [

	self assert: (RMTile fromString: '4z') isWind.
	self deny: (RMTile fromString: '5z') isWind.
	self assert: (RMTile fromString: '5z') isDragon.
	self deny: (RMTile fromString: '5p') isDragon.
	self assert: (RMTile fromString: '6z') isGreen.
	self assert: (RMTile fromString: '8s') isGreen.
	self deny: (RMTile fromString: '5s') isGreen
]

{ #category : 'tests - errors' }
RMTileTest >> testHonorNumberOutOfRangeRaisesError [

	self should: [ RMTile fromString: '8z' ] raise: RMError
]

{ #category : 'tests' }
RMTileTest >> testOrdering [

	self assert: (RMTile fromString: '9m') < (RMTile fromString: '1p').
	self assert: (RMTile fromString: '2s') < (RMTile fromString: '3s').
	self deny: (RMTile fromString: '1z') < (RMTile fromString: '9s')
]
