class_name HeatTier
extends RefCounted

const VIRAL_THRESHOLD := 60.0
const MAX := 100.0


static func is_viral(heat: float) -> bool:
	return heat >= VIRAL_THRESHOLD


static func label_for(heat: float) -> String:
	return "Viral Heat" if is_viral(heat) else "Heat"
