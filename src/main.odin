package main

import "core:fmt"
import "core:strings"
import "core:unicode/utf8"
import "vendor:microui"
import "vendor:raylib"

main :: proc() {
	raylib.SetConfigFlags({.VSYNC_HINT})
	raylib.SetTargetFPS(0)

	WINDOWS_WIDTH: i32 = 800
	WINDOWS_HEIGHT: i32 = 800

	raylib.InitWindow(WINDOWS_WIDTH, WINDOWS_HEIGHT, "JMP")
	defer raylib.CloseWindow()

	raylib.InitAudioDevice()
	defer raylib.CloseAudioDevice()

	ctx := new(microui.Context)
	microui.init(ctx)

	ctx.text_width = textWidth
	ctx.text_height = textHeight

	sound: raylib.Sound = raylib.LoadSound("./a.mp3")
	defer raylib.UnloadSound(sound)

	for (!raylib.WindowShouldClose()) {
		updateInput(ctx)

		microui.begin(ctx)

		if (microui.begin_window(
				   ctx,
				   "Music Player",
				   {0, 0, WINDOWS_WIDTH, WINDOWS_HEIGHT},
				   {.NO_RESIZE, .NO_TITLE},
			   )) {
			microui.layout_row(ctx, {0}, 30)

			microui.label(ctx, "TEST")

			if (.SUBMIT in microui.button(ctx, "test")) {
				fmt.println("PRESS")
				raylib.PlaySound(sound)
			}

			microui.end_window(ctx)
		}

		microui.end(ctx)

		raylib.BeginDrawing()
		raylib.ClearBackground(raylib.Color{30, 30, 30, 255})

		drawCommands(ctx)

		raylib.EndDrawing()
	}

	free_all()
}

updateInput :: proc(ctx: ^microui.Context) {
	mouse := raylib.GetMousePosition()

	microui.input_mouse_move(ctx, i32(mouse.x), i32(mouse.y))

	if raylib.IsMouseButtonPressed(.LEFT) {
		microui.input_mouse_down(ctx, i32(mouse.x), i32(mouse.y), microui.Mouse.LEFT)
	}

	if raylib.IsMouseButtonReleased(.LEFT) {
		microui.input_mouse_up(ctx, i32(mouse.x), i32(mouse.y), microui.Mouse.LEFT)
	}

	wheel := raylib.GetMouseWheelMove()

	if wheel != 0 {
		microui.input_scroll(ctx, 0, i32(wheel * -30))
	}

	for {
		character := raylib.GetCharPressed()

		if character == 0 {
			break
		}

		microui.input_text(ctx, utf8.runes_to_string({character}))
	}
}

drawCommands :: proc(ctx: ^microui.Context) {
	cmd: ^microui.Command

	for microui.next_command(ctx, &cmd) {
		switch v in cmd.variant {
		case ^microui.Command_Rect:
			raylib.DrawRectangle(v.rect.x, v.rect.y, v.rect.w, v.rect.h, color(v.color))

		case ^microui.Command_Text:
			raylib.DrawText(strings.clone_to_cstring(v.str), v.pos.x, v.pos.y, 16, color(v.color))

		case ^microui.Command_Icon:

		case ^microui.Command_Clip:
			raylib.BeginScissorMode(v.rect.x, v.rect.y, v.rect.w, v.rect.h)

		case ^microui.Command_Jump:
		}

		raylib.EndScissorMode()
	}
}

color :: proc(c: microui.Color) -> raylib.Color {
	return raylib.Color{c.r, c.g, c.b, c.a}
}

textWidth :: proc(font: microui.Font, str: string) -> i32 {
	return 16
}

textHeight :: proc(font: microui.Font) -> i32 {
	return 16
}
