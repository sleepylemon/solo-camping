extends Resource
## Shared catalog data. Each session keeps its own locations and orientations.
@export var display_name: String
## Zero cells means the item mounts on another piece of gear.
@export_range(0, 2) var ground_cells := 1
## Packed frame in the shared gear atlas. Dedicated sprites use -1.
@export var atlas_index := -1
