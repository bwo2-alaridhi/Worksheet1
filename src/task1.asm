; task1.asm - Worksheet 1, Task 1 (lecture slide 18)
;
; Adds two integers stored in global memory (.data), stores the result in
; .bss and prints it with print_int from asm_io.
;
; C equivalent:
;   int integer1 = 15, integer2 = 6, result;
;   result = integer1 + integer2;
;   printf("%d\n", result);

%include "asm_io.inc"

segment .data
    integer1    dd  15          ; first int  
    integer2    dd  6           ; second int

segment .bss
    result      resd 1          
segment .text
    global asm_main             ; make asm_main visible to driver.c
asm_main:
    enter   0, 0                ; set up stack frame
    pusha                       ; save all general-purpose registers

    mov     eax, [integer1]     ; eax = integer1  
    add     eax, [integer2]     ; eax = integer1 + integer2
    mov     [result], eax       ; result = eax
    call    print_int           ; print_int prints the value in EAX
    call    print_nl            ; newline, so the shell prompt starts on a new line

    popa                        ; restore registers
    mov     eax, 0              ; return 0 to C 
    leave                       ; undo enter (mov esp, ebp; pop ebp)
    ret
