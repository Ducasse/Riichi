Class {
	#name : 'RMTileElementTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Bloc-Tests',
	#package : 'Riichi-Bloc-Tests'
}

{ #category : 'tests' }
RMTileElementTest >> testFaceOfNumberedTile [

	| element |
	element := RMTileElement tile: (RMTile fromString: '5m').
	self assert: element faceText equals: '5'.
	self assert: element suitLabel equals: 'man'
]

{ #category : 'tests' }
RMTileElementTest >> testFaceOfWind [

	| element |
	element := RMTileElement tile: (RMTile fromString: '3z').
	self assert: element faceText equals: 'W'.
	self assert: element suitLabel equals: 'wind'
]

{ #category : 'tests' }
RMTileElementTest >> testRenderingHasTileExtentAndFaceColor [
	"The tile renders at its fixed extent on a cream face, and its number is drawn in its suit color."

	| element form |
	element := RMTileElement tile: (RMTile fromString: '8m').
	form := element asForm.
	self assert: form extent equals: RMTileElement tileExtent.
	self assert: ((form colorAt: 8 @ 8) diff: RMTileElement faceBackground) < 0.05.
	self assert:
		(((0 to: form width - 1) flatCollect: [ :x | (0 to: form height - 1) collect: [ :y | form colorAt: x @ y ] ]) anySatisfy: [
			 :each | (each diff: element faceColor) < 0.1 ])
]

{ #category : 'tests' }
RMTileElementTest >> testSuitsHaveDistinctColors [

	self
		assert: (#( '1m' '1p' '1s' '1z' ) collect: [ :each | (RMTileElement tile: (RMTile fromString: each)) faceColor ] as: Set) size
		equals: 4
]

{ #category : 'tests' }
RMTileElementTest >> testWhiteDragonHasEmptyFace [

	| element |
	element := RMTileElement tile: (RMTile fromString: '5z').
	self assertEmpty: element faceText.
	self assert: element suitLabel equals: 'dragon'
]
