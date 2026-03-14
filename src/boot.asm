[bits 16]
; 引导加载程序 (Boot Sector)
; 这是第一个执行的代码，位于磁盘的第一个扇区 (LBA 0)
; 必须正好是 512 字节，末尾为 0x55AA 启动签名

org 0x7C00           ; BIOS 将把引导扇区加载到内存地址 0x7C00

start:
    mov ax, 0x0000   ; AX = 0
    mov ds, ax       ; 数据段 = 0
    mov es, ax       ; 额外段 = 0
    mov ss, ax       ; 栈段 = 0
    mov sp, 0x7C00   ; 栈指针初始化为 0x7C00

    ; 清屏：使用 BIOS 中断 0x10 的功能 06（滚屏）
    mov ax, 0x0600   ; 功能 06: 清屏
    mov bh, 0x07     ; 属性: 黑底白字
    mov cx, 0x0000   ; 左上角: (0, 0)
    mov dx, 0x184F   ; 右下角: (24, 79) - 标准 80x25 文本屏幕
    int 0x10

    ; 将光标移到左上角
    mov ah, 0x02     ; 功能 02: 设置光标位置
    mov bh, 0x00     ; 页码 0
    mov dh, 0x00     ; 行
    mov dl, 0x00     ; 列
    int 0x10

    ; 打印 "Hello from Boot Sector!"
    lea si, [msg_boot]  ; SI 指向消息字符串
    call print_string

    ; 打印换行
    mov ah, 0x0E
    mov al, 0x0D     ; 回车
    int 0x10
    mov al, 0x0A     ; 换行
    int 0x10

    ; 打印 "Loading Kernel..."
    lea si, [msg_loading]
    call print_string

    ; 打印换行
    mov ah, 0x0E
    mov al, 0x0D
    int 0x10
    mov al, 0x0A
    int 0x10

    ; 跳转到加载器（在实际项目中，这里会读取内核代码）
    ; 简单起见，我们直接跳转到内存中已加载的代码
    jmp 0x0000:0x8000    ; 跳转到内核加载器

    ; 无限循环（以防万一）
    hlt
    jmp $

; 打印字符串子程序
; 参数: SI 指向字符串（以 0x00 结尾）
print_string:
    push ax
    push bx

.print_loop:
    lodsb               ; 从 [SI] 加载一个字节到 AL，SI++
    or al, al           ; 检查是否为 NULL
    jz .print_done      ; 如果是，则完成

    mov ah, 0x0E        ; BIOS 功能 0E: 输出字符
    mov bh, 0x00        ; 页码
    mov bl, 0x0F        ; 属性: 白色
    int 0x10

    jmp .print_loop

.print_done:
    pop bx
    pop ax
    ret

; 数据段
msg_boot:
    db "Hello from Boot Sector!", 0x00
msg_loading:
    db "Loading Kernel...", 0x00

; 填充到 510 字节，末尾放启动签名
times (510 - ($ - $$)) db 0x00
dw 0xAA55  ; 启动签名
