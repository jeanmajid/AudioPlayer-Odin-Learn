package main

import "vendor:raylib"

main :: proc() {
	test := new(int)

	WINDOW_WIDTH: i32 = 500
	WINDOW_HEIGHT: i32 = 500
	MOVEMENT_SPEED: f32 = 0.1

	raylib.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "test")

	position: raylib.Vector2 = {f32(WINDOW_WIDTH / 2), f32(WINDOW_HEIGHT / 2)}

	for (!raylib.WindowShouldClose()) {
		raylib.BeginDrawing()
		raylib.ClearBackground(raylib.BLACK)

		raylib.DrawCircle(i32(position.x), i32(position.y), 5, raylib.RED)

		mousePosition := raylib.GetMousePosition()

		moveDirection: raylib.Vector2 = raylib.Vector2Normalize(mousePosition - position) * 0.1
		position += moveDirection

		raylib.PollInputEvents()
		raylib.EndDrawing()
	}

    free_all();
}

// package main

// import "vendor:glfw"

// main :: proc() {
//     glfw.Init();
//     window := glfw.CreateWindow(800, 800, "test", nil, nil);

//     glfw.MakeContextCurrent(window);
//     glfw.SwapInterval(1);

//     for (!glfw.WindowShouldClose(window)) {
//         glfw.SwapBuffers(window);
//         glfw.PollEvents();
//     }

//     glfw.Terminate();
// }
