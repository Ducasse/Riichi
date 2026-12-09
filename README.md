# Riichi

A Riichi Mahjong model for Pharo: tiles, wall, hands, winning-hand detection and scoring (yaku, han, fu and points), with a Bloc view of tiles, hands and score cards.

## Loading

```smalltalk
Metacello new
	baseline: 'Riichi';
	repository: 'github://Ducasse/Riichi:main/src';
	load
```

Groups: `Core` (model and tests, no Bloc), `UI` (Bloc view and tests), `default` (both).

## Example

```smalltalk
(RMWin hand: (RMHand fromString: '234567m345p55678s') winningTile: (RMTile fromString: '2m'))
	beTsumo;
	score. "3 han 20 fu: 2700"

RMWinElement exampleScoreCards.
```
