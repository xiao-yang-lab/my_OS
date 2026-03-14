# MyOS 在 Windows WSL2 上的开发指南

本指南帮你在 Windows 上使用 WSL2 开发 MyOS 操作系统。

## 前置条件

### 1. 安装 WSL2

在 PowerShell (管理员) 中运行:

```powershell
wsl --install -d Ubuntu-20.04
```

### 2. 启动 WSL2 并安装工具

打开 Ubuntu-20.04 终端，执行：

```bash
# 更新包管理器
sudo apt update
sudo apt upgrade -y

# 安装编译工具链
sudo apt install -y build-essential nasm qemu-system-x86 gcc-multilib binutils

# 验证安装
gcc --version
nasm -version
qemu-system-i386 -version
```

## 项目位置

项目位于: `C:\Users\86152\Documents\my_os`

在 WSL2 中可以这样访问:

```bash
cd /mnt/c/Users/86152/Documents/my_os
```

## 开发工作流

### 步骤 1: 打开项目

在 VS Code 中:
1. `File` → `Open Folder`
2. 选择 `C:\Users\86152\Documents\my_os`

### 步骤 2: 在 WSL 中编译

打开 WSL2 终端:

```bash
cd /mnt/c/Users/86152/Documents/my_os
make all
```

编译完成后，会生成 `build/os.img`。

### 步骤 3: 运行操作系统

```bash
make run
```

QEMU 将在新窗口中启动你的操作系统。

### 步骤 4: 查看输出

如果 QEMU 输出正常，你应该看到：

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

## VS Code 集成 (可选但推荐)

### 配置 VS Code 使用 WSL

1. 安装 VS Code 扩展: `Remote - WSL`

2. 在项目文件夹中创建 `.vscode/tasks.json`:

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Make All",
            "type": "shell",
            "command": "cd /mnt/c/Users/86152/Documents/my_os && make all",
            "problemMatcher": [],
            "group": {
                "kind": "build",
                "isDefault": true
            }
        },
        {
            "label": "Make Run",
            "type": "shell",
            "command": "cd /mnt/c/Users/86152/Documents/my_os && make run",
            "problemMatcher": [],
            "isBackground": false
        },
        {
            "label": "Make Clean",
            "type": "shell",
            "command": "cd /mnt/c/Users/86152/Documents/my_os && make clean",
            "problemMatcher": []
        }
    ]
}
```

3. 在 VS Code 中按 `Ctrl+Shift+B` 运行编译任务

### 配置 C/C++ IntelliSense

创建 `.vscode/c_cpp_properties.json`:

```json
{
    "configurations": [
        {
            "name": "Linux",
            "includePath": [
                "${workspaceFolder}/include",
                "/usr/include/x86_64-linux-gnu"
            ],
            "defines": [
                "__GNUC__",
                "_M_X86"
            ],
            "compilerPath": "/usr/bin/gcc",
            "cStandard": "c99",
            "intelliSenseMode": "linux-gcc-x86"
        }
    ],
    "version": 4
}
```

## 常见问题排查

### Q: WSL2 中 QEMU 启动失败？

A: 在 WSL2 中，可能需要额外配置。尝试：

```bash
# 检查 QEMU 是否可用
which qemu-system-i386

# 如果不存在，尝试软链接
sudo ln -s /usr/bin/qemu-system-x86_64 /usr/bin/qemu-system-i386 || true

# 运行带详细输出的 QEMU
qemu-system-i386 -fda build/os.img -boot a -m 32 -d int
```

### Q: 文件权限错误？

A: 确保 WSL2 中有正确的权限：

```bash
cd /mnt/c/Users/86152/Documents/my_os
chmod 755 build/ src/ include/
```

### Q: 编译缓慢？

A: Windows Defender 扫描 WSL2 文件系统可能导致性能下降。在 Windows Defender 设置中排除 `\\wsl$\` 路径。

### Q: 如何快速在 WSL2 中编译并运行？

A: 创建别名：

```bash
# 在 ~/.bashrc 中添加
alias myos='cd /mnt/c/Users/86152/Documents/my_os && make run'

# 重新加载
source ~/.bashrc

# 以后只需运行
myos
```

## 修改代码并重新编译

1. 在 VS Code 中编辑代码
2. 在 WSL2 中运行 `make clean && make run`
3. QEMU 将显示更新后的输出

## 下一步

- 学习 x86 汇编和保护模式
- 添加中断处理 (IDT)
- 实现键盘驱动
- 设计简单的文件系统
- 参考 xv6 或 Linux 0.11 源码

## 参考链接

- [WSL 官方文档](https://docs.microsoft.com/en-us/windows/wsl/)
- [OSDev x86 保护模式指南](https://wiki.osdev.org/Protected_Mode)
- [NASM 汇编教程](https://www.nasm.us/doc/)

祝你开发愉快！
