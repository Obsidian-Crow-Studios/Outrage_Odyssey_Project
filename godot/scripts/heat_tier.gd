class_name HeatTier
extends RefCounted

const VIRAL_THRESHOLD := Ep1DinerCard.VIRAL_THRESHOLD
const MAX := Ep1DinerCard.OUTBURST_HEAT


static func is_viral(heat: float) -> bool:
	return heat >= VIRAL_THRESHOLD


static func label_for(heat: float) -> String:
	return "Viral Heat" if is_viral(heat) else "Heat"
