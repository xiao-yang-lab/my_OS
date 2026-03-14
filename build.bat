@echo off
REM MyOS 快速启动脚本（Windows）
REM 需要 WSL2 已安装

echo ======================================
echo   MyOS 快速启动脚本 (Windows)
echo ======================================
echo.

REM 检查 WSL
echo 检查 WSL2...
wsl --list --verbose >nul 2>&1
if errorlevel 1 (
    echo WSL2 未找到，请先安装 WSL2
    echo 运行: wsl --install -d Ubuntu-20.04
    pause
    exit /b 1
)
echo WSL2 已找到
echo.

REM 进入项目目录并编译
echo 在 WSL2 中编译...
wsl -d Ubuntu-20.04 bash -c "cd /mnt/c/Users/86152/Documents/my_os && make clean && make all && echo '编译完成!' && echo ''" 

if errorlevel 1 (
    echo 编译失败！
    pause
    exit /b 1
)

REM 运行
echo 启动 QEMU...
echo 提示: 按 Ctrl+C 或关闭窗口退出
echo.
wsl -d Ubuntu-20.04 bash -c "cd /mnt/c/Users/86152/Documents/my_os && make run"

echo.
echo 运行完成
pause
