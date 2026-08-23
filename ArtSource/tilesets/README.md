# Diner tilesets

- `diner-iso-walls-floors.png` — floors + walls (64×32 / 64×80)
- `diner-iso-furniture.png` — SE furniture/props (3 rows, variable width)

Rebuild: `python3 tools/build_diner_iso_tiles.py`  
Furniture: `python3 tools/slice_diner_furniture.py` → `godot/assets/props/`  
SW twins: flip in engine.
