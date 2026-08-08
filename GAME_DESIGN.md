# Outrage Odyssey — Design One-Pager

**Platform:** Godot 4 · Desktop (Steam target)  
**Camera:** Top-down 45° / isometric tiles (placeholder floor until art import)  
**Status:** Reframe locked · Active build in `godot/`  
**Project path:** `~/Desktop/Outrage_Odyssey_Project/godot`  
**Legacy:** iOS / SpriteKit prototype kept under `Outrage_Odyssey_Project/` (Xcode) — not the main path anymore

---

## 1. Pitch

Jada is a glam influencer on a normal outing — not planning to go Live. One petty service slight later, the phone is up. Escalate, stack Clout, hit Outburst, loot the chaos, chase thieves who snatch your drops. Satire of entitlement + viral justice theater. Not a race story.

---

## 2. Fantasy

**Play as:** glam influencer weaponizing a “slight.”  
**Feel:** main-character energy → Going Live → venue bends for 15 seconds.  
**Win screen currency:** **Clout**  
**Lose:** security ends the bit (health → 0).

---

## 3. Protagonist — Jada

| | |
|--|--|
| Look | Lighter tan, burgundy ponytail, hoops, gold-rim sunglasses; outfit swaps per venue |
| Vibe | Glam influencer; camera-ready; theatrical |
| Trigger | Wasn’t going Live → goes Live because of the slight |
| Avoid | Racial punchlines, stereotype names, “justice/reparations” framing |

---

## 4. Core Loop

1. Enter venue  
2. Tap staff → dialogue (**Neutral / Escalate / Extreme**)  
3. Escalate fills **Heat** → at **60%** becomes **Viral Heat**  
4. Phone comes out on Escalate+ → soft “Going Live…”  
5. While **Viral Heat + Live**, watchers/commenters drip bonus **Clout**  
6. Heat full (100) → **Outburst** (peak Live: invuln, destroy radius, steal magnet)  
7. Steal loot (max 3) · big hits fling items · chase thieves to recover (+Clout / HP)  
8. Clear objectives → level Clout recap → next venue  

### Heat meter (2-tier)

| Range | Tier | Feel |
|-------|------|------|
| 0–59% | **Heat** | Local scene building; orange meter |
| 60–100% | **Viral Heat** | Chat floods in; pink meter; Live Clout ×2; watcher drip ticks |
| 100% | **Outburst** | Peak Live chaos window (~15s) |

HUD shows a white tick at the 60% Viral threshold.

---

## 5. Win / Lose

| | |
|--|--|
| **Level win** | Complete the objective checklist |
| **Level fail** | Health hits 0 |
| **Campaign win** | Clear all 10 levels |
| **Score** | Shown as **Clout** (destruction ×1, steals ×1.5, recoveries ×2, objectives ×3) |

Primary win = objectives. Clout is bragging rights / unlock flavor.

---

## 6. Systems (keep)

| System | Notes |
|--------|--------|
| Heat meter | 0–100; **Heat** then **Viral Heat** at 60% |
| Viral Live Clout | Viral + Live → ×2 action Clout + commenter drip (~1.2s) |
| Outburst | ~15s; invuln, auto-destroy, steal magnet; drains Heat |
| Health | Security / hazards chip it down |
| Dialogue | 3 tiers → meter, loot, aggro risk, power-up chance |
| Steal | Tap loot; max 3 held |
| Drop / Thief | Big hit flings loot; opportunists steal; chase to recover |
| Power-ups | Call Lawyer (prototype); others later |
| Going Live | Escalate/Extreme + Outburst; ● LIVE banner |

---

## 7. Controls (prototype target)

Simplify vs. original brainstorm:

| Action | Input |
|--------|--------|
| Move | Virtual stick or drag |
| Interact / steal / chase | Context tap |
| Jump / dodge | Secondary button or up-flick |
| Outburst | Tap Heat meter when full |

Avoid overload: no separate double-tap + hold + chase icons in v1 if context taps cover it.

---

## 8. Levels (10)

Difficulty ramps: more thieves, faster security, sharper QTEs.

| # | Venue | Slight theme | Status |
|---|--------|--------------|--------|
| 1 | Restaurant (diner) | Slow refill / missing side | **In project** |
| 2 | Hotel lobby | No upgrade / late check-in | Planned |
| 3 | Cruise deck/bar | Drink limit on “all-inclusive” | Planned |
| 4 | Mall food court | No sample / mall-cop hover | Planned |
| 5 | Coffee / lifestyle pop-up | Wrong name on cup / oat-milk drama | **TBD flesh** |
| 6 | Airport gate / lounge | Boarding group snub / gate-keep | **TBD flesh** |
| 7 | Spa / salon | Running late / upsell pressure | **TBD flesh** |
| 8 | Rideshare drop-off | Wrong pin / surge attitude | **TBD flesh** |
| 9 | Stadium / concert entry | Bag check / “resale vibes” stall | **TBD flesh** |
| 10 | Club entrance | Line cut / dress-code nitpick · **Bouncer boss** | Planned |

Levels 5–9 are placeholders — same loop, new props/NPCs/copy. Swap freely as we flesh.

---

## 9. Dialogue tone (examples)

**Restaurant waiter**

- Neutral: “Can I get that refill?”  
- Escalate: “I’ve been waiting longer than that table.” *(phone half-up)*  
- Extreme: “I’m going Live. Get me the manager — now.”  

**Cruise bartender**

- Neutral: “One more?”  
- Escalate: “All-inclusive means unlimited.”  
- Extreme: “Chat’s watching. Don’t short me.”  

Extreme = spectacle + documentation + manager — not racial accusation.

---

## 10. Copy / UI renames

| Old | New |
|-----|-----|
| Score | **Clout** |
| Offense (optional) | **Heat** or **Viral Heat** |
| “Justice Delivered” | “Venue Dominated” / “Trend Potential: High” |
| Epilogue | Clout total + scene rating |

---

## 11. Prototype slice (in progress)

**Vertical slice = Level 1 Restaurant**, playable:

- [x] Clout currency; Heat → Viral Heat at 60%  
- [x] Going Live on Escalate/Extreme + watcher Clout in Viral  
- [x] Win screen with Clout  
- [x] Objectives checklist  
- [x] Steal / drop / thief recovery  
- [x] Call Lawyer power-up  
- [x] Reframed dialogue  

Levels 2–10 after the slice feels good.

---

## 12. Code map (current Desktop project)

| File | Role |
|------|------|
| `MenuScene.swift` | Title → starts Level 1 |
| `LevelScene.swift` | Shared HUD, dialogue, Heat, Outburst stub, steal tap |
| `Level1RestaurantScene.swift` | Diner spawn |
| `Player` / `NPC` / `Item` / `Thief` / `PowerUp` | Entity stubs |

Edit this project — do not create a new Xcode app.
