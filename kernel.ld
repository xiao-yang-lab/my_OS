/* 内核链接脚本 */

OUTPUT_FORMAT("elf32-i386")
ENTRY(loader_start)

SECTIONS
{
    /* 内核将加载到 0x8000 */
    . = 0x8000;

    /* 代码段 */
    .text BLOCK(4K) : ALIGN(4K)
    {
        *(.text)
        *(.text.*)
    }

    /* 只读数据段 */
    .rodata BLOCK(4K) : ALIGN(4K)
    {
        *(.rodata)
        *(.rodata.*)
    }

    /* 数据段 */
    .data BLOCK(4K) : ALIGN(4K)
    {
        *(.data)
        *(.data.*)
    }

    /* 未初始化数据段 */
    .bss BLOCK(4K) : ALIGN(4K)
    {
        *(COMMON)
        *(.bss)
        *(.bss.*)
    }
}
