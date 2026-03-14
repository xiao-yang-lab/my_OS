[bits 16]
; 内核加载器
; 从引导扇区跳转而来，负责进入 32 位保护模式
; 设置全局描述符表 (GDT)，为 32 位 C 代码做准备

org 0x8000  ; 加载器位于 0x8000

; =============== GDT 定义 ===============
gdt_start:
    ; GDT 表项 0: 空描述符（必须）
    dq 0x0000000000000000

    ; GDT 表项 1: 代码段描述符 (CS)
    ; 基地址: 0x00000000, 限度: 0xFFFFF, DPL: 0, 类型: 代码段
    dw 0xFFFF       ; 段限度低 16 位 (0xFFFFF >> 16 + 0xFFFF)
    dw 0x0000       ; 基地址低 16 位
    db 0x00         ; 基地址中 8 位
    db 0b10011010   ; 访问字节: P=1, DPL=00, S=1, E=1, C=0, R=1, A=0
    db 0b11001111   ; 粒度/标志: G=1, D=1, 0, 0, 限度高 4 位
    db 0x00         ; 基地址高 8 位

    ; GDT 表项 2: 数据段描述符 (DS)
    ; 基地址: 0x00000000, 限度: 0xFFFFF, DPL: 0, 类型: 数据段
    dw 0xFFFF       ; 段限度低 16 位
    dw 0x0000       ; 基地址低 16 位
    db 0x00         ; 基地址中 8 位
    db 0b10010010   ; 访问字节: P=1, DPL=00, S=1, E=0, W=1, A=0
    db 0b11001111   ; 粒度/标志
    db 0x00         ; 基地址高 8 位

gdt_end:

; GDT 描述符（用于 LGDT 指令）
gdt_descriptor:
    dw gdt_end - gdt_start - 1  ; GDT 大小 - 1
    dd gdt_start                ; GDT 基地址

; =============== 代码开始 ===============
loader_start:
    ; 禁用中断
    cli

    ; 加载 GDT
    lgdt [gdt_descriptor]

    ; 进入保护模式: 设置 CR0 的最低位 (PE bit)
    mov eax, cr0
    or eax, 0x00000001     ; 设置 PE 位
    mov cr0, eax

    ; 执行远跳转，刷新指令缓存，进入 32 位代码
    ; 格式: jmp <选择子>:<偏移>
    ; 0x08 = 代码段选择子 (gdt_start 表项 1)
    jmp 0x08:loader_32

[bits 32]
; 32 位代码开始

loader_32:
    ; 初始化段寄存器为数据段选择子
    ; 0x10 = 数据段选择子 (gdt_start 表项 2)
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    ; 初始化栈
    mov esp, 0x90000

    ; 调用内核 C 代码的主函数 kernel_main
    call kernel_main

    ; 如果 kernel_main 返回，进入无限循环
    hlt
    jmp $
