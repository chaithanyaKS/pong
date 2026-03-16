package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

SCREEN_WIDTH :: 1920
SCREEN_HEIGHT :: 1080

PADDLE_HEIGHT :: 200
PADDLE_WIDTH :: 10

BALL_RADIUS :: 15

SCORE_FONT_SIZE :: 60
SCORE_POS_Y :: 10

Game :: struct {
	paddle_left:  Paddle,
	paddle_right: Paddle,
	ball:         Ball,
	score:        [2]i32,
}

game_init :: proc(game: ^Game) {
	paddle_center := (SCREEN_HEIGHT / 2) - (PADDLE_HEIGHT / 2)
	game.paddle_left.dimension = {PADDLE_WIDTH, PADDLE_HEIGHT}
	game.paddle_left.pos = {1, f32(paddle_center)}

	game.paddle_right.dimension = {PADDLE_WIDTH, PADDLE_HEIGHT}
	game.paddle_right.pos = {SCREEN_WIDTH - PADDLE_WIDTH + 1, f32(paddle_center)}

	game.ball.radius = BALL_RADIUS
	game.ball.pos = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2}

	game.score = {0, 0}
}

Ball :: struct {
	pos:    rl.Vector2,
	radius: f32,
}

Paddle :: struct {
	pos:       rl.Vector2,
	dimension: rl.Vector2,
}


game_draw_board :: proc(game: Game) {
	screen_center := i32(SCREEN_WIDTH / 2)
	rl.DrawLine(screen_center, 0, screen_center, SCREEN_HEIGHT, rl.WHITE)
}

game_draw_paddle :: proc(game: Game) {
	rl.DrawRectangleV(game.paddle_left.pos, game.paddle_left.dimension, rl.WHITE)
	rl.DrawRectangleV(game.paddle_right.pos, game.paddle_left.dimension, rl.WHITE)
}

game_draw_ball :: proc(game: Game) {
	rl.DrawCircleV(game.ball.pos, game.ball.radius, rl.WHITE)
}


game_draw_score :: proc(game: Game) {
	score_left := strings.clone_to_cstring(fmt.tprint(game.score[0]))
	rl.DrawText(score_left, SCREEN_WIDTH / 4, SCORE_POS_Y, SCORE_FONT_SIZE, rl.WHITE)

	score_right := strings.clone_to_cstring(fmt.tprint(game.score[0]))
	rl.DrawText(
		score_right,
		SCREEN_WIDTH - (SCREEN_WIDTH / 4),
		SCORE_POS_Y,
		SCORE_FONT_SIZE,
		rl.WHITE,
	)
}

game_draw :: proc(game: Game) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)
	game_draw_board(game)
	game_draw_score(game)
	game_draw_paddle(game)
	game_draw_ball(game)
	rl.EndDrawing()
}

game_handle_input :: proc(game: ^Game) {
	if rl.IsKeyDown(.UP) {
		new_pos := game.paddle_right.pos.y - 10
		game.paddle_right.pos.y = max(0, new_pos)
	}

	if rl.IsKeyDown(.DOWN) {
		new_pos := game.paddle_right.pos.y + 10
		game.paddle_right.pos.y = min(SCREEN_HEIGHT - game.paddle_right.dimension[1], new_pos)
	}


	if rl.IsKeyDown(.W) {
		new_pos := game.paddle_left.pos.y - 10
		game.paddle_left.pos.y = max(0, new_pos)
	}

	if rl.IsKeyDown(.S) {
		new_pos := game.paddle_left.pos.y + 10
		game.paddle_left.pos.y = min(SCREEN_HEIGHT - game.paddle_left.dimension[1], new_pos)
	}
}

main :: proc() {
	game: Game
	game_init(&game)
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Pong")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)


	for !rl.WindowShouldClose() {
		game_handle_input(&game)
		game_draw(game)
	}

}
