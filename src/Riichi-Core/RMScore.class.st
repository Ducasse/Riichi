"
I represent the value of a won hand: its yaku (name -> han), its yakuman, its fu and its dora, and whether the winner is the dealer and won by tsumo. From these I compute the han (`han`), the base points (`basePoints`) and the points paid (`points`, `paymentByDealer`, `paymentByNonDealer`).

## Examples

```
RMWin exampleScores
```

## Design Rationale

- Points follow the standard table: fu × 2^(han + 2), capped at mangan, then haneman, baiman, sanbaiman and counted yakuman from 6, 8, 11 and 13 han.
- Yakuman replace every other yaku and ignore dora and fu.
- `points` is the total the winner receives, before honba and riichi sticks, which belong to the game state rather than to the hand.

## Usage

`RMReading>>score` creates me and `RMWin>>score` keeps the best score. I am a plain record: my setters are there for my creator, and I should not be changed afterwards.
"
Class {
	#name : 'RMScore',
	#superclass : 'Object',
	#instVars : [
		'yaku',
		'yakuman',
		'fu',
		'doraCount',
		'isDealer',
		'isTsumo'
	],
	#category : 'Riichi-Core',
	#package : 'Riichi-Core'
}

{ #category : 'instances' }
RMScore class >> instanceDealerTsumo [

	<sampleInstance>
	^ self new
		  yaku: {
			  ('Riichi' -> 1).
			  ('Menzen Tsumo' -> 1) };
		  fu: 30;
		  isDealer: true;
		  isTsumo: true;
		  yourself
]

{ #category : 'points' }
RMScore >> basePoints [
	"Answer the base points: fu times 2 to the power han + 2, capped at mangan (2000), then the limit hands."

	| han |
	self isYakuman ifTrue: [ ^ 8000 * yakuman size ].
	han := self han.
	han >= 13 ifTrue: [ ^ 8000 ].
	han >= 11 ifTrue: [ ^ 6000 ].
	han >= 8 ifTrue: [ ^ 4000 ].
	han >= 6 ifTrue: [ ^ 3000 ].
	han >= 5 ifTrue: [ ^ 2000 ].
	^ fu * (2 raisedTo: han + 2) min: 2000
]

{ #category : 'accessing' }
RMScore >> doraCount [

	^ doraCount
]

{ #category : 'accessing' }
RMScore >> doraCount: anInteger [

	doraCount := anInteger
]

{ #category : 'accessing' }
RMScore >> fu [

	^ fu
]

{ #category : 'accessing' }
RMScore >> fu: anInteger [

	fu := anInteger
]

{ #category : 'accessing' }
RMScore >> han [
	"Answer the han of my yaku plus the dora, which count only once the hand has a yaku."

	^ (yaku inject: 0 into: [ :sum :each | sum + each value ]) + doraCount
]

{ #category : 'initialization' }
RMScore >> initialize [

	super initialize.
	yaku := #(  ).
	yakuman := #(  ).
	fu := 0.
	doraCount := 0.
	isDealer := false.
	isTsumo := false
]

{ #category : 'accessing' }
RMScore >> isDealer [

	^ isDealer
]

{ #category : 'accessing' }
RMScore >> isDealer: aBoolean [

	isDealer := aBoolean
]

{ #category : 'accessing' }
RMScore >> isTsumo [

	^ isTsumo
]

{ #category : 'accessing' }
RMScore >> isTsumo: aBoolean [

	isTsumo := aBoolean
]

{ #category : 'testing' }
RMScore >> isYakuman [

	^ yakuman isNotEmpty
]

{ #category : 'points' }
RMScore >> paymentByDealer [
	"Answer what the dealer pays when a non-dealer wins by tsumo."

	^ self roundUp: self basePoints * 2
]

{ #category : 'points' }
RMScore >> paymentByNonDealer [
	"Answer what each non-dealer pays on a tsumo: twice the base when the dealer wins, the base otherwise."

	^ self roundUp: self basePoints * (isDealer
		   ifTrue: [ 2 ]
		   ifFalse: [ 1 ])
]

{ #category : 'points' }
RMScore >> points [
	"Answer the total the winner receives, before honba and riichi sticks."

	isTsumo ifTrue: [
		^ isDealer
			  ifTrue: [ self paymentByNonDealer * 3 ]
			  ifFalse: [ self paymentByDealer + (self paymentByNonDealer * 2) ] ].
	^ self roundUp: self basePoints * (isDealer
		   ifTrue: [ 6 ]
		   ifFalse: [ 4 ])
]

{ #category : 'printing' }
RMScore >> printOn: aStream [

	self isYakuman
		ifTrue: [ aStream nextPutAll: 'Yakuman' ]
		ifFalse: [
			aStream
				print: self han;
				nextPutAll: ' han ';
				print: fu;
				nextPutAll: ' fu' ].
	aStream
		nextPutAll: ': ';
		print: self points
]

{ #category : 'points' }
RMScore >> roundUp: points [
	"Payments are rounded up to the next 100."

	^ (points / 100) ceiling * 100
]

{ #category : 'accessing' }
RMScore >> yaku [
	"Answer my yaku as name -> han associations."

	^ yaku
]

{ #category : 'accessing' }
RMScore >> yaku: aCollection [

	yaku := aCollection asArray
]

{ #category : 'accessing' }
RMScore >> yakuNames [
	"Answer the names of the yaku that count: yakuman replace every other yaku."

	^ self isYakuman
		  ifTrue: [ yakuman ]
		  ifFalse: [ yaku collect: [ :each | each key ] ]
]

{ #category : 'accessing' }
RMScore >> yakuman [
	"Answer the names of my yakuman, empty for an ordinary hand."

	^ yakuman
]

{ #category : 'accessing' }
RMScore >> yakuman: aCollection [

	yakuman := aCollection asArray
]
