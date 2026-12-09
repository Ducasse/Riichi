"
I am the Bloc view of one `RMTile`: a cream tile face with a big number or letter in the color of the suit and a small suit label below it. Characters are red, circles blue, bamboos green, winds black (E, S, W, N); the green and red dragons show G and R, and the white dragon an empty blue frame, as on real tiles.

## Examples

```
RMTileElement exampleAllKinds
```

## Design Rationale

- The faces are drawn with text and borders only, so they need no image files nor fonts with CJK glyphs.
- `faceText`, `faceColor` and `suitLabel` answer what the face shows, so tests can check it without rendering.

## Usage

`RMHandElement` creates me with `RMTileElement class>>tile:` and sends `beHighlighted` to the winning tile. I have a fixed extent (`RMTileElement class>>tileExtent`).
"
Class {
	#name : 'RMTileElement',
	#superclass : 'BlElement',
	#instVars : [
		'tile',
		'isHighlighted'
	],
	#category : 'Riichi-Bloc',
	#package : 'Riichi-Bloc'
}

{ #category : 'examples' }
RMTileElement class >> exampleAllKinds [
	"The 34 kinds of tiles, one row per suit: characters, circles, bamboos, then winds and dragons."

	<example>
	| board |
	board := BlElement new
		         layout: (BlLinearLayout vertical cellSpacing: 6);
		         padding: (BlInsets all: 10);
		         background: Color white;
		         constraintsDo: [ :c |
			         c horizontal fitContent.
			         c vertical fitContent ];
		         yourself.
	RMTile suits do: [ :suit |
		board addChild: (RMHandElement new
			 showTiles: (RMTile allKinds select: [ :each | each suit = suit ]);
			 yourself) ].
	^ board openInSpace
]

{ #category : 'accessing' }
RMTileElement class >> faceBackground [

	^ Color r: 0.98 g: 0.96 b: 0.88
]

{ #category : 'instances' }
RMTileElement class >> instanceFiveOfCircles [

	<sampleInstance>
	^ self tile: RMTile instanceFiveOfCircles
]

{ #category : 'instance creation' }
RMTileElement class >> tile: aTile [

	^ self new
		  tile: aTile;
		  yourself
]

{ #category : 'accessing' }
RMTileElement class >> tileExtent [

	^ 36 @ 50
]

{ #category : 'operations' }
RMTileElement >> beHighlighted [
	"Mark me as the winning tile with a thick orange border."

	isHighlighted := true.
	self border: (BlBorder paint: Color orange width: 3)
]

{ #category : 'accessing' }
RMTileElement >> faceColor [
	"Characters are red, circles blue, bamboos green and winds black; each dragon takes the color of its suit."

	| red blue green |
	red := Color r: 0.75 g: 0.1 b: 0.1.
	blue := Color r: 0.1 g: 0.3 b: 0.7.
	green := Color r: 0.1 g: 0.5 b: 0.2.
	tile suit = #man ifTrue: [ ^ red ].
	tile suit = #pin ifTrue: [ ^ blue ].
	tile suit = #sou ifTrue: [ ^ green ].
	tile isWind ifTrue: [ ^ Color black ].
	^ {
		  blue.
		  green.
		  red } at: tile number - 4
]

{ #category : 'accessing' }
RMTileElement >> faceText [
	"Answer the big text on my face: the number, the wind letter, G or R for dragons. The white dragon shows an empty frame instead."

	tile isHonor ifFalse: [ ^ tile number printString ].
	tile isWind ifTrue: [ ^ #( 'E' 'S' 'W' 'N' ) at: tile number ].
	^ #( '' 'G' 'R' ) at: tile number - 4
]

{ #category : 'initialization' }
RMTileElement >> initialize [

	super initialize.
	isHighlighted := false.
	self
		extent: self class tileExtent;
		background: self class faceBackground;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 5);
		border: (BlBorder paint: Color gray width: 1);
		layout: (BlLinearLayout vertical alignCenter cellSpacing: 2);
		padding: (BlInsets all: 4)
]

{ #category : 'accessing' }
RMTileElement >> isHighlighted [

	^ isHighlighted
]

{ #category : 'private' }
RMTileElement >> newFaceElement [

	self faceText ifEmpty: [
		^ BlElement new
			  extent: 18 @ 24;
			  background: Color transparent;
			  border: (BlBorder paint: self faceColor width: 2);
			  yourself ].
	^ BlTextElement new text: (self faceText asRopedText
		   fontSize: 22;
		   bold;
		   foreground: self faceColor)
]

{ #category : 'accessing' }
RMTileElement >> suitLabel [

	tile isHonor ifFalse: [ ^ tile suit asString ].
	^ tile isWind
		  ifTrue: [ 'wind' ]
		  ifFalse: [ 'dragon' ]
]

{ #category : 'accessing' }
RMTileElement >> tile [

	^ tile
]

{ #category : 'accessing' }
RMTileElement >> tile: aTile [

	tile := aTile.
	self removeChildren.
	self addChild: self newFaceElement.
	self addChild: (BlTextElement new text: (self suitLabel asRopedText
		  fontSize: 9;
		  foreground: self faceColor))
]
