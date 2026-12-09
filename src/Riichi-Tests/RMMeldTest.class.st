Class {
	#name : 'RMMeldTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Tests',
	#package : 'Riichi-Tests'
}

{ #category : 'tests' }
RMMeldTest >> testPrintString [

	self assert: (RMMeld run: (RMTile fromString: '1m')) printString equals: '123m'.
	self assert: (RMMeld triplet: (RMTile fromString: '7z')) printString equals: '777z'.
	self assert: (RMMeld pair: (RMTile fromString: '5s')) printString equals: '55s'
]

{ #category : 'tests - errors' }
RMMeldTest >> testRunOfHonorRaisesError [

	self should: [ RMMeld run: (RMTile fromString: '1z') ] raise: RMError
]

{ #category : 'tests - errors' }
RMMeldTest >> testRunStartingAtEightRaisesError [

	self should: [ RMMeld run: (RMTile fromString: '8m') ] raise: RMError
]

{ #category : 'tests' }
RMMeldTest >> testTiles [

	self
		assert: (RMMeld run: (RMTile fromString: '7p')) tiles
		equals: ({ '7p'. '8p'. '9p' } collect: [ :each | RMTile fromString: each ])
]
