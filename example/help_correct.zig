const clap = @import("clap");
const std = @import("std");

/// 正确的帮助示例
pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    // 使用clap.parseParamsComptime定义参数
    const params = comptime clap.parseParamsComptime(
        \\-h, --help     Display this help message
        \\-v, --version  Display version information
        \\
    );

    // 使用默认选项生成帮助信息
    const default_opt = clap.HelpOptions{};
    try clap.help(stdout, clap.Help, &params, default_opt);
}
