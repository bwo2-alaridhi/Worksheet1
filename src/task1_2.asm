; task1_2.asm - Worksheet 1, Task 1 (lecture slide 22)
;
; Reads two integers from  keyboard, adds them, and prints a sentence:
;   The sum of A and B is: C
;
; Note: a label like msg1 used without [] is an ADDRESS (a pointer);
;       [integer1] is the VALUE stored at that address.

%include "asm_io.inc"

segment .data
    msg1    db  "Enter a number: ", 0     
    msg2    db  "The sum of ", 0
    msg3    db  " and ", 0
    msg4    db  " is: ", 0

segment .bss
    integer1    resd 1          ; first integer
    integer2    resd 1          ; second integer
    result      resd 1          ; result

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

    mov     eax, msg1           ; eax = address of prompt
    call    print_string
    call    read_int            ; read_int returns number in EAX
    mov     [integer1], eax     ; store first integer

    mov     eax, msg1
    call    print_string
    call    read_int
    mov     [integer2], eax     ; store second integer

    mov     eax, [integer1]     ; eax = first integer
    add     eax, [integer2]     ; eax += second integer
    mov     [result], eax       ; store the result

    mov     eax, msg2           ; "The sum of "
    call    print_string
    mov     eax, [integer1]     ; value, not pointer
    call    print_int
    mov     eax, msg3           ; " and "
    call    print_string
    mov     eax, [integer2]
    call    print_int
    mov     eax, msg4           ; " is: "
    call    print_string
    mov     eax, [result]
    call    print_int
    call    print_nl

    popa
    mov     eax, 0
    leave
    ret
