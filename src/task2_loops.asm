; task2_loops.asm - Worksheet 1, Task 2: translating C loops (PC Assembly 2.2.3, 2.3.2, 2.3.3)
;
; C program (book section 2.2.3), with  start value read from  user:
;
;     sum = 0;
;     for (i = n; i > 0; i--)
;         sum += i;
;
; It is translated three ways:
;   (a) with the LOOP instruction       (book 2.2.3)
;   (b) as a top-tested while loop      (book 2.3.2)
;   (c) as a bottom-tested do-while     (book 2.3.3)
; For n > 0 all three give n(n+1)/2 (n = 10 gives 55).

%include "asm_io.inc"
%include "input.inc"

segment .data
    prompt      db  "Enter n (sum = n + (n-1) + ... + 1): ", 0
    out_a       db  "(a) LOOP instruction : sum = ", 0
    out_b       db  "(b) while loop       : sum = ", 0
    out_c       db  "(c) do-while loop    : sum = ", 0
    err_nan     db  "Error: please enter a whole number.", 0

segment .bss
    n           resd 1

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

    mov     eax, prompt
    call    print_string
    call    read_number
    jc      .invalid
    mov     [n], eax

; (a) LOOP: decrements ECX, jumps while ECX != 0 
    mov     eax, 0              ; eax = sum
    mov     ecx, [n]            ; ecx = i
    cmp     ecx, 0              ; guard: the C loop runs 0 times when n <= 0,
    jle     .a_done             ; but LOOP would wrap ECX and run ~4 billion times
.a_loop:
    add     eax, ecx            ; sum += i
    loop    .a_loop             ; i--; if (i != 0) repeat
.a_done:
    mov     ebx, eax
    mov     eax, out_a
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

;  (b) while (i > 0) { sum += i; i--; } 
    mov     eax, 0              ; sum = 0
    mov     ecx, [n]            ; i = n
.while_start:
    cmp     ecx, 0              ; test the condition FIRST
    jle     .while_end          ; branch out if (i > 0) is false
    add     eax, ecx            ; sum += i
    dec     ecx                 ; i--
    jmp     .while_start
.while_end:
    mov     ebx, eax
    mov     eax, out_b
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

;  (c) do { sum += i; i--; } while (i > 0); 
    mov     eax, 0
    mov     ecx, [n]
.do_start:
    add     eax, ecx            ; body runs BEFORE the test (at least once)
    dec     ecx
    cmp     ecx, 0
    jg      .do_start           ; branch back if (i > 0) is true
    mov     ebx, eax
    mov     eax, out_c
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
    mov     eax, 1
    leave
    ret
