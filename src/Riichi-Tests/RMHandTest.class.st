Class {
	#name : 'RMHandTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Tests',
	#package : 'Riichi-Tests'
}

{ #category : 'tests' }
RMHandTest >> testDecompositionsListEverySplit [
	"111222333m reads as three triplets or three runs: two splits, each a pair and four melds."

	| decompositions |
	decompositions := (RMHand fromString: '111222333m45699p') decompositions.
	self
		assertCollection: (decompositions collect: [ :each | each printString ])
		hasSameElements: #( 'an Array(99p 111m 222m 333m 456p)' 'an Array(99p 123m 123m 123m 456p)' )
]

{ #category : 'tests' }
RMHandTest >> testFromStringSortsTiles [

	self assert: (RMHand fromString: '321m1z') printString equals: '123m1z'
]

{ #category : 'tests - errors' }
RMHandTest >> testFromStringWithoutSuitLetterRaisesError [

	self should: [ RMHand fromString: '123m45' ] raise: RMError
]

{ #category : 'tests' }
RMHandTest >> testHonorsDoNotFormRuns [

	self deny: (RMHand fromString: '123z456p789s111m55s') isWinning
]

{ #category : 'tests' }
RMHandTest >> testIncompleteHandIsNotWinning [

	self deny: (RMHand fromString: '123m456p789s111z') isWinning
]

{ #category : 'tests' }
RMHandTest >> testNonWinningHand [

	self deny: (RMHand fromString: '123m456p789s11123z') isWinning
]

{ #category : 'tests' }
RMHandTest >> testSevenPairs [

	self assert: (RMHand fromString: '1133m5577p99s1122z') isWinning
]

{ #category : 'tests' }
RMHandTest >> testSevenPairsNeedDistinctPairs [

	self deny: (RMHand fromString: '1111m5577p99s1122z') isSevenPairs
]

{ #category : 'tests' }
RMHandTest >> testStandardWinningHand [

	self assert: (RMHand fromString: '123m456p789s11122z') isWinning
]

{ #category : 'tests' }
RMHandTest >> testThirteenOrphans [

	self assert: (RMHand fromString: '19m19p19s12345677z') isWinning
]

{ #category : 'tests' }
RMHandTest >> testWinningHandNeedsSplitChoice [
	"111222333m can be read as three triplets or three runs: both must be tried."

	self assert: (RMHand fromString: '111222333m45699p') isWinning
]
