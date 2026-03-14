/* VGA 文本模式驱动头文件 */

#ifndef _VGA_H_
#define _VGA_H_

#include "types.h"

/* VGA 文本颜色 */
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

/* VGA 驱动函数声明 */
void vga_init(void);
void vga_clear(void);
void vga_putchar(char ch);
void vga_write_string(const char *str);
void vga_write_char(uint32_t x, uint32_t y, char ch, uint8_t color);
void vga_set_color(uint8_t color);
void vga_set_bg_color(uint8_t color);

#endif /* _VGA_H_ */
