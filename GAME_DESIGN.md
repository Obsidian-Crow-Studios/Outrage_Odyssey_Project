# Outrage Odyssey — Design One-Pager

**Platform:** Godot 4.7 · Desktop (Steam target)  
**Environments:** 2:1 dimetric TileSets (64×32 Diamond Down)  
**Status:** Mechanics revisit · Active build in `godot/`  
**Project path:** `~/Desktop/Outrage_Odyssey_Project/godot`  
**Episode 1 card (source of truth):** `godot/scripts/ep1_diner_card.gd`  
**Episode storyboard:** `ArtSource/storyboard/EPISODE_01_DINER.md`  
**Ep1 layout gospel:** `ArtSource/EP1_DINER_LAYOUT_LOCK.md` + `ArtSource/EP1_DINER_LAYOUT_LOCK.png`

Episode 1 numbers, cast, and goals below match that card. FOCUS STOLEN, Flavor B, rival, thief, security, and Call Lawyer are **later episodes**. The 10-venue campaign is unchanged.

---

## Ep1 diner layout (locked — plate wins)

Episode 1 geometry is frozen to the layout plate. **Do not** trade the plate for a closer camera, skyline fill, or soft QC zoom.

1. Building sits **on** sidewalk + street (not floating over city/trees).  
2. Walls = **solid sealed** cream + green volume (not hollow/open to backdrop).  
3. **ONE continuous bar** across the service top: bartender left; register + exactly **2** stools on the drink/register half — one aligned run, not a broken L/island.  
4. Exactly **2 booths** (L+R); kitchen L alcove **register-right**.

The diner **interior is walkable**. The **sidewalk and street are non-walkable backdrop**. Full rules: `ArtSource/EP1_DINER_LAYOUT_LOCK.md`. Floating hull or open walls = FAIL.

**Cast this episode:** Jada, bartender, register attendant, kitchen worker, manager.

---

## 0. Core feel (read this first)

**Fantasy:** You weren’t going Live — until the venue (or a manager) made it content.  
**Episode 1 loop:** Petty service → Heat → Going Live → Viral Heat → Outburst → checklist → “Venue Dominated.”  
**Later episodes:** Flavor B spike, rival / FOCUS STOLEN, thieves, security, Call Lawyer — then the next venue.  
**Win episode (Ep1):** 3 escalations, $100 stolen, 1 Outburst, 0 recoveries, HP still above 0 → “Venue Dominated.”  
**Lose episode:** HP 0 → “Bit Ended.” Start HP is **100**.  
**Endgame:** Beat all 10 episodes; trophy is total Clout / season wrap — not a moral ending.

---

## 1. Pitch

Jada is a glam influencer who wasn’t planning to go Live. Most of the day is petty **bad service** — slow refills, denied upgrades, drink quotas. Escalate, stack **Clout**, hit **Outburst**, loot the chaos.

**Later episodes (Flavor B):** a manager can cross a line with a **racial slight** (“you people…”). That blows the episode Live and puts her in a hotter Viral window. Satire of influencer outrage theater + service culture — not a race-sim first, but race can spike the bit. Flavor B is **not in Episode 1**.

---

## 2. Fantasy

**Play as:** glam influencer turning inconvenience into content.  
**Feel:** main-character energy → Going Live → venue bends.  
**Win currency:** **Clout**  
**Lose:** HP hits 0 and the bit ends. Security can force that loss in **later episodes**.

---

## 3. Protagonist — Jada

| | |
|--|--|
| Look | Lighter tan, burgundy ponytail, hoops, gold-rim sunglasses; outfit swaps per venue |
| Vibe | Glam influencer; camera-ready; theatrical |
| Default trigger | Bad service / entitlement beats |
| Spike trigger | **Later episodes (Flavor B):** rare manager racial slight → instant Live |
| Episode 1 HP | **100** |

Tone still avoids stereotype names and “justice/reparations” win copy. Racial beats are **manager-initiated spikes in later episodes**, not the Episode 1 dialogue.

### Episode 1 cast

| Who | Role |
|-----|------|
| **Jada** | Player |
| **Bartender** | Service staff, bar-left |
| **Register attendant** | Service staff, register |
| **Kitchen worker** | Service staff, kitchen alcove |
| **Manager** | Service staff, authority |

**Later episodes (not spawned in Episode 1):** rival, thief, security. Call Lawyer is a later-episode power-up. FOCUS STOLEN and Flavor B stay off.

---

## 4. Core Loop (Episode 1)

1. Enter the diner (**episode 1**). Interior is walkable; sidewalk and street are backdrop.  
2. Talk to the bartender, register attendant, kitchen worker, or manager → **Neutral / Escalate / Extreme**.  
3. **Neutral +10 Heat** (no Live). **Escalate +25 Heat** (Going Live). **Extreme +40 Heat** (Going Live).  
4. Heat at **60** becomes **Viral Heat**.  
5. While **Viral Heat** and Live, watchers drip Clout.  
6. Heat **100** → **Outburst**: **15s**, invulnerable, smash swaps furniture to its broken version in place, then **Heat resets to 0**.  
7. Steal loot. Held loot max **3**.  
8. Clear the checklist → Clout recap → next episode.

### Episode 1 win checklist

| Goal | Value |
|------|--------|
| Escalations | **3** |
| Stolen | **$100** |
| Outbursts | **1** |
| Recoveries | **0** |

Titles: win **“Venue Dominated”** · lose **“Bit Ended”**.

### Later episodes (campaign systems, not Episode 1)

- Flavor B racial spike  
- Rival influencer and **FOCUS STOLEN**  
- Thieves and recover-drop  
- Security  
- Call Lawyer  

### Heat meter (2-tier)

| Range | Tier | Feel |
|-------|------|------|
| 0–59 | **Heat** | Local scene building; orange |
| 60–100 | **Viral Heat** | Chat floods; pink; Live Clout boost |
| 100 | **Outburst** | 15s, invulnerable; furniture swaps to its broken version in place; Heat resets to **0** |

HUD tick at **60** Viral threshold.

---

## 5. Slight types

### A) Service slights (Episode 1 — most of the game)

Slow refill, missing side, no upgrade, drink quota, no sample, dress-code nitpick, etc.

| Choice | Heat | Live |
|--------|------|------|
| Neutral | **+10** | No Live |
| Escalate | **+25** | Going Live |
| Extreme | **+40** | Going Live |

### B) Racial slights — Flavor B (later episodes)

**Not in Episode 1.**

**Who:** Managers (and similar authority NPCs), **not** waiters by default.  
**Episode rarity (locked for later episodes):** About **1-in-2 episodes** get a spike opportunity (**50%** episode roll at start).  
- If the episode fails the roll → **no** racial slight that episode.  
- If it passes → **at most one** spike that episode (first eligible manager line that rolls it).  
- **Not** every episode — roughly half the campaign nights get a spike chance.

**Line (manager):** e.g. “You people always have to make a scene…”

**Jada response (required — plays immediately):** short Live clapback, e.g.  
- “Oh we are *not* doing that. Chat, you heard him.”  
- “Say ‘you people’ again for the people at home.”  
- “That’s the clip. That’s the whole clip.”

**On trigger (instant):**

1. Play manager line → **Jada response** (VO/text beat)  
2. Force **Going Live**  
3. Snap Heat to **Viral** (60 if below; else +15)  
4. Enter **Racial Spike phase** (**25s**, or until Outburst ends if longer)

**During Racial Spike:**

| Rule | Effect |
|------|--------|
| Clout | **×2** on all gains (stacks on Viral+Live) |
| Chat drip | Every **0.8s** |
| UI | “Live spiked” / chat nuclear banner |

---

## 6. Rival influencers (later episodes)

**Not in Episode 1.** Episode 1 does not spawn a rival and does not run FOCUS STOLEN. Rules below are the later-episode lock.

Other creators competing for the same venue’s attention.

**Presence (frequency OK as proposed):**

| Mode | Rule |
|------|------|
| Max on screen | **Exactly 0 or 1** — never two at once |
| Episode start | Later episodes: **50%** chance of 1 rival already there; later venues can raise that chance but still **max 1**. Episode 1: **no rival**. |
| Mid-episode spawn | **25%** after first Live, only if no rival currently present (later episodes) |

**Focus steal → defeat (core rivalry loop):**

1. Rival **steals focus** during Live (near Jada / on a beat).  
2. **5-second Glam Pose window** starts (UI timer on rival / Jada).  
3. **Success — Glam Pose in time:** Jada snaps a glam pose → **takes focus back** → rival is **defeated** and runs off in shame.  
4. **Missed the 5s window:** Focus stays stolen (chat drip crippled / rival owns the shot).  
5. **Recovery after miss:** Jada must land **two Outbursts** while focus is stolen → focus returns, rival **defeated**, runs off in shame.

| Outcome | How |
|---------|-----|
| Clean win | Glam Pose within **5s** of focus steal |
| Comeback win | **2× Outburst** after missing the glam window |
| Rival leaves | On either defeat — shame run / exit anim |

**Also allowed (light):** shade dialogue, loot contest — secondary to the focus duel.

**Visual:** Distinct glam rival; phone-up idle; placeholder until art.  
**Input (later episodes):** Glam Pose = dedicated button / key (e.g. **Q** or **F**) during the 5s window.

---

## 7. Win / Lose

| | |
|--|--|
| **Episode 1 win** | 3 escalations, $100 stolen, 1 Outburst, 0 recoveries |
| **Episode fail** | HP hits 0 (start **100**) |
| **Win title** | “Venue Dominated” |
| **Fail title** | “Bit Ended” |
| **Campaign win** | Clear all 10 episodes |
| **Score** | **Clout** (destruction ×1, steals ×1.5, recoveries ×2, objectives ×3; spike phase doubles) |

Primary win = objectives. Clout = bragging / unlock flavor. Episode 1’s recovery goal is **0** (thieves are a later episode).

---

## 8. Balance constants

### Episode 1 (locked card)

| Constant | Value |
|----------|--------|
| Neutral | **+10** Heat, no Live |
| Escalate | **+25** Heat, Going Live |
| Extreme | **+40** Heat, Going Live |
| Viral Heat | **60** |
| Outburst | **100** for **15s**, invulnerable; smash swaps furniture to its broken version in place; Heat resets to **0** |
| Held loot max | **3** |
| HP | **100** |
| Goal escalations | **3** |
| Goal stolen | **$100** |
| Goal Outbursts | **1** |
| Goal recoveries | **0** |
| Walk | Interior walkable; sidewalk and street are non-walkable backdrop |
| Tiles | 2:1 dimetric TileSets, **64×32 Diamond Down** |

### Later episodes

| Constant | Value |
|----------|--------|
| Racial spike episode chance | **50%** (~1-in-2 episodes) |
| Racial spikes per flagged episode | **max 1** |
| Spike duration | **25s** |
| Spike Clout multiplier | **×2** (stacks) |
| Spike chat drip | **0.8s** |
| Normal Viral+Live Clout | **×2** |
| Live-only or Viral-only Clout | **×1.4** |
| Normal chat drip | **8–18** / **1.2s** |
| Max rivals on screen | **1** |
| Rival at later-episode start | **50%** |
| Rival mid-Live spawn | **25%** if none present |
| Focus-steal glam window | **5s** |
| Glam Pose success | Defeat rival immediately |
| Missed glam recovery | **2 Outbursts** to defeat rival |
| Lawyer freeze | **12s** (Call Lawyer) |

## 8b. Systems summary

| System | Notes |
|--------|--------|
| Heat / Viral Heat | 0–100; Viral at **60** |
| Going Live (Ep1) | Escalate **+25**, Extreme **+40**. Neutral **+10** does not go Live |
| Outburst (Ep1) | At **100**: **15s**, invulnerable, smash swaps furniture to its broken version in place, Heat resets to **0** |
| Steal | Held loot max **3**. Ep1 steal goal **$100** |
| Racial Spike | **Later episodes (Flavor B).** ~1-in-2 episodes; instant Live + Viral; Jada clapback; **×2 Clout** |
| Rival / FOCUS STOLEN | **Later episodes.** Max 1; glam 5s or 2× Outburst to shame-run them off |
| Thief | **Later episodes.** Ep1 recovery goal is **0** |
| Security | **Later episodes** |
| Power-ups | Call Lawyer is a **later episode** (prototype freeze **12s**) |

---

## 9. Controls (Godot desktop)

| Action | Input |
|--------|--------|
| Move | **WASD** / arrows / click floor (diner interior) |
| Interact / steal | **E** / Space / click target |
| Dialogue | On-screen choice buttons (Neutral / Escalate / Extreme) |
| Outburst | Auto at Heat **100** |

**Later episodes:** **Glam Pose** on **Q** or **F** during the 5s FOCUS STOLEN window. Outburst also counts toward the rival comeback in those episodes.

---

## 10. Episodes (10 venues)

Same ladder; later episodes add thieves, security, and a slightly higher rival-start chance — racial spike (Flavor B) stays a **~1-in-2 episode** roll (max one if flagged). Episode 1 does not include those systems.

| # | Venue | Service slight theme | Status |
|---|--------|----------------------|--------|
| 1 | Restaurant (diner) | Slow refill / missing side | **In Godot** |
| 2 | Hotel lobby | No upgrade / late check-in | Planned |
| 3 | Cruise deck/bar | Drink limit on “all-inclusive” | Planned |
| 4 | Mall food court | No sample / mall-cop hover | Planned |
| 5 | Coffee / lifestyle pop-up | Wrong name / oat-milk drama | TBD |
| 6 | Airport gate / lounge | Boarding group snub | TBD |
| 7 | Spa / salon | Late / upsell pressure | TBD |
| 8 | Rideshare drop-off | Wrong pin / surge attitude | TBD |
| 9 | Stadium / concert entry | Bag check / stall | TBD |
| 10 | Club entrance | Line cut / dress code · **Bouncer boss** | Planned |

---

## 11. Dialogue examples

### Service (Episode 1) — bartender, register attendant, kitchen worker

- Neutral (**+10** Heat, no Live): “Can I get that refill?”  
- Escalate (**+25** Heat, Going Live): “I’ve been waiting longer than that table.” *(phone half-up)*  
- Extreme (**+40** Heat, Going Live): “I’m going Live. Get me the manager — now.”  

### Manager — service Extreme (Episode 1)

- Extreme (**+40** Heat, Going Live): “Chat’s watching. Fix this, or corporate hears about it.”  

### Manager — racial slight (Flavor B, later episodes)

- Manager: “You people always have to make a scene…”  
- **Jada (instant):** “Oh we are *not* doing that. Chat, you heard him.”  
  - Alts: “Say ‘you people’ again for the people at home.” / “That’s the clip. That’s the whole clip.”  
- **Immediate systems:** Going Live + Viral Heat + Racial Spike (×2 Clout)

### Rival — focus duel (later episodes)

- On steal: UI “FOCUS STOLEN — Glam Pose!” (**5s**)  
- Glam success: “And stay out of my frame.” → rival shame-runs  
- Miss + later 2× Outburst: “You can leave now.” → rival shame-runs  

### Rival (shade, optional — later episodes)

- Neutral: “Cute fit.”  
- Escalate: “You’re in my shot.”  
- Extreme: “Say that again for the Live.”  

---

## 12. Copy / UI

| Concept | Copy |
|---------|------|
| Score | **Clout** |
| Meter | **Heat** → **Viral Heat** (at **60**) |
| Spike | Banner e.g. “Live spiked” / chat nuclear (**later episodes**, Flavor B) |
| Win | “Venue Dominated” / “Trend Potential: High” |
| Fail | “Bit Ended” |
| Held | **3** max |

---

## 13. Prototype backlog (Godot)

**Episode 1 card:** Neutral +10 (no Live), Escalate +25 (Going Live), Extreme +40 (Going Live), Viral Heat at 60, Outburst at 100 (15s, invulnerable, furniture swaps to its broken version in place, Heat resets to 0), held loot max 3, HP 100, goals 3 / $100 / 1 Outburst / 0 recoveries. Cast is Jada, bartender, register attendant, kitchen worker, manager. Interior walkable; sidewalk and street are non-walkable backdrop. 2:1 dimetric TileSets (64×32 Diamond Down).

**Later episodes:**

- [ ] Flavor B — episode **50%** racial-spike flag → manager line + **Jada clapback** → Live + Viral + ×2 Clout  
- [ ] **Rival** max 1; later-episode start 50% / mid-Live 25%; **FOCUS STOLEN**  
- [ ] Focus steal → **5s Glam Pose** win **or** **2× Outburst** comeback → shame-run  
- [ ] Thieves and recover-drop  
- [ ] Security  
- [ ] Call Lawyer  

---

## 14. Code map (Godot)

| Path | Role |
|------|------|
| `godot/scripts/ep1_diner_card.gd` | Locked Episode 1 interaction card |
| `godot/scenes/main_menu.tscn` | Title → Start Diner |
| `godot/scenes/levels/diner.tscn` | Episode 1 |
| `godot/scripts/level_base.gd` | Shared loop, HUD, Live, Heat, Clout |
| `godot/scripts/diner_level.gd` | Diner floor + spawns |
| `godot/scripts/player.gd` | WASD / click move, poses |
| `godot/scripts/npc.gd` | Bartender, register attendant, kitchen worker, manager |
| `godot/scripts/thief.gd` / `loot_item.gd` / `power_up.gd` | Later-episode chaos (thief, Call Lawyer) |

Active project = **`godot/`** only.
