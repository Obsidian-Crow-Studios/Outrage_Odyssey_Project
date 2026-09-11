# Outrage Odyssey — Design One-Pager

**Platform:** Godot 4.7 · Desktop (Steam target)  
**Camera:** Top-down 45° / isometric tiles  
**Status:** Mechanics revisit · Active build in `godot/`  
**Project path:** `~/Desktop/Outrage_Odyssey_Project/godot`  
**Episode storyboard:** `ArtSource/storyboard/EPISODE_01_DINER.md`  
**Ep1 layout gospel:** `ArtSource/EP1_DINER_LAYOUT_LOCK.md` + `ArtSource/EP1_DINER_LAYOUT_LOCK.png`

---

## Ep1 diner layout (locked — plate wins)

Episode 1 geometry is frozen to the layout plate. **Do not** trade the plate for a closer camera, skyline fill, or soft QC zoom.

1. Building sits **on** sidewalk + street (not floating over city/trees).  
2. Walls = **solid sealed** cream + green volume (not hollow/open to backdrop).  
3. **ONE continuous bar** across the service top: bartender left; register + exactly **2** stools on the drink/register half — one aligned run, not a broken L/island.  
4. Exactly **2 booths** (L+R); kitchen L alcove **register-right**.

Walkable = interior only. Full rules: `ArtSource/EP1_DINER_LAYOUT_LOCK.md`. Floating hull or open walls = FAIL.

---

## 0. Core feel (read this first)

**Fantasy:** You weren’t going Live — until the venue (or a manager) made it content.  
**Loop feel:** Petty service → Heat → Live → Clout → (sometimes spike / rival) → Outburst → checklist → next episode.  
**Win episode:** Clear objectives with HP left → “Venue Dominated.”  
**Lose episode:** HP 0 → “Bit Ended.”  
**Endgame:** Beat all 10 episodes; trophy is total Clout / season wrap — not a moral ending.

---

## 1. Pitch

Jada is a glam influencer who wasn’t planning to go Live. Most of the day is petty **bad service** — slow refills, denied upgrades, drink quotas. Escalate, stack **Clout**, hit **Outburst**, loot the chaos.

Sometimes a manager crosses a line with a **racial slight** (“you people…”). That instantly blows the episode Live and puts her in a hotter Viral window. Satire of influencer outrage theater + service culture — not a race-sim first, but race can spike the bit.

---

## 2. Fantasy

**Play as:** glam influencer turning inconvenience into content.  
**Feel:** main-character energy → Going Live → venue bends.  
**Win currency:** **Clout**  
**Lose:** security ends the bit (health → 0).

---

## 3. Protagonist — Jada

| | |
|--|--|
| Look | Lighter tan, burgundy ponytail, hoops, gold-rim sunglasses; outfit swaps per venue |
| Vibe | Glam influencer; camera-ready; theatrical |
| Default trigger | Bad service / entitlement beats |
| Spike trigger | Rare manager racial slight → instant Live |

Tone still avoids stereotype names and “justice/reparations” win copy. Racial beats are **manager-initiated spikes**, not the default dialogue every interaction.

---

## 4. Core Loop (episode)

1. Enter venue (**episode**)  
2. Interact with staff → dialogue (**Neutral / Escalate / Extreme**) — mostly **service slights**  
3. Escalate fills **Heat** → at **60%** becomes **Viral Heat**  
4. Escalate+ / Extreme → soft **Going Live…**  
5. While **Viral Heat + Live**, watchers drip Clout  
6. Heat 100 → **Outburst** (peak Live chaos)  
7. Steal loot · drop on big hits · chase thieves  
8. Deal with **rival influencers** if present  
9. Clear objectives → Clout recap → next episode  

### Heat meter (2-tier)

| Range | Tier | Feel |
|-------|------|------|
| 0–59% | **Heat** | Local scene building; orange |
| 60–100% | **Viral Heat** | Chat floods; pink; Live Clout boost |
| 100% | **Outburst** | Peak Live window (~15s) |

HUD tick at **60%** Viral threshold.

---

## 5. Slight types

### A) Service slights (primary — most of the game)

Slow refill, missing side, no upgrade, drink quota, no sample, dress-code nitpick, etc.

Dialogue stays Neutral / Escalate / Extreme as before. Builds Heat normally. Going Live on Escalate+ / Extreme.

### B) Racial slights (rare spike — managers)

**Who:** Managers (and similar authority NPCs), **not** waiters by default.  
**Episode rarity (locked):** About **1-in-2 episodes** get a spike opportunity (**50%** episode roll at start).  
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

## 6. Rival influencers (locked)

Other creators competing for the same venue’s attention.

**Presence (frequency OK as proposed):**

| Mode | Rule |
|------|------|
| Max on screen | **Exactly 0 or 1** — never two at once |
| Episode start | Ep1: **50%** chance of 1 rival already there; later eps can raise chance but still **max 1** |
| Mid-episode spawn | **25%** after first Live, only if no rival currently present |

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
**Input (prototype):** Glam Pose = dedicated button / key (e.g. **Q** or **F**) during the 5s window.

---

## 7. Win / Lose

| | |
|--|--|
| **Episode win** | Complete objective checklist |
| **Episode fail** | Health hits 0 |
| **Campaign win** | Clear all 10 episodes |
| **Score** | **Clout** (destruction ×1, steals ×1.5, recoveries ×2, objectives ×3; spike phase doubles) |

Primary win = objectives. Clout = bragging / unlock flavor.

---

## 8. Balance constants (locked)

| Constant | Value |
|----------|--------|
| Viral threshold | **60** |
| Racial spike episode chance | **50%** (~1-in-2 episodes) |
| Racial spikes per flagged episode | **max 1** |
| Spike duration | **25s** |
| Spike Clout multiplier | **×2** (stacks) |
| Spike chat drip | **0.8s** |
| Normal Viral+Live Clout | **×2** |
| Live-only or Viral-only Clout | **×1.4** |
| Normal chat drip | **8–18** / **1.2s** |
| Max rivals on screen | **1** |
| Rival at Ep1 start | **50%** |
| Rival mid-Live spawn | **25%** if none present |
| Focus-steal glam window | **5s** |
| Glam Pose success | Defeat rival immediately |
| Missed glam recovery | **2 Outbursts** to defeat rival |
| Outburst length | **15s** |
| Lawyer freeze | **12s** |
| Held loot max | **3** |

## 8b. Systems summary

| System | Notes |
|--------|--------|
| Heat / Viral Heat | 0–100; Viral at 60% |
| Going Live | Escalate+, Extreme, Outburst, **or racial slight** |
| Racial Spike | ~1-in-2 episodes; instant Live + Viral; Jada clapback; **×2 Clout** |
| Outburst | ~15s invuln, destroy radius, steal magnet; also rival comeback tool |
| Rival | Max 1; glam 5s or 2× Outburst to shame-run them off |
| Steal / Drop / Thief | Max 3 held |
| Power-ups | Call Lawyer (prototype); more later |

---

## 9. Controls (Godot desktop)

| Action | Input |
|--------|--------|
| Move | **WASD** / arrows / click floor |
| Interact / steal | **E** / Space / click target |
| **Glam Pose** | **Q** or **F** (only during 5s focus-steal window) |
| Dialogue | On-screen choice buttons |
| Outburst | Auto at Heat 100 (also counts toward rival comeback) |

---

## 10. Episodes (10 venues)

Same ladder; difficulty adds thieves, security, and slightly higher rival-start chance — racial spike stays a **~1-in-2 episode** roll (max one if flagged).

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

### Service (waiter) — default

- Neutral: “Can I get that refill?”  
- Escalate: “I’ve been waiting longer than that table.” *(phone half-up)*  
- Extreme: “I’m going Live. Get me the manager — now.”  

### Manager — service Extreme

- Extreme: “Chat’s watching. Fix this, or corporate hears about it.”  

### Manager — racial slight (~1-in-2 episodes, once max)

- Manager: “You people always have to make a scene…”  
- **Jada (instant):** “Oh we are *not* doing that. Chat, you heard him.”  
  - Alts: “Say ‘you people’ again for the people at home.” / “That’s the clip. That’s the whole clip.”  
- **Immediate systems:** Going Live + Viral Heat + Racial Spike (×2 Clout)

### Rival — focus duel

- On steal: UI “FOCUS STOLEN — Glam Pose!” (**5s**)  
- Glam success: “And stay out of my frame.” → rival shame-runs  
- Miss + later 2× Outburst: “You can leave now.” → rival shame-runs  

### Rival (shade, optional)

- Neutral: “Cute fit.”  
- Escalate: “You’re in my shot.”  
- Extreme: “Say that again for the Live.”  

---

## 12. Copy / UI

| Concept | Copy |
|---------|------|
| Score | **Clout** |
| Meter | **Heat** → **Viral Heat** |
| Spike | Banner e.g. “Live spiked” / chat nuclear |
| Win | “Venue Dominated” / “Trend Potential: High” |
| Fail | “Bit Ended” |

---

## 13. Prototype backlog (Godot)

**Done (base slice):** Clout, Heat/Viral, Live, Outburst, objectives, steal/drop/thief, Lawyer, iso placeholder diner.

**Next mechanics to implement:**

- [ ] Episode **50%** racial-spike flag → manager line + **Jada clapback** → Live + Viral + ×2 Clout  
- [ ] **Rival** max 1; start 50% / mid-Live 25%  
- [ ] Focus steal → **5s Glam Pose** win **or** **2× Outburst** comeback → shame-run  
- [ ] Wire new top-down tilesets + character sheets when art lands  

---

## 14. Code map (Godot)

| Path | Role |
|------|------|
| `godot/scenes/main_menu.tscn` | Title → Start Diner |
| `godot/scenes/levels/diner.tscn` | Episode 1 |
| `godot/scripts/level_base.gd` | Shared loop, HUD, Live, Heat, Clout |
| `godot/scripts/diner_level.gd` | Iso floor + spawns |
| `godot/scripts/player.gd` | WASD / click move, poses |
| `godot/scripts/npc.gd` | Staff / manager / security |
| `godot/scripts/thief.gd` / `loot_item.gd` / `power_up.gd` | Chaos loop |

Active project = **`godot/`** only.
