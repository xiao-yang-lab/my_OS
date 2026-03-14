# MyOS 项目创建完成 ✅

你的小型 x86 32 位操作系统项目已经完全创建！以下是项目概览和后续步骤。

## 📁 项目位置

```
C:\Users\86152\Documents\my_os
```

## 📦 项目包含的文件

### 核心源代码
- **src/boot.asm** - 512 字节的 BIOS 引导扇区
- **src/loader.asm** - 32 位保护模式加载器，包含 GDT 设置
- **src/kernel.c** - C 语言内核主函数
- **src/vga.c** - VGA 文本驱动实现

### 头文件
- **include/types.h** - 基本类型定义（适用于 Freestanding 环境）
- **include/vga.h** - VGA 驱动接口

### 构建文件
- **Makefile** - 完整的编译链接脚本
- **kernel.ld** - 链接脚本

### 配置和文档
- **README.md** - 详细的项目文档
- **WSL_GUIDE.md** - Windows WSL2 开发指南
- **QUICKREF.md** - 快速参考卡
- **.vscode/tasks.json** - VS Code 构建任务
- **.vscode/c_cpp_properties.json** - C/C++ IntelliSense 配置
- **.vscode/settings.json** - VS Code 编辑器设置

## 🚀 快速开始步骤

### 第 1 步：安装 WSL2 和开发工具（Windows 用户）

在 PowerShell (管理员) 中运行：

```powershell
wsl --install -d Ubuntu-20.04
```

等待安装完成，然后在 Ubuntu 终端中运行：

```bash
sudo apt update && sudo apt install -y build-essential nasm qemu-system-x86 gcc-multilib binutils
```

### 第 2 步：在 VS Code 中打开项目

在 VS Code 中打开文件夹：
- **File** → **Open Folder**
- 选择 `C:\Users\86152\Documents\my_os`

### 第 3 步：编译操作系统

**选项 A：在 WSL2 中编译（推荐）**

打开 WSL2 终端：

```bash
cd /mnt/c/Users/86152/Documents/my_os
make all
make run
```

**选项 B：在 VS Code 中编译**

按 `Ctrl+Shift+B` 运行编译任务。

### 第 4 步：查看结果

QEMU 应该显示：

```
================================
    Welcome to MyOS Kernel!    
================================

Boot loader initialized successfully.
Entered 32-bit protected mode.
VGA text driver is operational.

System Information:
- Architecture: x86 32-bit
- Display: VGA Text Mode (80x25)
- Memory: Freestanding Environment

Kernel initialization complete.
Waiting for interrupts...
```

## 🏗️ 项目架构

```
Boot Process Flow:
    ┌─────────────────────────┐
    │  BIOS Bootloader        │
    │  (Power On)             │
    └────────────┬────────────┘
                 │
                 ▼
    ┌─────────────────────────┐
    │  boot.asm (0x7C00)      │
    │  - 16-bit Real Mode     │
    │  - Print "Hello"        │
    │  - Jump to 0x8000       │
    └────────────┬────────────┘
                 │
                 ▼
    ┌─────────────────────────┐
    │  loader.asm (0x8000)    │
    │  - Setup GDT            │
    │  - Enter Protected Mode │
    │  - Setup Stack          │
    │  - Call kernel_main()   │
    └────────────┬────────────┘
                 │
                 ▼
    ┌─────────────────────────┐
    │  kernel.c               │
    │  - Initialize VGA       │
    │  - Print System Info    │
    │  - Wait for Interrupts  │
    └─────────────────────────┘
```

## 📚 文件说明

### boot.asm
- 位于磁盘的第一个扇区（LBA 0）
- BIOS 将其加载到 0x7C00
- 必须正好 512 字节，末尾为 `0x55AA` 启动签名
- 使用 BIOS 中断 `int 0x10` 打印文字
- 使用 `int 0x10` 函数 0E 打印字符（Teletype 模式）

### loader.asm
- 加载到 0x8000（由 boot.asm 跳转）
- 定义 GDT（全局描述符表）
  - 空描述符（必需）
  - 代码段描述符
  - 数据段描述符
- 进入 32 位保护模式
- 设置 32 位段寄存器和栈
- 调用 C 函数 `kernel_main()`

### kernel.c
- C 语言的入口点
- 初始化 VGA 驱动
- 打印欢迎消息
- 进入无限循环（`while (1) hlt`）

### vga.c / vga.h
- 直接操作 VGA 显存（0xB8000）
- 支持 80x25 文本模式
- 功能函数：
  - `vga_init()` - 初始化（清屏、重置光标）
  - `vga_clear()` - 清屏
  - `vga_putchar()` - 输出单个字符
  - `vga_write_string()` - 输出字符串
  - `vga_set_color()` - 设置文字颜色
  - 自动处理换行（`\n`）、回车（`\r`）、制表符（`\t`）
  - 屏幕满时自动滚屏

## 🔧 Makefile 目标

| 目标 | 说明 |
|-----|------|
| `make all` | 编译并生成操作系统镜像（`build/os.img`） |
| `make run` | 编译并在 QEMU 中运行 |
| `make debug` | 编译并启动 QEMU 调试模式 |
| `make clean` | 删除所有生成的文件 |
| `make help` | 显示帮助信息 |

## 💡 修改代码示例

### 修改欢迎消息

编辑 `src/kernel.c`：

```c
void kernel_main(void) {
    vga_init();
    vga_write_string("Custom Welcome Message!\n");
    while (1) {
        __asm__("hlt");
    }
}
```

### 修改输出颜色

```c
void kernel_main(void) {
    vga_init();
    vga_set_color(VGA_COLOR_LIGHT_GREEN);
    vga_write_string("Green Text\n");
    while (1) {
        __asm__("hlt");
    }
}
```

### 添加更多输出

```c
void kernel_main(void) {
    vga_init();
    vga_write_string("Line 1\n");
    vga_write_string("Line 2\n");
    vga_write_string("Line 3\n");
    while (1) {
        __asm__("hlt");
    }
}
```

修改后运行 `make run` 查看结果。

## 📖 学习资源

- **OSDev.org** - https://wiki.osdev.org/
  - 保护模式指南
  - x86 汇编教程
  - 系统开发技巧

- **NASM 汇编文档** - https://www.nasm.us/doc/
  - 语法参考
  - 指令集

- **Linux 0.11 源码** - https://github.com/kaeptn0/linux0.11
  - 真实操作系统实现参考
  - 进程管理、内存管理等

- **xv6 教学操作系统** - https://github.com/mit-pdos/xv6-public
  - MIT 的教学操作系统
  - 清晰的代码结构

## 🎯 下一步开发建议

### 初级项目（推荐先做）
1. **添加更多字符串输出**
   - 修改 VGA 驱动支持不同的颜色
   - 实现 `printf` 式的格式化输出

2. **系统信息显示**
   - 检测 CPU 型号
   - 显示可用内存
   - 显示启动参数

3. **简单的键盘驱动**
   - 读取键盘端口 (0x60)
   - 处理键盘中断 (IRQ 1)
   - 实现简单的命令行

### 中级项目
4. **中断处理 (IDT)**
   - 设置中断描述符表
   - 实现异常处理程序
   - 时钟中断处理

5. **内存管理**
   - 实现物理内存分配器
   - 简单的分页机制
   - 内存映射

6. **多任务/进程**
   - 任务状态段 (TSS)
   - 上下文切换
   - 简单调度算法

### 高级项目
7. **文件系统**
   - 磁盘 I/O 驱动
   - 文件系统实现 (FAT12 或 EXT2)
   - 文件读写操作

8. **用户空间**
   - 用户模式代码执行
   - 系统调用接口
   - 特权级别管理

## 🐛 常见问题

**Q: QEMU 无法启动？**
A: 确保 `qemu-system-i386` 已安装。在 WSL2 中可能需要：
```bash
sudo apt install qemu-system-x86
```

**Q: 编译失败？**
A: 确保安装了所有必需的工具：
```bash
sudo apt install build-essential nasm gcc-multilib binutils
```

**Q: 如何在 VS Code 中调试？**
A: 运行 `make debug`，然后在另一个终端连接 GDB：
```bash
gdb build/kernel.elf
(gdb) target remote localhost:1234
(gdb) break kernel_main
(gdb) continue
```

**Q: 如何修改输出分辨率？**
A: 当前固定为 80x25 文本模式。要改变需要修改：
- `src/vga.c` 中的 `VGA_WIDTH` 和 `VGA_HEIGHT`
- 图形模式需要额外的 BIOS 调用和驱动

## 🔗 相关文档

- 详细说明：查看 `README.md`
- 快速参考：查看 `QUICKREF.md`
- WSL2 开发：查看 `WSL_GUIDE.md`

## ✨ 总结

你现在有了一个完整的、可以立即构建和运行的 x86 操作系统项目！

**关键特点：**
- ✅ 完整的引导链
- ✅ 从实模式到保护模式的切换
- ✅ GDT 和段管理
- ✅ 可工作的 VGA 文本驱动
- ✅ 完整的编译工具链
- ✅ Freestanding C 环境（无标准库依赖）
- ✅ VS Code 集成和 WSL2 支持

祝你开发顺利！🎉

---

**问题或改进建议？** 参考项目文档或查看 QUICKREF.md！
