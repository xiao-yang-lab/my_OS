# 操作系统项目 Makefile
# 编译工具: NASM (汇编), GCC (C语言), LD (链接器), QEMU (仿真器)

# ==================== 编译工具和标志 ====================
CC = gcc
AS = nasm
LD = ld
QEMU = qemu-system-i386

# 编译标志
CFLAGS = -m32 -ffreestanding -fno-builtin -fno-stack-protector -nostdlib -Wall -Wextra
ASFLAGS = -f elf32

# ==================== 源文件和对象文件 ====================
BOOT_SRC = src/boot.asm
LOADER_SRC = src/loader.asm
C_SRCS = src/kernel.c src/vga.c
C_OBJS = $(C_SRCS:.c=.o)

BOOT_OBJ = build/boot.o
LOADER_OBJ = build/loader.o
KERNEL_OBJ = build/kernel.o
VGA_OBJ = build/vga.o

# ==================== 输出文件 ====================
KERNEL_ELF = build/kernel.elf
KERNEL_BIN = build/kernel.bin
OS_IMAGE = build/os.img

# ==================== 目标 ====================

# 默认目标: 生成操作系统镜像
all: $(OS_IMAGE)

# 生成完整的操作系统镜像
$(OS_IMAGE): $(BOOT_OBJ) $(KERNEL_BIN)
	@echo "=== 生成操作系统镜像 ==="
	# 创建 1.44MB 的软盘镜像
	dd if=/dev/zero of=$(OS_IMAGE) bs=1024 count=1440 2>/dev/null
	# 写入引导扇区
	dd if=$(BOOT_OBJ) of=$(OS_IMAGE) bs=512 count=1 conv=notrunc 2>/dev/null
	# 写入内核 (从第 2 扇区开始)
	dd if=$(KERNEL_BIN) of=$(OS_IMAGE) bs=512 seek=1 conv=notrunc 2>/dev/null
	@echo "操作系统镜像已生成: $(OS_IMAGE)"

# 编译引导加载程序
$(BOOT_OBJ): $(BOOT_SRC)
	@echo "=== 编译引导加载程序 ==="
	$(AS) -f bin $(BOOT_SRC) -o $(BOOT_OBJ)

# 编译内核加载器和 C 代码为 ELF 文件
$(KERNEL_ELF): $(LOADER_OBJ) $(KERNEL_OBJ) $(VGA_OBJ)
	@echo "=== 链接内核 ==="
	$(LD) -T kernel.ld -o $(KERNEL_ELF) $(LOADER_OBJ) $(KERNEL_OBJ) $(VGA_OBJ)

# 从 ELF 转换为二进制
$(KERNEL_BIN): $(KERNEL_ELF)
	@echo "=== 转换为二进制 ==="
	objcopy -O binary $(KERNEL_ELF) $(KERNEL_BIN)

# 编译内核加载器
$(LOADER_OBJ): $(LOADER_SRC)
	@echo "=== 编译内核加载器 ==="
	$(AS) $(ASFLAGS) -o $(LOADER_OBJ) $(LOADER_SRC)

# 编译 C 代码
build/kernel.o: src/kernel.c
	@echo "=== 编译 kernel.c ==="
	$(CC) $(CFLAGS) -c src/kernel.c -o build/kernel.o

build/vga.o: src/vga.c
	@echo "=== 编译 vga.c ==="
	$(CC) $(CFLAGS) -c src/vga.c -o build/vga.o

# 运行操作系统
run: $(OS_IMAGE)
	@echo "=== 启动 QEMU 仿真器 ==="
	$(QEMU) -fda $(OS_IMAGE) -boot a -m 32

# 调试模式运行 (启用 GDB 调试)
debug: $(OS_IMAGE)
	@echo "=== 启动 QEMU 调试模式 ==="
	$(QEMU) -fda $(OS_IMAGE) -boot a -m 32 -S -gdb tcp::1234

# 清理生成文件
clean:
	@echo "=== 清理生成文件 ==="
	rm -f $(BOOT_OBJ) $(LOADER_OBJ) $(KERNEL_OBJ) $(VGA_OBJ)
	rm -f $(KERNEL_ELF) $(KERNEL_BIN) $(OS_IMAGE)
	@echo "清理完成"

# 伪目标 (不生成实际文件)
.PHONY: all run debug clean

# 显示帮助
help:
	@echo "MyOS 操作系统项目"
	@echo "可用目标:"
	@echo "  make all      - 编译并生成操作系统镜像 (默认)"
	@echo "  make run      - 编译并运行操作系统"
	@echo "  make debug    - 启动调试模式"
	@echo "  make clean    - 清理生成文件"
	@echo "  make help     - 显示此帮助信息"
