class_name Move
extends Node2D

func move_sprite(sprite: Sprite2D, where_to_pos  :  Vector2) -> void:
	sprite.position = where_to_pos
