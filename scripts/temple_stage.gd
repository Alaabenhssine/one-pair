extends Node2D
## Retained draw commands for scenery that does not change during a room.
var world
func _draw():
 var r=world.app.room
 world.draw_door_art(self)
 for surface in r.surfaces:world.slab(surface,self)
 for ceiling in r.ceilings:world.GardenMechanisms.tunnel_sign(self,ceiling)
 world.slab(Rect2(0,1400,863,65),self)
