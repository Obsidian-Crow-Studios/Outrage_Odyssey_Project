class_name Ep1DinerCard
extends RefCounted

## Frozen Episode 1 diner interaction card.
## The diner play loop reads these. Do not retune them.

const HEAT_NEUTRAL := 10.0
const NEUTRAL_GOES_LIVE := false
const HEAT_ESCALATE := 25.0
const ESCALATE_GOES_LIVE := true
const HEAT_EXTREME := 40.0
const EXTREME_GOES_LIVE := true

const VIRAL_THRESHOLD := 60.0
const OUTBURST_HEAT := 100.0
const OUTBURST_SECONDS := 15.0
const OUTBURST_INVINCIBLE := true
const OUTBURST_HEAT_RESET := 0.0

const HELD_LOOT_MAX := 3

const GOAL_ESCALATIONS := 3
const GOAL_STEAL_VALUE := 100
const GOAL_OUTBURSTS := 1
const GOAL_RECOVERIES := 0

const HP_START := 100.0
const WIN_TITLE := "Venue Dominated"
const LOSE_TITLE := "Bit Ended"

## Out this pass. Diner spawn flags stay off.
const SPAWN_FOCUS_STOLEN := false
const SPAWN_FLAVOR_B := false
const SPAWN_RIVAL := false
const SPAWN_THIEVES := false
const SPAWN_SECURITY := false
const SPAWN_LAWYER := false


static func heat_for_choice(index: int) -> float:
	match index:
		0:
			return HEAT_NEUTRAL
		1:
			return HEAT_ESCALATE
		2:
			return HEAT_EXTREME
	return 0.0


static func goes_live(index: int) -> bool:
	match index:
		0:
			return NEUTRAL_GOES_LIVE
		1:
			return ESCALATE_GOES_LIVE
		2:
			return EXTREME_GOES_LIVE
	return false
