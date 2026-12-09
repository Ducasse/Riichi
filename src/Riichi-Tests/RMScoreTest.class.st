Class {
	#name : 'RMScoreTest',
	#superclass : 'TestCase',
	#category : 'Riichi-Tests',
	#package : 'Riichi-Tests'
}

{ #category : 'tests' }
RMScoreTest >> scoreHan: han fu: fu [

	^ RMScore new
		  yaku: { ('Test' -> han) };
		  fu: fu;
		  yourself
]

{ #category : 'tests' }
RMScoreTest >> testDealerTsumoPayments [

	| score |
	score := (self scoreHan: 2 fu: 30)
		         isDealer: true;
		         isTsumo: true;
		         yourself.
	self assert: score paymentByNonDealer equals: 1000.
	self assert: score points equals: 3000
]

{ #category : 'tests' }
RMScoreTest >> testDoraAddHan [

	self
		assert: ((self scoreHan: 1 fu: 30)
			 doraCount: 3;
			 han)
		equals: 4.
	self
		assert: ((self scoreHan: 1 fu: 30)
			 doraCount: 3;
			 points)
		equals: 7700
]

{ #category : 'tests' }
RMScoreTest >> testFourHanThirtyFuRon [

	self assert: (self scoreHan: 4 fu: 30) points equals: 7700.
	self
		assert: ((self scoreHan: 4 fu: 30)
			 isDealer: true;
			 points)
		equals: 11600
]

{ #category : 'tests' }
RMScoreTest >> testLimitHands [

	self assert: (self scoreHan: 3 fu: 70) points equals: 8000.
	self assert: (self scoreHan: 5 fu: 30) points equals: 8000.
	self assert: (self scoreHan: 6 fu: 30) points equals: 12000.
	self assert: (self scoreHan: 8 fu: 30) points equals: 16000.
	self assert: (self scoreHan: 11 fu: 30) points equals: 24000.
	self assert: (self scoreHan: 13 fu: 30) points equals: 32000
]

{ #category : 'tests' }
RMScoreTest >> testNonDealerTsumoPayments [

	| score |
	score := (self scoreHan: 1 fu: 30)
		         isTsumo: true;
		         yourself.
	self assert: score paymentByDealer equals: 500.
	self assert: score paymentByNonDealer equals: 300.
	self assert: score points equals: 1100
]

{ #category : 'tests' }
RMScoreTest >> testOneHanThirtyFuRon [

	self assert: (self scoreHan: 1 fu: 30) points equals: 1000
]

{ #category : 'tests' }
RMScoreTest >> testYakumanIgnoresHanAndDora [

	| score |
	score := RMScore new
		         yakuman: #( 'Daisangen' );
		         doraCount: 2;
		         isDealer: true;
		         yourself.
	self assert: score points equals: 48000
]
