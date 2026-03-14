# MyOS 开发快速参考卡

## 快速启动

### 在 WSL2 中编译并运行

```bash
cd /mnt/c/Users/86152/Documents/my_os
make run          # 编译并运行
make clean        # 清理
```

### 在 VS Code 中快速编译

按 `Ctrl+Shift+B` 运行默认编译任务，或选择其他任务：
- **编译 (Make All)** - Ctrl+Shift+B
- **运行操作系统** - 从命令面板选择
- **调试** - 从命令面板选择
- **清理** - 从命令面板选择

## 项目结构

| 文件/目录 | 说明 |
|---------|------|
| `src/boot.asm` | 16 位引导加载程序 (512 字节) |
| `src/loader.asm` | 32 位内核加载器，设置 GDT |
| `src/kernel.c` | 内核主函数（C 语言入口点） |
| `src/vga.c` | VGA 文本驱动实现 |
| `include/types.h` | 基本类型定义 |
| `include/vga.h` | VGA 驱动头文件 |
| `kernel.ld` | 内核链接脚本 |
| `Makefile` | 编译脚本 |
| `build/` | 构建输出目录 |

## 内存布局

```
0x00007C00  ┌─────────────┐
            │ Boot Sector │ 512 字节
0x00007E00  ├─────────────┤
            │   Free      │
0x00008000  ├─────────────┤
            │ Loader +    │
            │ Kernel +    │
            │ Drivers     │ (可变大小)
            ├─────────────┤
            │   Free      │
0x00090000  ├─────────────┤
            │   Stack     │ (向下增长)
            │             │
0xB8000     ├─────────────┤
            │ VGA Buffer  │ (80x25 文本)
0xB8FA0     └─────────────┘
```

## VGA 颜色定义

```c
#define VGA_COLOR_BLACK        0
#define VGA_COLOR_BLUE         1
#define VGA_COLOR_GREEN        2
#define VGA_COLOR_CYAN         3
#define VGA_COLOR_RED          4
#define VGA_COLOR_MAGENTA      5
#define VGA_COLOR_BROWN        6
#define VGA_COLOR_LIGHT_GREY   7
#define VGA_COLOR_DARK_GREY    8
#define VGA_COLOR_LIGHT_BLUE   9
#define VGA_COLOR_LIGHT_GREEN  10
#define VGA_COLOR_LIGHT_CYAN   11
#define VGA_COLOR_LIGHT_RED    12
#define VGA_COLOR_LIGHT_MAGENTA 13
#define VGA_COLOR_LIGHT_YELLOW 14
#define VGA_COLOR_WHITE        15
```

## 常用 VGA 函数

```c
void vga_init(void);                    // 初始化 VGA 驱动
void vga_clear(void);                   // 清屏
void vga_putchar(char ch);              // 输出单个字符
void vga_write_string(const char *str); // 输出字符串
void vga_set_color(uint8_t color);      // 设置前景色
void vga_set_bg_color(uint8_t color);   // 设置背景色
```

## 修改内核代码示例

### 1. 修改欢迎消息

编辑 `src/kernel.c` 中的 `kernel_main()` 函数：

```c
void kernel_main(void) {
    vga_init();
    vga_write_string("My Custom Message!\n");
    while (1) {
        __asm__("hlt");
    }
}
```

### 2. 修改输出颜色

```c
void kernel_main(void) {
    vga_init();
    vga_set_color(VGA_COLOR_LIGHT_GREEN);
    vga_write_string("Green Text\n");
    vga_set_color(VGA_COLOR_WHITE);
    while (1) {
        __asm__("hlt");
    }
}
```

### 3. 添加新的驱动函数

在 `src/vga.c` 中添加函数，在 `include/vga.h` 中声明：

```c
// vga.h
void vga_set_position(uint32_t x, uint32_t y);

// vga.c
void vga_set_position(uint32_t x, uint32_t y) {
    cursor_x = x;
    cursor_y = y;
}
```

## 编译工具链

| 工具 | 命令 | 用途 |
|-----|------|------|
| NASM | `nasm -f elf32` | 编译汇编文件为 ELF 对象 |
| NASM | `nasm -f bin` | 编译汇编文件为二进制 |
| GCC | `gcc -m32 -ffreestanding -fno-builtin -nostdlib` | 编译 C 代码 |
| LD | `ld -T kernel.ld` | 使用脚本链接对象文件 |
| objcopy | `objcopy -O binary` | 转换 ELF 为二进制 |
| dd | `dd if=X of=Y bs=512` | 创建/修改磁盘镜像 |
| QEMU | `qemu-system-i386` | 运行虚拟机 |

## BIOS 中断参考 (实模式)

| 中断 | 功能 | 说明 |
|-----|------|------|
| int 0x10 | AH=0x0E | 输出字符（Teletype 模式） |
| int 0x10 | AH=0x02 | 设置光标位置 |
| int 0x10 | AH=0x06 | 清屏（向上滚屏） |
| int 0x13 | AH=0x02 | 读磁盘扇区 |
| int 0x13 | AH=0x03 | 写磁盘扇区 |

## 保护模式 GDT 结构

```
GDT 表项 (8 字节):
┌──────────────────────────────────────────┐
│ 限度低 16 位     │ 基地址低 16 位         │
├──────────────────────────────────────────┤
│ 基地址中 8 位    │ 访问字节              │
├──────────────────────────────────────────┤
│ 粒度/标志        │ 基地址高 8 位          │
└──────────────────────────────────────────┘

访问字节 (Byte 5):
┌─ P (Present)
│ ┌─ DPL (Privilege Level, 2 bits)
│ │ ┌─ S (Descriptor Type)
│ │ │ ┌─ Type (E/C/RW/A)
│ │ │ │
P DPL S Type
1 00  1 1010  = 代码段（可读可执行，访问）
1 00  1 0010  = 数据段（可写）
```

## 故障排查快速指南

| 问题 | 原因 | 解决方案 |
|-----|-----|--------|
| 编译失败：找不到 gcc | GCC 未安装 | `sudo apt install gcc build-essential` |
| 编译失败：找不到 nasm | NASM 未安装 | `sudo apt install nasm` |
| QEMU 无法启动 | QEMU 未安装 | `sudo apt install qemu-system-x86` |
| 屏幕无输出 | VGA 地址错误 | 检查 VGA 显存是否为 `0xB8000` |
| 启动失败 | 引导签名错误 | 确保 boot.asm 末尾为 `0x55AA` |
| 内存不足 | Makefile 中 QEMU 内存配置 | 修改 `make run` 中的 `-m 32` 参数 |

## 有用的 x86 指令

```asm
mov ax, bx        ; 寄存器移动
mov ax, [bx]      ; 内存读取
mov [bx], ax      ; 内存写入
lea ax, [label]   ; 加载有效地址

push ax           ; 入栈
pop ax            ; 出栈

add ax, bx        ; 加法
sub ax, bx        ; 减法
imul ax, bx       ; 有符号乘法
idiv bx           ; 有符号除法

cmp ax, bx        ; 比较
jmp label         ; 无条件跳转
je label          ; 相等时跳转
jne label         ; 不相等时跳转

call label        ; 调用子程序
ret               ; 返回

cli               ; 禁用中断
sti               ; 启用中断
hlt               ; 暂停处理器

lgdt [gdt_ptr]    ; 加载 GDT
lidt [idt_ptr]    ; 加载 IDT
```

## 有用的 C 内联汇编

```c
__asm__("hlt");                        // 暂停处理器
__asm__("cli");                        // 禁用中断
__asm__("sti");                        // 启用中断

// 读取寄存器
uint32_t eax;
__asm__("mov %%eax, %0" : "=r" (eax)); // eax -> eax 变量

// 写入端口
void outb(uint16_t port, uint8_t val) {
    __asm__ volatile("outb %0, %1" : : "a" (val), "d" (port));
}

// 读取端口
uint8_t inb(uint16_t port) {
    uint8_t val;
    __asm__ volatile("inb %1, %0" : "=a" (val) : "d" (port));
    return val;
}
```

## 下一步开发建议

1. **添加 IDT 和中断处理**
   - 设置中断描述符表
   - 实现异常处理程序
   - 添加键盘驱动

2. **内存管理**
   - 实现简单的物理内存分配器
   - 添加分页机制
   - 虚拟内存支持

3. **进程管理**
   - 任务状态段 (TSS)
   - 上下文切换
   - 简单的进程调度

4. **文件系统**
   - 磁盘 I/O 驱动
   - 简单的 FAT12 或 EXT2 文件系统

5. **用户空间**
   - 用户模式代码执行
   - 系统调用接口

祝你开发顺利！
