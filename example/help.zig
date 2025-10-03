const clap = @import("clap");
const std = @import("std");
const fs = std.fs;

/// 示例：展示如何使用clap.help和clap.helpToFile函数生成命令行帮助信息
///
/// 这个示例演示了：
/// 1. 如何使用clap.Help作为参数ID类型
/// 2. 如何配置HelpOptions来控制输出格式
/// 3. 不同参数类型的处理方式
/// 4. 典型的使用场景和返回值说明
/// 5. help和helpToFile函数的区别和使用场景
pub fn main() !void {
    // 使用clap.parseParamsComptime定义参数，这是更简单的方法
    const params = comptime clap.parseParamsComptime(
        \\-h, --help         显示帮助信息并退出程序
        \\-v, --version      显示版本信息并退出程序
        \\    --config <str> 指定配置文件路径
        \\-o, --output <str> 指定输出文件路径，默认为标准输出
        \\-V, --verbose      启用详细输出模式，可以多次使用增加详细程度
        \\
    );

    // 演示help函数的使用（需要手动处理写入器）
    try demonstrateHelpFunction(&params);

    // 演示helpToFile函数的使用（更简单的文件输出方式）
    try demonstrateHelpToFileFunction(&params);
}

/// 演示help函数的使用方式
fn demonstrateHelpFunction(params: []const clap.Param(clap.Help)) !void {
    // 使用标准输出文件并创建带缓冲的写入器
    const file: fs.File = .stdout();

    var buf: [1024]u8 = undefined;
    var bw = file.writer(&buf);
    const w = &bw.interface;

    try w.writeAll("=== help函数演示 ===\n\n");
    try w.writeAll("help函数需要手动创建写入器，适合需要精细控制输出的场景\n\n");

    // 演示不同的HelpOptions配置
    try demonstrateDefaultOptions(w, params);
    try w.writeAll("\n");
    try w.splatByteAll('=', 60);
    try w.writeAll("\n\n");
    try demonstrateCustomOptions(w, params);

    try w.flush();
}

/// 演示helpToFile函数的使用方式
fn demonstrateHelpToFileFunction(params: []const clap.Param(clap.Help)) !void {
    // 直接使用标准输出文件
    const file: fs.File = .stdout();

    var buf: [1024]u8 = undefined;
    var bw = file.writer(&buf);
    const w = &bw.interface;

    try w.writeAll("\n=== helpToFile函数演示 ===\n\n");
    try w.writeAll("helpToFile函数直接接受文件参数，使用更简单\n\n");

    // 演示helpToFile函数的使用
    try demonstrateHelpToFileDefault(file, params);
    try w.writeAll("\n");
    try w.splatByteAll('=', 60);
    try w.writeAll("\n\n");
    try demonstrateHelpToFileCustom(file, params);

    try w.flush();
}

/// 演示默认选项配置下的帮助输出
fn demonstrateDefaultOptions(writer: *std.Io.Writer, params: []const clap.Param(clap.Help)) !void {
    try writer.writeAll("=== 默认配置的帮助输出 ===\n\n");

    // 使用默认选项
    const default_opt = clap.HelpOptions{};

    try clap.help(writer, clap.Help, params, default_opt);
}

/// 演示自定义选项配置下的帮助输出
fn demonstrateCustomOptions(writer: *std.Io.Writer, params: []const clap.Param(clap.Help)) !void {
    try writer.writeAll("=== 自定义配置的帮助输出 ===\n\n");

    // 自定义选项配置
    const custom_opt = clap.HelpOptions{
        .indent = 4, // 缩进4个空格
        .description_indent = 8, // 描述缩进8个空格
        .spacing_between_parameters = 2, // 参数间空2行
        .max_width = 60, // 最大宽度60字符
        .description_on_new_line = true, // 描述在新行显示
        .markdown_lite = true, // 启用轻量级markdown支持
    };

    try clap.help(writer, clap.Help, params, custom_opt);
}

/// 演示helpToFile函数的默认配置使用
fn demonstrateHelpToFileDefault(file: fs.File, params: []const clap.Param(clap.Help)) !void {
    var buf: [1024]u8 = undefined;
    var bw = file.writer(&buf);
    const w = &bw.interface;

    try w.writeAll("=== helpToFile默认配置 ===\n\n");

    // 使用默认选项调用helpToFile函数
    const default_opt = clap.HelpOptions{};
    try clap.helpToFile(file, clap.Help, params, default_opt);

    try w.flush();
}

/// 演示helpToFile函数的自定义配置使用
fn demonstrateHelpToFileCustom(file: fs.File, params: []const clap.Param(clap.Help)) !void {
    var buf: [1024]u8 = undefined;
    var bw = file.writer(&buf);
    const w = &bw.interface;

    try w.writeAll("=== helpToFile自定义配置 ===\n\n");

    // 自定义选项配置
    const custom_opt = clap.HelpOptions{
        .indent = 2, // 缩进2个空格
        .description_indent = 6, // 描述缩进6个空格
        .spacing_between_parameters = 1, // 参数间空1行
        .max_width = 70, // 最大宽度70字符
        .description_on_new_line = false, // 描述在同一行显示
        .markdown_lite = false, // 禁用轻量级markdown支持
    };

    try clap.helpToFile(file, clap.Help, params, custom_opt);

    try w.flush();
}
