class_name StatModifierPipeline
extends RefCounted

## HOI4-style labeled stat modifier pipeline foundation for Speed, Heat, Weapons & Evasion.
## Formula:
##   Effective = clampf((base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult, min_val, max_val)
## Each ModifierEntry carries source_id and label so future M2/M3 tooltips can show exact breakdowns.

enum OpType {
	FLAT,
	ADD_PCT,
	MULT,
}


class ModifierEntry extends RefCounted:
	var source_id: String = ""
	var label: String = ""
	var op_type: OpType = OpType.FLAT
	var value: float = 0.0

	func _init(
		p_source_id: String = "",
		p_label: String = "",
		p_op_type: OpType = OpType.FLAT,
		p_value: float = 0.0
	) -> void:
		source_id = p_source_id
		label = p_label
		op_type = p_op_type
		value = p_value


static func make_entry(
	source_id: String,
	label: String,
	op_type: OpType,
	value: float
) -> ModifierEntry:
	return ModifierEntry.new(source_id, label, op_type, value)


static func evaluate(
	base_val: float,
	modifiers: Array[ModifierEntry],
	min_val: float = -INF,
	max_val: float = INF
) -> float:
	var sum_flat: float = 0.0
	var sum_add_pct: float = 0.0
	var prod_mult: float = 1.0

	for entry: ModifierEntry in modifiers:
		if entry == null:
			continue
		match entry.op_type:
			OpType.FLAT:
				sum_flat += entry.value
			OpType.ADD_PCT:
				sum_add_pct += entry.value
			OpType.MULT:
				prod_mult *= entry.value

	var raw_val: float = (base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult
	return clampf(raw_val, min_val, max_val)


static func build_breakdown(
	base_val: float,
	modifiers: Array[ModifierEntry],
	min_val: float = -INF,
	max_val: float = INF
) -> Dictionary:
	var sum_flat: float = 0.0
	var sum_add_pct: float = 0.0
	var prod_mult: float = 1.0
	var entries: Array[Dictionary] = []

	for entry: ModifierEntry in modifiers:
		if entry == null:
			continue
		match entry.op_type:
			OpType.FLAT:
				sum_flat += entry.value
			OpType.ADD_PCT:
				sum_add_pct += entry.value
			OpType.MULT:
				prod_mult *= entry.value
		entries.append({
			"source_id": entry.source_id,
			"label": entry.label,
			"op_type": entry.op_type,
			"value": entry.value,
		})

	var effective: float = clampf(
		(base_val + sum_flat) * maxf(0.1, 1.0 + sum_add_pct) * prod_mult,
		min_val,
		max_val
	)
	return {
		"base": base_val,
		"sum_flat": sum_flat,
		"sum_add_pct": sum_add_pct,
		"prod_mult": prod_mult,
		"effective": effective,
		"entries": entries,
	}
