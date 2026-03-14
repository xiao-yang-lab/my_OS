/* Freestanding C Code - No libc! */

#include "../include/types.h"
#include "../include/vga.h"

/* 内核主函数 - 从加载器跳转而来 */
void kernel_main(void) {
    /* 初始化 VGA 驱动 */
    vga_init();

    /* 打印欢迎消息 */
    vga_write_string("================================\n");
    vga_write_string("    Welcome to MyOS Kernel!    \n");
    vga_write_string("================================\n\n");

    vga_write_string("Boot loader initialized successfully.\n");
    vga_write_string("Entered 32-bit protected mode.\n");
    vga_write_string("VGA text driver is operational.\n\n");

    vga_write_string("System Information:\n");
    vga_write_string("- Architecture: x86 32-bit\n");
    vga_write_string("- Display: VGA Text Mode (80x25)\n");
    vga_write_string("- Memory: Freestanding Environment\n\n");

    vga_write_string("Kernel initialization complete.\n");
    vga_write_string("Waiting for interrupts...\n");

    /* 无限循环 */
    while (1) {
        __asm__("hlt");  /* 等待中断 */
    }
}
