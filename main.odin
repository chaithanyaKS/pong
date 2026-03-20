package main

import "core:fmt"
import "core:mem"
import "core:strings"
import rl "vendor:raylib"

SCREEN_WIDTH :: 1920
SCREEN_HEIGHT :: 1080

PADDLE_HEIGHT :: 200
PADDLE_WIDTH :: 10
PADDLE_SPEED :: 500

BALL_RADIUS :: 15
BALL_SPEED :: 500

TIMER_BOX_WIDTH :: 200
TIMER_BOX_HEIGHT :: 100

SCORE_FONT_SIZE :: 60
SCORE_POS_Y :: 10

MENU_TITLE_FONT_SIZE :: 80

Game :: struct {
	paddle_left:               Paddle,
	paddle_right:              Paddle,
	ball:                      Ball,
	score:                     [2]i32,
	state:                     enum {
		MENU,
		START,
		PLAYING,
		FINISH,
		RESET,
	},
	count_down_counter:        i32,
	count_down_timer_duration: f32,
	timer_duration:            f32,
}

game_init :: proc(game: ^Game) {
	paddle_center := (SCREEN_HEIGHT / 2) - (PADDLE_HEIGHT / 2)
	game.paddle_left.dimension = {PADDLE_WIDTH, PADDLE_HEIGHT}
	game.paddle_left.pos = {1, f32(paddle_center)}

	game.paddle_right.dimension = {PADDLE_WIDTH, PADDLE_HEIGHT}
	game.paddle_right.pos = {SCREEN_WIDTH - PADDLE_WIDTH + 1, f32(paddle_center)}

	game.ball.radius = BALL_RADIUS
	ball_reset(&game.ball)

	game.score = {1, 0}
	game.ball.direction_y = .BALL_DOWN
	game.ball.direction_x = .BALL_RIGHT
	game.state = .START
	game.count_down_counter = 3
	game.count_down_timer_duration = 4 // 3 sec
	// game.timer_duration = 5 * 60 // 5 mins
	game.timer_duration = 10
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
	rl.DrawLine(screen_center, TIMER_BOX_HEIGHT, screen_center, SCREEN_HEIGHT, rl.WHITE)
	rl.DrawLineEx({0, TIMER_BOX_HEIGHT}, {SCREEN_WIDTH, TIMER_BOX_HEIGHT}, 2, rl.WHITE)
}

game_draw_paddle :: proc(game: Game) {
	rl.DrawRectangleV(game.paddle_left.pos, game.paddle_left.dimension, rl.WHITE)
	rl.DrawRectangleV(game.paddle_right.pos, game.paddle_left.dimension, rl.WHITE)
}

game_draw_ball :: proc(game: Game) {
	rl.DrawCircleV(game.ball.pos, game.ball.radius, rl.WHITE)
}


game_draw_score :: proc(game: Game) {
	rl.DrawText(
		rl.TextFormat("%d", game.score[0]),
		SCREEN_WIDTH / 4,
		SCORE_POS_Y,
		SCORE_FONT_SIZE,
		rl.WHITE,
	)

	rl.DrawText(
		rl.TextFormat("%d", game.score[1]),
		SCREEN_WIDTH - (SCREEN_WIDTH / 4),
		SCORE_POS_Y,
		SCORE_FONT_SIZE,
		rl.WHITE,
	)
}

game_draw_menu :: proc(game: ^Game) {
	rl.DrawText(
		"PONG",
		(SCREEN_WIDTH / 2) - 100,
		(SCREEN_HEIGHT / 2) - 200,
		MENU_TITLE_FONT_SIZE,
		rl.WHITE,
	)
	button_w: f32 = 400
	button_h: f32 = 100
	button_x: f32 = (SCREEN_WIDTH / 2) - (button_w / 2)
	button_y: f32 = (SCREEN_HEIGHT / 2) - (button_h / 2)
	button_normal_color := rl.ColorToInt(rl.BLACK)
	button_border_normal_color := rl.ColorToInt(rl.WHITE)
	button_text_normal_color := rl.ColorToInt(rl.WHITE)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 50)
	rl.GuiSetStyle(.BUTTON, i32(rl.GuiControlProperty.BASE_COLOR_NORMAL), i32(button_normal_color))
	rl.GuiSetStyle(
		.BUTTON,
		i32(rl.GuiControlProperty.TEXT_COLOR_NORMAL),
		i32(button_text_normal_color),
	)
	rl.GuiSetStyle(
		.BUTTON,
		i32(rl.GuiControlProperty.BORDER_COLOR_NORMAL),
		i32(button_border_normal_color),
	)
	if rl.GuiButton({button_x, button_y, button_w, button_h}, "Start Game") {
		game.state = .START
	}

}

game_draw_count_down :: proc(game: ^Game, frame_time: f32) {
	if game.count_down_timer_duration > 0 {
		game.count_down_timer_duration -= frame_time
	} else {
		game.state = .PLAYING
	}
	time_duration := i32(game.count_down_timer_duration)
	secs := time_duration % 60
	rl.DrawText(
		rl.TextFormat("%d", secs),
		(SCREEN_WIDTH / 2) - SCORE_FONT_SIZE + 25,
		0,
		SCORE_FONT_SIZE + 50,
		rl.WHITE,
	)
}
game_draw_timer :: proc(game: ^Game, frame_time: f32) {
	if game.timer_duration > 0 {
		game.timer_duration -= frame_time
	} else {
		game.state = .FINISH
	}
	duration := i32(game.timer_duration)
	mins := duration / 60
	secs := duration % 60
	rl.DrawText(
		rl.TextFormat("%2d:%2d", mins, secs),
		(SCREEN_WIDTH / 2) - SCORE_FONT_SIZE - 20,
		0,
		SCORE_FONT_SIZE,
		rl.WHITE,
	)
}

game_draw :: proc(game: ^Game, frame_time: f32) {
	rl.BeginDrawing()
	rl.ClearBackground(rl.BLACK)
	if game.state == .MENU {
		game_draw_menu(game)

	} else if game.state == .PLAYING || game.state == .START {
		game_draw_board(game^)
		game_draw_score(game^)
		game_draw_paddle(game^)
		game_draw_ball(game^)

		if game.state == .START {
			game_draw_count_down(game, frame_time)
		} else {
			game_draw_timer(game, frame_time)
		}

	} else if game.state == .FINISH {
		str: cstring
		if game.score[0] > game.score[1] {
			str = rl.TextFormat("Player 1 Wins")
		} else if game.score[1] > game.score[0] {
			str = rl.TextFormat("Player 2 Wins")
		} else {
			str = rl.TextFormat("Draw")
		}
		x := (rl.GetScreenWidth() / 2) - i32((len(str) / 2) * 25)
		y := (rl.GetScreenHeight() / 2) - 50
		rl.DrawText(str, x, y, 50, rl.WHITE)
	}
	rl.EndDrawing()
}

game_handle_input :: proc(game: ^Game, dt: f32) {
	if rl.IsKeyDown(.UP) {
		new_pos := game.paddle_right.pos.y - PADDLE_SPEED * dt
		game.paddle_right.pos.y = max(TIMER_BOX_HEIGHT, new_pos)
	}

	if rl.IsKeyDown(.DOWN) {
		new_pos := game.paddle_right.pos.y + PADDLE_SPEED * dt
		game.paddle_right.pos.y = min(SCREEN_HEIGHT - game.paddle_right.dimension[1], new_pos)
	}


	if rl.IsKeyDown(.W) {
		new_pos := game.paddle_left.pos.y - PADDLE_SPEED * dt
		game.paddle_left.pos.y = max(TIMER_BOX_HEIGHT, new_pos)
	}

	if rl.IsKeyDown(.S) {
		new_pos := game.paddle_left.pos.y + PADDLE_SPEED * dt
		game.paddle_left.pos.y = min(SCREEN_HEIGHT - game.paddle_left.dimension[1], new_pos)
	}

	if game.state == .FINISH && rl.IsKeyPressed(.R) {
		game_init(game)
	}
}


game_handle_ball_update :: proc(game: ^Game, dt: f32) {
	if game.ball.pos.y >= SCREEN_HEIGHT - game.ball.radius {
		game.ball.direction_y = .BALL_UP
	} else if game.ball.pos.y <= TIMER_BOX_HEIGHT + game.ball.radius {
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
		context.temp_allocator,
	)
	rl.DrawText(ball_text, 10, 10, 30, rl.GREEN)
}

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)

		defer {
			if len(track.allocation_map) > 0 {
				fmt.eprintf("=== %v allocations not freed: ===\n", len(track.allocation_map))
				for _, entry in track.allocation_map {
					fmt.eprintf("- %v bytes @ %v\n", entry.size, entry.location)
				}
			}
			if len(track.bad_free_array) > 0 {
				fmt.eprintf("=== %v incorrect frees: ===\n", len(track.bad_free_array))
				for entry in track.bad_free_array {
					fmt.eprintf("- %p @ %v\n", entry.memory, entry.location)
				}
			}
			mem.tracking_allocator_destroy(&track)
		}
	}
	game: Game
	game_init(&game)
	rl.InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Pong")
	defer rl.CloseWindow()
	rl.SetTargetFPS(60)

	for !rl.WindowShouldClose() {
		frame_time := rl.GetFrameTime()
		if game.state == .PLAYING {
			game_handle_ball_update(&game, frame_time)
			game_handle_ball_collision(&game)
		}
		game_handle_input(&game, frame_time)
		game_draw(&game, frame_time)
	}

}
