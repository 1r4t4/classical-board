class_name PulaCelaJumps
extends RefCounted
## Step and jump geometry of Pula-Cela.
##
## A step goes to an empty neighbouring square. A jump goes over a piece on
## a neighbouring square and lands on the empty square right behind it, in
## the same direction. Pieces are never captured.


## Returns the empty squares one step away from [param from_coord], in any
## of the eight directions.
static func step_destinations(board: BoardState, from_coord: Vector2i) -> Array[Vector2i]:
	var destinations: Array[Vector2i] = []
	for direction: Vector2i in PulaCelaSetup.DIRECTIONS:
		var target: Vector2i = from_coord + direction
		if BoardCoord.is_inside(target) and board.get_stack_height(target) == 0:
			destinations.append(target)
	return destinations


## Returns the squares reachable by one jump from [param from_coord]: the
## neighbour must hold a piece and the square behind it must be empty.
static func jump_destinations(board: BoardState, from_coord: Vector2i) -> Array[Vector2i]:
	var destinations: Array[Vector2i] = []
	for direction: Vector2i in PulaCelaSetup.DIRECTIONS:
		var jumped: Vector2i = from_coord + direction
		var landing: Vector2i = from_coord + direction * 2
		if not BoardCoord.is_inside(landing):
			continue
		if board.get_stack_height(jumped) > 0 and board.get_stack_height(landing) == 0:
			destinations.append(landing)
	return destinations


## Returns the jump landings available to continue a jump sequence from
## [param from_coord]. Jumping back to [param previous_coord], the square
## the piece came from with its last jump, is not allowed.
static func continuation_destinations(board: BoardState, from_coord: Vector2i, previous_coord: Vector2i) -> Array[Vector2i]:
	var destinations: Array[Vector2i] = jump_destinations(board, from_coord)
	destinations.erase(previous_coord)
	return destinations


## Returns whether the piece at [param from_coord] can jump at least once.
static func has_jump(board: BoardState, from_coord: Vector2i) -> bool:
	return not jump_destinations(board, from_coord).is_empty()
