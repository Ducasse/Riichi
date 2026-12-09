"
I am the Bloc score card of an `RMWin`: the hand with its winning tile set apart (an `RMHandElement`), one line per yaku with its han, the dora, the total han and fu, the points, and who pays them.

## Examples

```
RMWinElement exampleScoreCards
```

## Design Rationale

- I ask the win for its `RMScore` once, when given the win (`win:`), and build plain Bloc children from it: I do not follow later changes to the win.
- For a yakuman I list the yakuman and leave out han and fu, which no longer count.

## Usage

Create me with `RMWinElement class>>win:` and add me to a space. `texts` answers the strings I display, in order.
"
Class {
	#name : 'RMWinElement',
	#superclass : 'BlElement',
	#instVars : [
		'win',
		'handElement'
	],
	#category : 'Riichi-Bloc',
	#package : 'Riichi-Bloc'
}

{ #category : 'examples' }
RMWinElement class >> exampleScoreCards [
	"Two score cards side by side: a pinfu tsumo and a riichi seven pairs with two dora."

	<example>
	| board |
	board := BlElement new
		         layout: (BlLinearLayout horizontal cellSpacing: 16);
		         padding: (BlInsets all: 16);
		         background: (Color r: 0.1 g: 0.35 b: 0.25);
		         constraintsDo: [ :c |
			         c horizontal fitContent.
			         c vertical fitContent ];
		         yourself.
	board addChild: self instancePinfuTsumo.
	board addChild: (self win: RMWin instanceRiichiWithDora).
	^ board openInSpace
]

{ #category : 'instances' }
RMWinElement class >> instancePinfuTsumo [

	<sampleInstance>
	^ self win: RMWin instancePinfuTsumo
]

{ #category : 'instance creation' }
RMWinElement class >> win: aWin [

	^ self new
		  win: aWin;
		  yourself
]

{ #category : 'private' }
RMWinElement >> addLine: aName value: aString [
	"Add a row with aName on the left and aString on the right."

	self addChild: (BlElement new
		 layout: (BlLinearLayout horizontal cellSpacing: 12);
		 constraintsDo: [ :c |
			 c horizontal matchParent.
			 c vertical fitContent ];
		 addChild: ((self textElement: aName size: 13 bold: false) constraintsDo: [ :c | c horizontal matchParent ]);
		 addChild: (self textElement: aString size: 13 bold: false);
		 yourself)
]

{ #category : 'accessing' }
RMWinElement >> handElement [

	^ handElement
]

{ #category : 'initialization' }
RMWinElement >> initialize [

	super initialize.
	self
		layout: (BlLinearLayout vertical cellSpacing: 6);
		padding: (BlInsets all: 12);
		background: Color white;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ]
]

{ #category : 'private' }
RMWinElement >> paymentsOf: aScore [

	aScore isTsumo ifFalse: [ ^ 'Paid by the discarder' ].
	aScore isDealer ifTrue: [ ^ 'Each player pays ' , aScore paymentByNonDealer printString ].
	^ 'Dealer pays {1}, others {2} each' format: {
		  aScore paymentByDealer.
		  aScore paymentByNonDealer }
]

{ #category : 'private' }
RMWinElement >> textElement: aString size: aNumber bold: aBoolean [

	| text |
	text := aString asRopedText
		        fontSize: aNumber;
		        foreground: Color black.
	aBoolean ifTrue: [ text bold ].
	^ BlTextElement new text: text
]

{ #category : 'accessing' }
RMWinElement >> texts [
	"Answer the strings of all my texts, in display order."

	| texts |
	texts := OrderedCollection new.
	self allChildrenDepthFirstDo: [ :each | each isTextElement ifTrue: [ texts add: each text asString ] ].
	^ texts
]

{ #category : 'accessing' }
RMWinElement >> win [

	^ win
]

{ #category : 'accessing' }
RMWinElement >> win: aWin [
	"Show aWin: its hand, then one line per yaku, the han and fu, and the points."

	| score |
	win := aWin.
	score := aWin score.
	self removeChildren.
	handElement := RMHandElement hand: aWin hand winningTile: aWin winningTile.
	self addChild: handElement.
	score isYakuman
		ifTrue: [ score yakuman do: [ :each | self addLine: each value: 'Yakuman' ] ]
		ifFalse: [
			score yaku do: [ :each | self addLine: each key value: ('{1} han' format: { each value }) ].
			score doraCount > 0 ifTrue: [ self addLine: 'Dora' value: ('{1} han' format: { score doraCount }) ].
			self addChild: (self
				 textElement: ('{1} han {2} fu' format: {
					  score han.
					  score fu })
				 size: 13
				 bold: true) ].
	self addChild: (self textElement: score points printString size: 26 bold: true).
	self addChild: (self textElement: (self paymentsOf: score) size: 11 bold: false)
]
