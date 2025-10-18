const std = @import("std");
const builtin = @import("builtin");
const c_interop = @import("c.zig");

const c = c_interop.c;

pub const Renderer = struct {
    vk_instance: c.VkInstance,

    const Self = @This();

    pub fn new() !Self {
        var self: Self = undefined;
        try self.init();
        return self;
    }

    fn init(self: *Self) !void {
        _ = self;
        if (c.volkInitialize() != 0) {
            std.log.err("failed to initialize volk", .{});
            return error.VulkanInitFailed;
        }

        const appInfo: c.VkInstanceCreateInfo = .{
            .pApplicationInfo = &.{
                .sType = c.VK_STRUCTURE_TYPE_APPLICATION_INFO,
                .pApplicationName = "Citrus",
                .applicationVersion = c.VK_MAKE_VERSION(1, 0, 0),
                .pEngineName = "Citrus",
                .engineVersion = c.VK_MAKE_VERSION(1, 0, 0),
                .apiVersion = c.VK_API_VERSION_1_1,
            },
            .enabledExtensionCount = 0,
            .ppEnabledExtensionNames = null,
        };

        _ = appInfo;
    }
};
