Class {
	#name : 'RMWinTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Tests',
	#package : 'Riichi-Tests'
}

{ #category : 'tests' }
RMWinTest >> testBigThreeDragons [

	| score |
	score := (self win: '123m99p555666777z' on: '9p') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Daisangen' ).
	self assert: score points equals: 32000
]

{ #category : 'tests' }
RMWinTest >> testClosedWaitIsNotPinfu [
	"Winning on 3m fills the middle of 234m: the closed wait adds 2 fu and rules out pinfu."

	| score |
	score := (self win: '234567m345p55678s' on: '3m') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Tanyao' ).
	self assert: score fu equals: 40.
	self assert: score points equals: 1300
]

{ #category : 'tests' }
RMWinTest >> testDragonTriplet [

	| score |
	score := (self win: '234m456p55678s777z' on: '4m') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Yakuhai: Red Dragon' ).
	self assert: score fu equals: 40.
	self assert: score points equals: 1300
]

{ #category : 'tests' }
RMWinTest >> testFourConcealedTripletsOnTsumo [

	self
		assertCollection: ((self win: '111m222p333444s55z' on: '5z')
			 beTsumo;
			 score) yakuNames
		hasSameElements: #( 'Suuankou' )
]

{ #category : 'tests' }
RMWinTest >> testFullStraightHalfFlush [
	"Full straight (2), half flush (3) and the East triplet as round wind (1): 6 han, a haneman."

	| score |
	score := (self win: '123456789m11122z' on: '9m') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Ittsu' 'Honitsu' 'Yakuhai: Round Wind' ).
	self assert: score points equals: 12000
]

{ #category : 'tests - errors' }
RMWinTest >> testHandWithoutYakuRaisesError [
	"All runs and a two-sided wait, but the East pair is a value pair, so no pinfu, and won by ron: no yaku."

	self should: [ (self win: '123456m456p789s11z' on: '1m') score ] raise: RMError
]

{ #category : 'tests - errors' }
RMWinTest >> testIncompleteHandRaisesError [

	self should: [ (self win: '123m456p789s11123z' on: '1m') score ] raise: RMError
]

{ #category : 'tests' }
RMWinTest >> testMixedTripleRunWithTerminals [
	"Junchan replaces chanta: every meld and the pair hold a terminal and there are no honors."

	| score |
	score := (self win: '11123m123p123999s' on: '2p') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Sanshoku Doujun' 'Junchan' ).
	self assert: score points equals: 8000
]

{ #category : 'tests' }
RMWinTest >> testNineGates [

	self assertCollection: (self win: '11123455678999m' on: '5m') score yakuNames hasSameElements: #( 'Chuuren Poutou' )
]

{ #category : 'tests' }
RMWinTest >> testPinfuRon [

	| score |
	score := (self win: '234567m345p55678s' on: '2m') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Pinfu' 'Tanyao' ).
	self assert: score fu equals: 30.
	self assert: score points equals: 2000
]

{ #category : 'tests' }
RMWinTest >> testPinfuTsumo [
	"A two-sided wait on 2m, all runs, a plain pair, all simples: 3 han 20 fu, paid 1300 by the dealer and 700 by each other player."

	| score |
	score := (self win: '234567m345p55678s' on: '2m')
		         beTsumo;
		         score.
	self assertCollection: score yakuNames hasSameElements: #( 'Menzen Tsumo' 'Pinfu' 'Tanyao' ).
	self assert: score fu equals: 20.
	self assert: score points equals: 2700
]

{ #category : 'tests' }
RMWinTest >> testRiichiAndDora [
	"Tanyao, riichi and two dora make 4 han; with 40 fu that reaches a mangan."

	| score |
	score := (self win: '234567m345p55678s' on: '3m')
		         beRiichi;
		         doraCount: 2;
		         score.
	self assertCollection: score yakuNames hasSameElements: #( 'Riichi' 'Tanyao' ).
	self assert: score han equals: 4.
	self assert: score points equals: 8000
]

{ #category : 'tests' }
RMWinTest >> testRonOnTripletOpensIt [
	"Winning on another player's 1m completes 111m with a discard: that triplet is not concealed, so only three are."

	| score |
	score := (self win: '111m222p333444s55z' on: '1m') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Sanankou' 'Toitoi' ).
	self assert: score fu equals: 50.
	self assert: score points equals: 8000
]

{ #category : 'tests' }
RMWinTest >> testSevenPairs [

	| score |
	score := (self win: '1133m5577p99s1122z' on: '9s') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Chiitoitsu' ).
	self assert: score fu equals: 25.
	self assert: score points equals: 1600
]

{ #category : 'tests' }
RMWinTest >> testThirteenOrphansDealer [

	| score |
	score := (self win: '19m19p19s12345677z' on: '7z')
		         seatWind: (RMTile fromString: '1z');
		         score.
	self assertCollection: score yakuNames hasSameElements: #( 'Kokushi Musou' ).
	self assert: score points equals: 48000
]

{ #category : 'tests' }
RMWinTest >> testTwoDoubleRunsBeatSevenPairs [
	"112233m556677p99s also reads as seven pairs, but ryanpeikou (3 han, 40 fu) is worth more."

	| score |
	score := (self win: '112233m556677p99s' on: '9s') score.
	self assertCollection: score yakuNames hasSameElements: #( 'Ryanpeikou' ).
	self assert: score points equals: 5200
]

{ #category : 'tests - errors' }
RMWinTest >> testWinningTileNotInHandRaisesError [

	self should: [ self win: '123m456p789s11122z' on: '5s' ] raise: RMError
]

{ #category : 'tests' }
RMWinTest >> win: handString on: tileString [

	^ RMWin hand: (RMHand fromString: handString) winningTile: (RMTile fromString: tileString)
]
