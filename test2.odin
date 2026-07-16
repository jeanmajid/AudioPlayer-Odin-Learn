package main

import "core:fmt"
import "core:strings"
import "core:unicode/utf8"
import "vendor:microui"
import "vendor:raylib"

main :: proc() {
	raylib.SetConfigFlags({.VSYNC_HINT})
	raylib.SetTargetFPS(0)

	raylib.InitWindow(800, 600, "Odin microui + raylib")
	defer raylib.CloseWindow()

	ctx := new(microui.Context)
	microui.init(ctx)

	ctx.text_width = textWidth
	ctx.text_height = textHeight

	for (!raylib.WindowShouldClose()) {
		update_input(ctx)

		microui.begin(ctx)

		if (microui.begin_window(ctx, "My Window", {10, 10, 220, 120})) {
			microui.layout_row(ctx, {0}, 30)

			microui.label(ctx, "Hello from Odin!")

			if (.SUBMIT in microui.button(ctx, "test")) {
				fmt.println("PRESS")
			}

			microui.end_window(ctx)
		}

		microui.end(ctx)

		raylib.BeginDrawing()
		raylib.ClearBackground(raylib.Color{30, 30, 30, 255})

		draw_commands(ctx)

		raylib.EndDrawing()
	}

	free_all()
}

update_input :: proc(ctx: ^microui.Context) {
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
		c := raylib.GetCharPressed()

		if c == 0 {
			break
		}

		microui.input_text(ctx, utf8.runes_to_string({c}))
	}
}

draw_commands :: proc(ctx: ^microui.Context) {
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
