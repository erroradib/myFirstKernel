bits 16
org 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

again:
    mov si, banner
    call puts
    mov si, prompt_a
    call puts
    call read_number
    mov [number_a], ax

    mov si, prompt_op
    call puts
    xor ah, ah
    int 0x16
    mov [operator], al
    call putc
    call newline

    mov si, prompt_b
    call puts
    call read_number
    mov [number_b], ax

    mov si, result_text
    call puts
    mov al, [operator]
    cmp al, '+'
    je do_add
    cmp al, '-'
    je do_sub
    cmp al, '*'
    je do_mul
    cmp al, '/'
    je do_div
    mov si, bad_operator
    call puts
    jmp again

do_add:
    movzx eax, word [number_a]
    movzx ebx, word [number_b]
    add eax, ebx
    call print_u32
    jmp done

do_sub:
    movzx eax, word [number_a]
    movzx ebx, word [number_b]
    sub eax, ebx
    jns .positive
    mov al, '-'
    call putc
    neg eax
.positive:
    call print_u32
    jmp done

do_mul:
    movzx eax, word [number_a]
    movzx ebx, word [number_b]
    imul eax, ebx
    call print_u32
    jmp done

do_div:
    cmp word [number_b], 0
    je .zero
    movzx eax, word [number_a]
    xor edx, edx
    movzx ebx, word [number_b]
    div ebx
    call print_u32
    jmp done
.zero:
    mov si, div_zero
    call puts

done:
    call newline
    mov si, again_text
    call puts
    jmp again

read_number:
    xor bx, bx
.key:
    xor ah, ah
    int 0x16
    cmp al, 13
    je .finish
    cmp al, '0'
    jb .key
    cmp al, '9'
    ja .key
    call putc
    sub al, '0'
    xor ah, ah
    push ax
    mov ax, bx
    mov dx, 10
    mul dx
    mov bx, ax
    pop ax
    add bx, ax
    jmp .key
.finish:
    call newline
    mov ax, bx
    ret

puts:
    lodsb
    test al, al
    jz .end
    call putc
    jmp puts
.end:
    ret

putc:
    mov ah, 0x0E
    xor bx, bx
    int 0x10
    ret

newline:
    mov al, 13
    call putc
    mov al, 10
    call putc
    ret

print_u32:
    test eax, eax
    jnz .digits
    mov al, '0'
    call putc
    ret
.digits:
    xor cx, cx
    mov ebx, 10
.divide:
    xor edx, edx
    div ebx
    push dx
    inc cx
    test eax, eax
    jnz .divide
.emit:
    pop dx
    mov al, dl
    add al, '0'
    call putc
    loop .emit
    ret

banner      db 13,10,'Tiny Calculator OS',13,10,0
prompt_a    db 'First number (0-65535): ',0
prompt_op   db 'Operator (+ - * /): ',0
prompt_b    db 'Second number (0-65535): ',0
result_text db 'Result: ',0
bad_operator db 'Unknown operator.',13,10,0
div_zero    db 'Cannot divide by zero.',0
again_text  db 'Enter another calculation.',13,10,0
operator    db 0
number_a    dw 0
number_b    dw 0

times 510-($-$$) db 0
dw 0xAA55
