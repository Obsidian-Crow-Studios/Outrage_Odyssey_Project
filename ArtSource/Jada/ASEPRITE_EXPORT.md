# Jada — Aseprite export checklist

Working file (optional): put `Jada.aseprite` in this folder.

## Tags to create in Aseprite

| Tag | Folder |
|-----|--------|
| `idle` | `export/idle/` |
| `walk` | `export/walk/` |
| `point` | `export/point/` |
| `angry` | `export/angry/` |
| `live` | `export/live/` |
| `outburst` | `export/outburst/` |
| `hurt` | `export/hurt/` |

Start with **idle** + **walk**. Add the rest when ready.

## Option A — Frame sequence (easiest)

For each tag, export frames as:

```text
export/idle/000.png
export/idle/001.png
…
export/walk/000.png
…
```

**File → Export → Export As…** (or Export Sprite Sheet → output as sequence).

Tips:
- Same canvas size every frame
- Feet near bottom center
- Face one direction only (game flips for left/right)
- Trim: off (keeps alignment)

Suggested FPS: idle 6–8 · walk 10–12 · actions 8–12

## Option B — Sprite sheet + JSON

Export into `export/`:

```text
export/Jada.png
export/Jada.json
```

**File → Export Sprite Sheet**
- Layout: Rows by tag (or Packed)
- JSON Data: Hash or Array
- Border padding: 1–2 px
- Trim: off

## When you’re done

Tell the agent which option you used (A or B) and the FPS.
Frames will be wired into `Player` and copied into `Assets.xcassets`.

## Do not put exports in

`Outrage_Odyssey_Project/Assets.xcassets` yourself unless asked — drop them here first.
