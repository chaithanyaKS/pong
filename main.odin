package main

import "core:fmt"
import "core:strings"
import rl "vendor:raylib"

SCREEN_WIDTH :: 1920
SCREEN_HEIGHT :: 1080

PADDLE_HEIGHT :: 200
PADDLE_WIDTH :: 10
PADDLE_SPEED :: 500

BALL_RADIUS :: 15
BALL_SPEED :: 500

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
	ball_reset(&game.ball)

	game.score = {0, 0}
	game.ball.direction_y = .BALL_DOWN
	game.ball.direction_x = .BALL_RIGHT
}

Ball :: struct {
	pos:         rl.Vector2,
	radius:      f32,
	direction_y: enum {
		BALL_UP,
		BALL_DOWN,
	},
	direction_x: enum {
		BALL_LEFT,
		BALL_RIGHT,
	},
}

ball_reset :: proc(ball: ^Ball) {
	ball.pos = {SCREEN_WIDTH / 2, SCREEN_HEIGHT / 2}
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

	score_right := strings.clone_to_cstring(fmt.tprint(game.score[1]))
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

game_handle_input :: proc(game: ^Game, dt: f32) {
	if rl.IsKeyDown(.UP) {
		new_pos := game.paddle_right.pos.y - PADDLE_SPEED * dt
		game.paddle_right.pos.y = max(0, new_pos)
	}

	if rl.IsKeyDown(.DOWN) {
		new_pos := game.paddle_right.pos.y + PADDLE_SPEED * dt
		game.paddle_right.pos.y = min(SCREEN_HEIGHT - game.paddle_right.dimension[1], new_pos)
	}


	if rl.IsKeyDown(.W) {
		new_pos := game.paddle_left.pos.y - PADDLE_SPEED * dt
		game.paddle_left.pos.y = max(0, new_pos)
	}

	if rl.IsKeyDown(.S) {
		new_pos := game.paddle_left.pos.y + PADDLE_SPEED * dt
		game.paddle_left.pos.y = min(SCREEN_HEIGHT - game.paddle_left.dimension[1], new_pos)
	}
}


game_handle_ball_update :: proc(game: ^Game, dt: f32) {
	if game.ball.pos.y >= SCREEN_HEIGHT - game.ball.radius {
		game.ball.direction_y = .BALL_UP
	} else if game.ball.pos.y <= game.ball.radius {
		game.ball.direction_y = .BALL_DOWN
	}

	if game.ball.direction_y == .BALL_UP {
		game.ball.pos.y -= BALL_SPEED * dt
	} else if game.ball.direction_y == .BALL_DOWN {
		game.ball.pos.y += BALL_SPEED * dt
	}

	if game.ball.direction_x == .BALL_RIGHT {
		game.ball.pos.x += BALL_SPEED * dt
	} else if game.ball.direction_x == .BALL_LEFT {
		game.ball.pos.x -= BALL_SPEED * dt
	}

	if game.ball.pos.x >= SCREEN_WIDTH - game.ball.radius {
		game.score[0] += 1
		ball_reset(&game.ball)
	} else if game.ball.pos.x <= game.ball.radius {
		game.score[1] += 1
		ball_reset(&game.ball)
	}

}


game_handle_ball_collision :: proc(game: ^Game) {
	if game.ball.direction_x == .BALL_RIGHT {
		rec := rl.Rectangle {
			game.paddle_right.pos[0],
			game.paddle_right.pos[1],
			game.paddle_right.dimension[0],
			game.paddle_right.dimension[1],
		}
		if rl.CheckCollisionCircleRec(game.ball.pos, game.ball.radius, rec) {
			game.ball.direction_x = .BALL_LEFT
		}

	} else if game.ball.direction_x == .BALL_LEFT {
		rec := rl.Rectangle {
			game.paddle_left.pos[0],
			game.paddle_left.pos[1],
			game.paddle_left.dimension[0],
			game.paddle_left.dimension[1],
		}
		if rl.CheckCollisionCircleRec(game.ball.pos, game.ball.radius, rec) {
			game.ball.direction_x = .BALL_RIGHT
		}

	}

}


game_draw_debug_panel :: proc(game: Game) {
	ball_text := strings.clone_to_cstring(
		fmt.tprintf("Ball Pos X: %.2f Y:%.2f", game.ball.pos.x, game.ball.pos.y),
	)
	rl.DrawText(ball_text, 10, 10, 30, rl.GREEN)
}

main :: proc() {
	game: Game
	game_init(&game)
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Pong")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)


	for !rl.WindowShouldClose() {
		frame_time := rl.GetFrameTime()
		game_handle_ball_update(&game, frame_time)
		game_handle_ball_collision(&game)
		game_handle_input(&game, frame_time)
		game_draw(game)
		game_draw_debug_panel(game)
	}

}
