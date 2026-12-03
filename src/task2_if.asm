

%include "asm_io.inc"
%include "input.inc"

segment .data
    prompt      db  "Enter a value for EAX: ", 0
    out1        db  "(1) if (EAX == 0)            -> EBX = ", 0
    out2        db  "(2) if (EAX >= 5) using JGE  -> EBX = ", 0
    out3        db  "(3) if (EAX >= 5) using JS/JO -> EBX = ", 0
    err_nan     db  "Error: please enter a whole number.", 0

segment .bss
    value       resd 1          ; the number typed by the user

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

    mov     eax, prompt
    call    print_string
    call    read_number         ; EAX = value, CF = 1 if invalid
    jc      .invalid
    mov     [value], eax

;  (1) if (EAX == 0) EBX = 1; else EBX = 2; 
    mov     eax, [value]
    cmp     eax, 0              ; sets ZF if eax - 0 == 0
    jz      .then1              ; ZF set -> condition true
    mov     ebx, 2              ; else part
    jmp     .next1
.then1:
    mov     ebx, 1              ; then part
.next1:
    mov     eax, out1
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

;  (2) if (EAX >= 5) EBX = 1; else EBX = 2;  (JGE) 
    mov     eax, [value]
    cmp     eax, 5
    jge     .then2              ; signed: jump if eax >= 5
    mov     ebx, 2
    jmp     .next2
.then2:
    mov     ebx, 1
.next2:
    mov     eax, out2
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

; (3) same test using only JS and JO (SF == OF means >=)
    mov     eax, [value]
    cmp     eax, 5
    js      .signon             ; SF = 1
    jo      .else3              ; SF = 0, OF = 1  -> SF != OF -> less than
    jmp     .then3              ; SF = 0, OF = 0  -> greater or equal
.signon:
    jo      .then3              ; SF = 1, OF = 1  -> greater or equal
.else3:                         ; SF = 1, OF = 0  -> less than
    mov     ebx, 2
    jmp     .next3
.then3:
    mov     ebx, 1
.next3:
    mov     eax, out3
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

    popa
    mov     eax, 0
    leave
    ret

.invalid:
    mov     eax, err_nan
    call    print_string
    call    print_nl
    popa
    mov     eax, 1              ; exit status 1 = error
    leave
    ret
