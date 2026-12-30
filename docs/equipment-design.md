# Arrival & camp setup

The camper starts at Pine Lake in the morning. A stationary green SUV (3×2 tile
footprint, reserved in navigation) contains tent, fire kit, table and chair.
The player approaches the rear, opens the trunk, selects one item, carries it
to camp and places it on a nearby empty tile. No magically spawning equipment.
Pack gear with empty hands, then carry it back and return to the trunk.

One unique ID per item: trunk -> held -> placed -> held -> trunk. EquipmentSystem
owns state and does not depend on UI or rendering. The scene coordinates reach,
navigation, placement and hand exclusivity with the independent WoodSystem.
Equipment is solid when deployed. Fire must be doused before it is packed; its
fuel is reset on packing. Table and chair are currently static props; a future
coffee subsystem can place and use equipment on the table and allow seated rest.

## Controls
- Click SUV, walk to the rear, R to open trunk, use item button.
- Walk freely carrying gear. R enters placement; click a clear tile within 3 tiles.
- Click deployed equipment and R to pack. E is tent shortcut. F toggles fire when
  nearby; R feeds small wood; Q packs an unlit fire kit.
- At trunk, Return held gear. Escape cancels placement and closes trunk.
- Wood and equipment cannot be carried together. No loose gear drop yet;
  place or return held gear before chopping/picking up wood.
