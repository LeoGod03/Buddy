extends RefCounted
class_name BuddyThoughtGenerator


const MIN_SELECTIONS_TO_ANALYZE := 3

const FAST_REACTION_TIME := 0.40
const SLOW_REACTION_TIME := 1.50

const HYPOTHESIS_MIN_CONFIDENCE := 2.0
const CERTAINTY_MIN_CONFIDENCE := 5.0
const CERTAINTY_MIN_ROUNDS := 5

const FAVORITE_START_MIN_SELECTIONS := 5
const FAVORITE_FINISH_MIN_SELECTIONS := 4


func generate_start_thoughts(
	profile: PlayerProfile
) -> Array[BuddyThought]:
	var thoughts: Array[BuddyThought] = []

	if profile.get_total_selections() < 5:
		thoughts.append(
			_create_thought(
				BuddyDialogueKeys.INTRO,
				20,
				1
			)
		)

		return thoughts

	var average_reaction_time := profile.get_average_reaction_time()

	if average_reaction_time < FAST_REACTION_TIME:
		thoughts.append(
			_create_thought(
				BuddyDialogueKeys.START_IMPULSIVE,
				30,
				1
			)
		)

	elif average_reaction_time > SLOW_REACTION_TIME:
		thoughts.append(
			_create_thought(
				BuddyDialogueKeys.START_ANALYTICAL,
				30,
				1
			)
		)

	_append_favorite_thought(
		thoughts,
		profile,
		FAVORITE_START_MIN_SELECTIONS,
		25,
		4
	)

	return thoughts


func generate_finish_thoughts(
	profile: PlayerProfile,
	hypothesis: PlayerHypothesis,
	memory: BuddyMemory,
	is_correct: bool,
	reaction_time: float
) -> Array[BuddyThought]:
	var thoughts: Array[BuddyThought] = []

	if profile.get_total_selections() < MIN_SELECTIONS_TO_ANALYZE:
		return thoughts

	var dominant_trait := hypothesis.get_dominant_trait()
	var confidence := hypothesis.get_confidence()
	var previous_trait := memory.last_trait

	var trait_changed := (
		previous_trait != "UNKNOWN"
		and dominant_trait != "UNKNOWN"
		and previous_trait != dominant_trait
	)

	_update_internal_hypothesis(
		memory,
		dominant_trait,
		confidence,
		trait_changed
	)

	if trait_changed:
		thoughts.append(
			_create_thought(
				BuddyDialogueKeys.CHANGED_MIND,
				100,
				2
			)
		)

	elif (
		not memory.has_announced_trait
		and dominant_trait != "UNKNOWN"
		and confidence >= HYPOTHESIS_MIN_CONFIDENCE
	):
		var hypothesis_key := _get_hypothesis_key(
			dominant_trait
		)

		if hypothesis_key != &"":
			thoughts.append(
				_create_thought(
					hypothesis_key,
					80,
					3
				)
			)

	if (
		memory.has_announced_trait
		and memory.rounds_since_change >= CERTAINTY_MIN_ROUNDS
		and confidence >= CERTAINTY_MIN_CONFIDENCE
	):
		var certainty_key := _get_certainty_key(
			dominant_trait
		)

		if certainty_key != &"":
			thoughts.append(
				_create_thought(
					certainty_key,
					60,
					3
				)
			)

	var round_key := _get_round_key(
		is_correct,
		reaction_time
	)

	if round_key != &"":
		thoughts.append(
			_create_thought(
				round_key,
				10,
				1
			)
		)

	_append_favorite_thought(
		thoughts,
		profile,
		FAVORITE_FINISH_MIN_SELECTIONS,
		30,
		6
	)

	return thoughts
	

func _update_internal_hypothesis(
	memory: BuddyMemory,
	dominant_trait: String,
	confidence: float,
	trait_changed: bool
) -> void:
	if trait_changed:
		memory.last_trait = dominant_trait
		memory.last_confidence = confidence
		memory.rounds_since_change = 0
		memory.has_announced_trait = false

	elif (
		memory.last_trait != dominant_trait
		and dominant_trait != "UNKNOWN"
	):
		memory.last_trait = dominant_trait
		memory.last_confidence = confidence
		memory.rounds_since_change = 0
		memory.has_announced_trait = false

	memory.rounds_since_change += 1


func _append_favorite_thought(
	thoughts: Array[BuddyThought],
	profile: PlayerProfile,
	minimum_selections: int,
	priority: int,
	lifetime: int
) -> void:
	var favorite := profile.get_favorite_position()

	if favorite == -1:
		return

	if profile.position_selections[favorite] < minimum_selections:
		return

	var favorite_key := _get_favorite_key(favorite)

	if favorite_key == &"":
		return

	thoughts.append(
		_create_thought(
			favorite_key,
			priority,
			lifetime
		)
	)


func _get_hypothesis_key(
	dominant_trait: String
) -> StringName:
	match dominant_trait:
		"IMPULSIVE":
			return BuddyDialogueKeys.HYPOTHESIS_IMPULSIVE

		"ANALYTICAL":
			return BuddyDialogueKeys.HYPOTHESIS_ANALYTICAL

	return &""


func _get_certainty_key(
	dominant_trait: String
) -> StringName:
	match dominant_trait:
		"IMPULSIVE":
			return BuddyDialogueKeys.CERTAINTY_IMPULSIVE

		"ANALYTICAL":
			return BuddyDialogueKeys.CERTAINTY_ANALYTICAL

	return &""


func _get_round_key(
	is_correct: bool,
	reaction_time: float
) -> StringName:
	if is_correct:
		if reaction_time < FAST_REACTION_TIME:
			return BuddyDialogueKeys.FAST_SUCCESS

		if reaction_time > SLOW_REACTION_TIME:
			return BuddyDialogueKeys.SLOW_SUCCESS

	else:
		if reaction_time < FAST_REACTION_TIME:
			return BuddyDialogueKeys.FAST_FAIL

		if reaction_time > SLOW_REACTION_TIME:
			return BuddyDialogueKeys.SLOW_FAIL

	return &""


func _get_favorite_key(
	favorite: int
) -> StringName:
	match favorite:
		0:
			return BuddyDialogueKeys.FAVORITE_TOP_LEFT

		1:
			return BuddyDialogueKeys.FAVORITE_TOP_RIGHT

		2:
			return BuddyDialogueKeys.FAVORITE_BOTTOM_LEFT

		3:
			return BuddyDialogueKeys.FAVORITE_BOTTOM_RIGHT

	return &""


func _create_thought(
	key: StringName,
	priority: int,
	lifetime: int
) -> BuddyThought:
	return BuddyThought.new(
		key,
		priority,
		lifetime
	)
