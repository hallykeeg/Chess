Class {
	#name : 'MyPiece',
	#superclass : 'Object',
	#instVars : [
		'color',
		'square',
		'nextSquare'
	],
	#category : 'Myg-Chess-Core',
	#package : 'Myg-Chess-Core'
}

{ #category : 'constants' }
MyPiece class >> black [

	^ self new
		  color: Color black;
		  yourself
]

{ #category : 'constants' }
MyPiece class >> white [

	^ self new
		  color: Color white;
		  yourself
]

{ #category : 'as yet unclassified' }
MyPiece >> attackingSquares [

	"^ self legalTargetSquares"
	^ self targetSquaresLegal: true.
]

{ #category : 'path commands' }
MyPiece >> board [

	^ square board
]

{ #category : 'rendering' }
MyPiece >> collectSquares: aBlock [

	^ self collectSquares: aBlock legal: false
]

{ #category : 'rendering' }
MyPiece >> collectSquares: aBlock legal: shouldBeLegal [

	^ self collectSquares: aBlock while: [ :aSquare |
		  aSquare notNil and: [ shouldBeLegal ==> aSquare hasPiece not ] ]
]

{ #category : 'rendering' }
MyPiece >> collectSquares: collectBlock while: untilBlock [

	| targets next |
	targets := OrderedCollection new.

	"Collect up right"
	next := nextSquare isNil ifTrue: [ square ] ifFalse: [nextSquare ].
	[ untilBlock value: (next := collectBlock value: next) ]
		whileTrue: [ targets add: next ].

	"If we can it the next piece, then add it too"
	(next notNil and: [ next contents color ~= color ]) ifTrue: [ targets add: next ].

	^ targets
]

{ #category : 'accessing' }
MyPiece >> color [

	^ color
]

{ #category : 'accessing' }
MyPiece >> color: aColor [

	color := aColor
]

{ #category : 'rendering' }
MyPiece >> defendingSquares [
"Returns squares where piece would kill opponent that could threaten the king"
| projectedSquares|

^ self initialLegalTargets select: [ :initial | 
    "Simulate moving the piece to the square 'initial'"
    "and Get the projected squares after the move"
    projectedSquares := self simulateMoveTo: initial .

    "Check if the projected squares have a common element with 'nextDecisiveSquares'"
    ( (self potentialCheckSquares: self myKing )  intersection: projectedSquares) isNotEmpty.
].
]

{ #category : 'rendering' }
MyPiece >> defendingSquares: king [
"Returns squares where piece would kill opponent that could threaten the king"
| projectedSquares|

^ self initialLegalTargets select: [ :initial | 
    "Simulate moving the piece to the square 'initial'"
    "and Get the projected squares after the move"
    projectedSquares := self simulateMoveTo: initial .

    "Check if the projected squares have a common element with 'nextDecisiveSquares'"
    ( (self potentialCheckSquares: king)  intersection: projectedSquares) isNotEmpty.
].
]

{ #category : 'rendering' }
MyPiece >> downFile [

	^ self downFileLegal: false
]

{ #category : 'rendering' }
MyPiece >> downFileLegal: aBoolean [

	^ self collectSquares: [ :aSquare | aSquare down ] legal: aBoolean
]

{ #category : 'rendering' }
MyPiece >> downLeftDiagonal [

	^ self downLeftDiagonalLegal: false
]

{ #category : 'rendering' }
MyPiece >> downLeftDiagonalLegal: aBoolean [

	^ self
		  collectSquares: [ :aSquare | aSquare down ifNotNil: #left ]
		  legal: aBoolean
]

{ #category : 'rendering' }
MyPiece >> downRightDiagonal [

	^ self downRightDiagonalLegal: false
]

{ #category : 'rendering' }
MyPiece >> downRightDiagonalLegal: aBoolean [

	^ self
		  collectSquares: [ :aSquare | aSquare down ifNotNil: #right ]
		  legal: aBoolean
]

{ #category : 'accessing' }
MyPiece >> id [

	^ 'Q'
]

{ #category : 'rendering' }
MyPiece >> initialLegalTargets [

	^ self targetSquaresLegal: true.
]

{ #category : 'testing' }
MyPiece >> isKing [
	
	^ false
]

{ #category : 'testing' }
MyPiece >> isPiece [
	
	^ true
]

{ #category : 'testing' }
MyPiece >> isWhite [
	
	^ color isBlack not
]

{ #category : 'accessing' }
MyPiece >> killAttackerSquares [
^ self opponentPieces select: [ :opponent | 
    opponent attackingSquares includes: self myKing square
] thenCollect: [ :opponent | opponent square ].
]

{ #category : 'accessing' }
MyPiece >> killAttackerSquares: aKing [
^ self opponentPieces select: [ :opponent | 
    opponent attackingSquares includes: aKing square
] thenCollect: [ :opponent | opponent square ].
]

{ #category : 'rendering' }
MyPiece >> leftFile [

	^ self leftFileLegal: false
]

{ #category : 'rendering' }
MyPiece >> leftFileLegal: aBoolean [

	^ self collectSquares: [ :aSquare | aSquare left ] legal: aBoolean
]

{ #category : 'path commands' }
MyPiece >> legalTargetSquares [
"king is in check , only authorize my pieces to move on squares that capture the attacker, block the attack"

|allowedSquares  allSquares|

allowedSquares := self initialLegalTargets select: [ :s | 
	(self myKing fatalSquares includes: s) or: [self killAttackerSquares includes: s]. ].

allSquares := (allowedSquares ,  (self defendingSquares) ) asOrderedCollection . 

 ^ self myKingIsInCheck ifTrue: [ allSquares ]
	ifFalse: [ self initialLegalTargets ] 





]

{ #category : 'path commands' }
MyPiece >> moveTo: aSquare [

	(self legalTargetSquares includes: aSquare) ifFalse: [ ^ self ].

	square emptyContents.
	square := aSquare.
	aSquare contents: self
]

{ #category : 'testing' }
MyPiece >> myKing [

	^ (self square board) kingFor: (self color).
]

{ #category : 'testing' }
MyPiece >> myKingIsInCheck [

	^ (self myKing ) isInCheck.
]

{ #category : 'accessing' }
MyPiece >> nextSquare [
	^ nextSquare 
]

{ #category : 'accessing' }
MyPiece >> nextSquare: aSquare [
	nextSquare :=  aSquare 
]

{ #category : 'accessing' }
MyPiece >> opponentPieces [

	^ self board pieces select: [ :e |
		  e notNil and: [ e color = color negated ] ]
]

{ #category : 'rendering' }
MyPiece >> potentialCheckSquares: king [

|nextDecisiveSquares|

nextDecisiveSquares := OrderedCollection new.

self opponentPieces do: [ :opponent | 
    | hypoSquares tempDecisiveSquares |
    
    "Opponent attackingSquares"
    hypoSquares := opponent attackingSquares.

    tempDecisiveSquares := hypoSquares select: [ :hsquare | 
        | projectedOpponentSquares |
        
        "Simulate opponent move"
        projectedOpponentSquares := opponent simulateMoveTo: hsquare .
       
        "Check if square is critical for the King safety"
        projectedOpponentSquares anySatisfy: [ :ps | 
				(ps isNil not) and:[ (ps samePositionAs: king square) 
             or: [ king attackingSquares anySatisfy: [ :ks | ks isNil not and: [ ks samePositionAs: ps ]  ] ] ].
        ].
    ].
    nextDecisiveSquares addAll: tempDecisiveSquares.
].

^ nextDecisiveSquares asSet asOrderedCollection.



nextDecisiveSquares := nextDecisiveSquares asSet asOrderedCollection.  

]

{ #category : 'rendering' }
MyPiece >> renderPieceOnBlackSquare [

	^ 'x'.
]

{ #category : 'rendering' }
MyPiece >> renderPieceOnWhiteSquare [

	^ 'z'.
]

{ #category : 'rendering' }
MyPiece >> rightFile [

	^ self rightFileLegal: false
]

{ #category : 'rendering' }
MyPiece >> rightFileLegal: aBoolean [

	^ self collectSquares: [ :aSquare | aSquare right ] legal: aBoolean
]

{ #category : 'as yet unclassified' }
MyPiece >> simulateMoveTo: hsquare [
	|projectedSquares|
	"Simulate a move from an hypothetical square to get hyptothecial attacking squares"
    self nextSquare: hsquare.
    projectedSquares := self attackingSquares.
    self nextSquare: nil.
	^projectedSquares .
]

{ #category : 'accessing' }
MyPiece >> square [
	^ square
]

{ #category : 'accessing' }
MyPiece >> square: aMyChessSquare [ 
	
	square := aMyChessSquare
]

{ #category : 'rendering' }
MyPiece >> targetSquares [

	^ self targetSquaresLegal: false
]

{ #category : 'rendering' }
MyPiece >> targetSquaresLegal: aBoolean [

	self subclassResponsibility
]

{ #category : 'rendering' }
MyPiece >> upFile [

	^ self upFileLegal: false
]

{ #category : 'rendering' }
MyPiece >> upFileLegal: aBoolean [

	^ self collectSquares: [ :aSquare | aSquare up ] legal: aBoolean
]

{ #category : 'rendering' }
MyPiece >> upLeftDiagonal [

	^ self upLeftDiagonalLegal: false
]

{ #category : 'rendering' }
MyPiece >> upLeftDiagonalLegal: aBoolean [

	^ self collectSquares: [ :aSquare | aSquare up ifNotNil: #left ] legal: aBoolean
]

{ #category : 'rendering' }
MyPiece >> upRightDiagonal [

	^ self upRightDiagonalLegal: false
]

{ #category : 'rendering' }
MyPiece >> upRightDiagonalLegal: aBoolean [

	^ self
		  collectSquares: [ :aSquare | aSquare up ifNotNil: #right ]
		  legal: aBoolean
]
