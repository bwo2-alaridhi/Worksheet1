; task2_array.asm - Worksheet 1, Task 2
;
; Defines an array of 100 elements, initialises it to 1..100, sums it and
; prints the result (expected: 100 * 101 / 2 = 5050).
;
; C equivalent:
;   int array[100], sum = 0;
;   for (i = 0; i < 100; i++) array[i] = i + 1;
;   for (i = 0; i < 100; i++) sum += array[i];
;   printf("%d\n", sum);

%include "asm_io.inc"

%define SIZE 100                ; number of elements

segment .data
    msg_first   db  "array[0]  = ", 0
    msg_last    db  "array[99] = ", 0
    msg_sum     db  "Sum of all 100 elements = ", 0

segment .bss
    array       resd SIZE       

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

;  initialise: array[i] = i + 1 
    mov     ecx, 0              ; ecx = i (index)
.init_loop:
    mov     eax, ecx
    inc     eax                 ; eax = i + 1
    mov     [array + ecx*4], eax ; each element is 4 bytes, so address = array + i*4
    inc     ecx
    cmp     ecx, SIZE
    jl      .init_loop          ; while (i < 100)

;  show the first and last element to prove the initialisation 
    mov     eax, msg_first
    call    print_string
    mov     eax, [array]                    ; array[0]
    call    print_int
    call    print_nl
    mov     eax, msg_last
    call    print_string
    mov     eax, [array + (SIZE-1)*4]       ; array[99] (address worked out by NASM)
    call    print_int
    call    print_nl

;  sum all elements 
    mov     eax, 0              ; eax = sum
    mov     ecx, 0              ; ecx = i
.sum_loop:
    add     eax, [array + ecx*4] ; sum += array[i]
    inc     ecx
    cmp     ecx, SIZE
    jl      .sum_loop

    mov     ebx, eax            ; keep the sum while printing the message
    mov     eax, msg_sum
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

    popa
    mov     eax, 0
    leave
    ret
