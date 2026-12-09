"
I describe how to load the Riichi Mahjong project with Metacello: its packages, the order they need, and the Bloc project its graphical view depends on.

## Examples

```
Metacello new
	baseline: 'Riichi';
	repository: 'github://Ducasse/Riichi:main/src';
	load
```

## Design Rationale

- The model (`Riichi-Core`) depends on no other project. Only the view (`Riichi-Bloc`) needs Bloc, so the `Core` group loads the model and its tests without Bloc.
- Bloc is loaded from the `dev` branch of pharo-graphics/Bloc, the closest to the Bloc the view was written against in Pharo 15. Pin it to a tag once one is known to load in Pharo 15.

## Usage

Groups: `Core` (model and its tests), `UI` (Bloc view and its tests), `default` (both).
"
Class {
	#name : 'BaselineOfRiichi',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfRiichi',
	#package : 'BaselineOfRiichi'
}

{ #category : 'baselines' }
BaselineOfRiichi >> baseline: spec [

	<baseline>
	spec for: #common do: [
		self bloc: spec.
		spec
			package: 'Riichi-Core';
			package: 'Riichi-Tests' with: [ spec requires: #( 'Riichi-Core' ) ];
			package: 'Riichi-Bloc' with: [ spec requires: #( 'Riichi-Core' 'Bloc' ) ];
			package: 'Riichi-Bloc-Tests' with: [ spec requires: #( 'Riichi-Bloc' ) ].
		spec
			group: 'Core' with: #( 'Riichi-Core' 'Riichi-Tests' );
			group: 'UI' with: #( 'Riichi-Bloc' 'Riichi-Bloc-Tests' );
			group: 'default' with: #( 'Core' 'UI' ) ]
]

{ #category : 'dependencies' }
BaselineOfRiichi >> bloc: spec [

	spec baseline: 'Bloc' with: [ spec repository: 'github://pharo-graphics/Bloc:dev/src' ]
]
