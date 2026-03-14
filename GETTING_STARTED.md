# 🚀 MyOS 项目初始化指南

欢迎！这是你的小型 x86 操作系统项目的快速启动指南。

## 📋 项目创建清单

✅ **源代码已创建**
- ✓ boot.asm - 512 字节 BIOS 引导扇区
- ✓ loader.asm - 32 位保护模式加载器
- ✓ kernel.c - C 语言内核
- ✓ vga.c - VGA 文本驱动

✅ **头文件已创建**
- ✓ types.h - 基本类型
- ✓ vga.h - VGA 驱动接口

✅ **构建系统已配置**
- ✓ Makefile - 完整的编译脚本
- ✓ kernel.ld - 链接脚本
- ✓ .vscode/ - VS Code 配置

✅ **文档已完成**
- ✓ README.md - 详细文档
- ✓ WSL_GUIDE.md - Windows 开发指南
- ✓ QUICKREF.md - 快速参考
- ✓ PROJECT_SUMMARY.md - 项目概览

## 🎯 完成时间顺序

### 第 1 步：准备开发环境（5 分钟）

如果你在 **Windows 上**：
1. 打开 PowerShell（管理员）
2. 运行：`wsl --install -d Ubuntu-20.04`
3. 等待安装完成
4. 打开 Ubuntu 终端

在 **Ubuntu/WSL2 终端** 中运行：
```bash
sudo apt update
sudo apt install -y build-essential nasm qemu-system-x86 gcc-multilib binutils
```

如果你在 **Linux/Mac 上**，直接在终端运行上面的安装命令。

### 第 2 步：打开项目（2 分钟）

在 VS Code 中：
1. `File` → `Open Folder`
2. 选择 `C:\Users\86152\Documents\my_os`（Windows）
   或 `/home/<username>/my_os`（Linux）

### 第 3 步：编译并运行（3 分钟）

**在 WSL2/Linux 终端中**运行：
```bash
cd /mnt/c/Users/86152/Documents/my_os  # Windows WSL2
# 或
cd ~/my_os  # Linux

make run
```

或**在 VS Code 中**：
- 按 `Ctrl+Shift+B` 编译
- 或按 `Ctrl+Shift+P`，选择"运行操作系统"

### 第 4 步：验证（1 分钟）

QEMU 窗口应该显示：
```
================================
    Welcome to MyOS Kernel!    
================================

Boot loader initialized successfully.
...
```

如果看到这个，恭喜！✅ 项目可以正常工作！

## 📁 项目结构概览

```
my_os/
├── src/
│   ├── boot.asm      → BIOS 引导扇区（实模式）
│   ├── loader.asm    → 保护模式加载器
│   ├── kernel.c      → 内核主程序
│   └── vga.c         → VGA 文本驱动
├── include/
│   ├── types.h       → 类型定义
│   └── vga.h         → VGA 驱动接口
├── build/            → 编译输出（自动创建）
├── Makefile          → 编译脚本
├── kernel.ld         → 链接脚本
├── README.md         → 详细文档
├── QUICKREF.md       → 快速参考卡
├── WSL_GUIDE.md      → WSL2 开发指南
├── PROJECT_SUMMARY.md → 项目概览
├── build.sh          → Linux/WSL2 编译脚本
└── build.bat         → Windows 快速启动脚本
```

## 🔧 常用命令

在项目目录中运行：

```bash
make all      # 编译生成操作系统镜像 (build/os.img)
make run      # 编译并在 QEMU 中运行
make debug    # 启动 QEMU 调试模式（需要 GDB）
make clean    # 删除所有生成的文件
make help     # 显示帮助信息
```

## 💻 VS Code 快捷键

- `Ctrl+Shift+B` - 编译（Build）
- `Ctrl+Shift+P` - 打开命令面板
  - 搜索"run task"选择"运行操作系统"

## 📝 修改代码示例

### 修改欢迎消息

编辑 `src/kernel.c`，找到 `kernel_main()` 函数：

```c
void kernel_main(void) {
    vga_init();

    // 修改这些字符串
    vga_write_string("Hello MyOS!\n");
    vga_write_string("Custom message here.\n");

    while (1) {
        __asm__("hlt");
    }
}
```

保存文件后运行 `make run`，修改内容会立即显示。

### 修改输出颜色

```c
void kernel_main(void) {
    vga_init();
    vga_set_color(VGA_COLOR_LIGHT_GREEN);
    vga_write_string("Green text!\n");
    vga_set_color(VGA_COLOR_LIGHT_RED);
    vga_write_string("Red text!\n");
    vga_set_color(VGA_COLOR_WHITE);
    while (1) {
        __asm__("hlt");
    }
}
```

可用颜色：`VGA_COLOR_BLACK`, `VGA_COLOR_BLUE`, `VGA_COLOR_GREEN` 等
详见 `QUICKREF.md`

## ❓ 快速问题解答

**Q: 我在 Windows 上，但不想用 WSL2 怎么办？**
A: 你需要安装原生的 GNU 工具链（NASM、GCC、LD）。推荐使用 MinGW-w64 或 MSYS2。但 WSL2 是推荐方案。

**Q: 编译失败，出现"gcc: command not found"？**
A: 在 WSL2 中运行：`sudo apt install gcc build-essential`

**Q: QEMU 无法启动？**
A: 在 WSL2 中运行：`sudo apt install qemu-system-x86`

**Q: 如何清理旧的编译文件？**
A: 运行：`make clean`

**Q: 如何只编译不运行？**
A: 运行：`make all`（不运行 QEMU）

**Q: 如何调试内核？**
A: 运行：`make debug`，然后在另一个终端：
```bash
gdb build/kernel.elf
(gdb) target remote localhost:1234
(gdb) break kernel_main
(gdb) continue
```

## 📚 推荐学习路径

1. **第 1 周：理解基础**
   - 学习 x86 实模式和保护模式
   - 理解 GDT 和段管理
   - 学习 NASM 汇编基础
   - 参考：QUICKREF.md，OSDev.org

2. **第 2 周：扩展功能**
   - 添加更多 VGA 驱动功能
   - 实现字符串输出库
   - 添加简单的内存管理

3. **第 3 周：中断和驱动**
   - 学习 IDT（中断描述符表）
   - 实现键盘驱动
   - 时钟中断处理

4. **第 4 周+：高级功能**
   - 进程管理
   - 虚拟内存
   - 文件系统

## 🔗 重要文件和链接

| 文件 | 用途 |
|-----|------|
| README.md | 完整的项目文档 |
| QUICKREF.md | 快速参考卡（指令、颜色代码等） |
| WSL_GUIDE.md | Windows WSL2 开发指南 |
| PROJECT_SUMMARY.md | 项目架构和设计文档 |

## 🎓 学习资源

- **OSDev.org** - https://wiki.osdev.org/ - 操作系统开发的权威资源
- **NASM 手册** - https://www.nasm.us/doc/ - 汇编语言参考
- **Linux 0.11** - https://github.com/kaeptn0/linux0.11 - 经典操作系统实现
- **xv6** - https://github.com/mit-pdos/xv6-public - MIT 教学操作系统

## ✨ 下一步

1. **立即尝试**：在 WSL2 中运行 `make run` 看看效果
2. **阅读代码**：理解 boot.asm 和 kernel.c 的工作原理
3. **修改代码**：尝试改变欢迎消息或颜色
4. **扩展功能**：按照学习路径添加新的驱动和功能

## 🎉 恭喜！

你现在拥有一个完整的、可以立即构建和运行的 x86 操作系统项目！

**关键成就：**
- ✅ 完整的引导链（从 BIOS 到 C 代码）
- ✅ 从实模式到保护模式的切换
- ✅ GDT 和内存段管理
- ✅ 可工作的 VGA 文本驱动
- ✅ 完整的开发环境设置

开始探索操作系统开发的世界吧！🚀

---

**需要帮助？**
- 查看 README.md（详细文档）
- 查看 QUICKREF.md（快速参考）
- 查看 WSL_GUIDE.md（Windows 开发指南）
- 访问 OSDev.org 获取更多资源

祝你开发顺利！
