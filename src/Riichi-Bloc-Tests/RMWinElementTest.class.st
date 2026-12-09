Class {
	#name : 'RMWinElementTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Bloc-Tests',
	#package : 'Riichi-Bloc-Tests'
}

{ #category : 'tests' }
RMWinElementTest >> testShowsHandYakuAndPoints [

	| element |
	element := RMWinElement win: RMWin instancePinfuTsumo.
	self assert: element handElement tileElements size equals: 14.
	self
	assertCollection: element texts
	includesAll: #( 'Pinfu' 'Menzen Tsumo' 'Tanyao' '3 han 20 fu' '2700' 'Dealer pays 1300, others 700 each' )
]

{ #category : 'tests' }
RMWinElementTest >> testYakumanShowsNoFu [

	| element |
	element := RMWinElement win: (RMWin hand: RMHand instanceThirteenOrphans winningTile: (RMTile fromString: '7z')).
	self assertCollection: element texts includesAll: #( 'Kokushi Musou' 'Yakuman' '32000' ).
	element texts do: [ :each | self deny: (each includesSubstring: 'fu') ]
]
