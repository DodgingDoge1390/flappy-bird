extends Node

var last_score := 0
var best_score := 0
var has_played := false   # false on the very first start screen

func finish_game(score: int):
	last_score = score
	best_score = maxi(best_score, score)
	has_played = true
