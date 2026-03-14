/* VGA 文本模式驱动 */

#include "../include/vga.h"

/* VGA 显存地址：文本模式下的显存位于 0xB8000 */
volatile uint16_t *vga_buffer = (volatile uint16_t *)0xB8000;

/* VGA 文本模式：80 列 x 25 行 */
#define VGA_WIDTH  80
#define VGA_HEIGHT 25

/* 当前光标位置 */
static uint32_t cursor_x = 0;
static uint32_t cursor_y = 0;

/* 当前文字颜色属性 */
static uint8_t text_color = VGA_COLOR_WHITE;
static uint8_t bg_color = VGA_COLOR_BLACK;

/* 初始化 VGA 驱动 */
void vga_init(void) {
    cursor_x = 0;
    cursor_y = 0;
    text_color = VGA_COLOR_WHITE;
    bg_color = VGA_COLOR_BLACK;
    vga_clear();
}

/* 清屏 */
void vga_clear(void) {
    uint32_t i;
    uint16_t blank = (bg_color << 4) | text_color;
    blank = (blank << 8) | ' ';

    for (i = 0; i < VGA_WIDTH * VGA_HEIGHT; i++) {
        vga_buffer[i] = blank;
    }

    cursor_x = 0;
    cursor_y = 0;
}

/* 向指定位置写入单个字符 */
void vga_write_char(uint32_t x, uint32_t y, char ch, uint8_t color) {
    if (x >= VGA_WIDTH || y >= VGA_HEIGHT) {
        return;
    }

    uint32_t index = y * VGA_WIDTH + x;
    uint16_t attr = (bg_color << 4) | color;
    vga_buffer[index] = (attr << 8) | ch;
}

/* 处理换行 */
static void vga_newline(void) {
    cursor_x = 0;
    cursor_y++;

    if (cursor_y >= VGA_HEIGHT) {
        /* 屏幕满了，需要滚屏 */
        vga_scroll();
    }
}

/* 屏幕滚屏：删除第一行，其他行向上移动 */
static void vga_scroll(void) {
    uint32_t i;

    /* 将第 1 行到第 24 行的内容向上移动一行 */
    for (i = 0; i < VGA_WIDTH * (VGA_HEIGHT - 1); i++) {
        vga_buffer[i] = vga_buffer[i + VGA_WIDTH];
    }

    /* 清空最后一行 */
    uint16_t blank = (bg_color << 4) | text_color;
    blank = (blank << 8) | ' ';
    for (i = VGA_WIDTH * (VGA_HEIGHT - 1); i < VGA_WIDTH * VGA_HEIGHT; i++) {
        vga_buffer[i] = blank;
    }

    cursor_y = VGA_HEIGHT - 1;
}

/* 写入单个字符 */
void vga_putchar(char ch) {
    if (ch == '\n') {
        vga_newline();
    } else if (ch == '\r') {
        cursor_x = 0;
    } else if (ch == '\t') {
        /* Tab 键：移动到下一个 8 列对齐位置 */
        cursor_x += 8 - (cursor_x % 8);
        if (cursor_x >= VGA_WIDTH) {
            vga_newline();
        }
    } else {
        vga_write_char(cursor_x, cursor_y, ch, text_color);
        cursor_x++;

        if (cursor_x >= VGA_WIDTH) {
            vga_newline();
        }
    }
}

/* 写入字符串 */
void vga_write_string(const char *str) {
    while (*str) {
        vga_putchar(*str);
        str++;
    }
}

/* 设置文字颜色 */
void vga_set_color(uint8_t color) {
    text_color = color;
}

/* 设置背景色 */
void vga_set_bg_color(uint8_t color) {
    bg_color = color;
}
