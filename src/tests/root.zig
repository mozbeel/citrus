const std = @import("std");
const citrus = @import("citrus");
const c = @import("c.zig").c;

test "Basic Cube" {
    std.debug.print("running\n", .{});
    if (!c.SDL_Init(c.SDL_INIT_VIDEO)) {
        return error.CouldntInitializeSDL3;
    }
    defer c.SDL_Quit();

    std.debug.print("running\n", .{});

    const window: ?*c.SDL_Window = c.SDL_CreateWindow("Citrus!", 640, 480, c.SDL_WINDOW_RESIZABLE);
    if (window == null) {
        return error.CouldntCreateWindow;
    }
    defer c.SDL_DestroyWindow(window);

    _ = c.SDL_ShowWindow(window);

    _ = try citrus.vk.Renderer.new();

    var quit: bool = false;
    var event: c.SDL_Event = undefined;
    while (!quit) {
        while (c.SDL_PollEvent(&event)) {
            switch (event.type) {
                c.SDL_EVENT_QUIT => {
                    quit = true;
                },
                else => {},
            }
        }
    }

    std.debug.print("Yup working", .{});
}
