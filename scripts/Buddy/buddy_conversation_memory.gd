extends RefCounted
class_name BuddyConversationMemory


const DEFAULT_COOLDOWN_ROUNDS := 3

var dialogue_history: Array[StringName] = []
var topic_cooldowns: Dictionary = {}


func register_topic(
	topic: StringName,
	cooldown_rounds: int = DEFAULT_COOLDOWN_ROUNDS
) -> void:
	if topic == &"":
		return

	dialogue_history.append(topic)
	topic_cooldowns[topic] = cooldown_rounds


func advance_round() -> void:
	var expired_topics: Array[StringName] = []

	for topic: StringName in topic_cooldowns:
		var remaining_rounds: int = topic_cooldowns[topic]
		remaining_rounds -= 1

		if remaining_rounds <= 0:
			expired_topics.append(topic)
		else:
			topic_cooldowns[topic] = remaining_rounds

	for topic in expired_topics:
		topic_cooldowns.erase(topic)


func was_used_recently(topic: StringName) -> bool:
	return topic_cooldowns.has(topic)


func has_discussed(topic: StringName) -> bool:
	return topic in dialogue_history


func get_topic_count(topic: StringName) -> int:
	var count := 0

	for registered_topic in dialogue_history:
		if registered_topic == topic:
			count += 1

	return count


func get_last_topic() -> StringName:
	if dialogue_history.is_empty():
		return &""

	return dialogue_history.back()


func clear() -> void:
	dialogue_history.clear()
	topic_cooldowns.clear()
