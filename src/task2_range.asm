; task2_range.asm - Worksheet 1, Task 2 (extends task2_array.asm)
;
; Same 100-element array holding 1..100. After printing  total, it asks
; the user for a range of POSITIONS to sum (1 = first element, 100 = last),
; checks the range is valid, and prints  sum of that range.
;
; Valid range:  1 <= start <= end <= 100
; Because array[i] holds i+1,  sum of positions a..b equals a + ... + b,
; which can be checked with the formula (a + b) * (b - a + 1) / 2.

%include "asm_io.inc"
%include "input.inc"

%define SIZE 100

segment .data
    msg_total   db  "Sum of all 100 elements = ", 0
    ask_start   db  "Enter the start position (1-100): ", 0
    ask_end     db  "Enter the end position (start-100): ", 0
    msg_sum1    db  "Sum of elements ", 0
    msg_sum2    db  " to ", 0
    msg_sum3    db  " = ", 0
    err_nan     db  "Error: please enter a whole number.", 0
    err_bounds  db  "Error: positions must be between 1 and 100.", 0
    err_order   db  "Error: the end position cannot be before the start position.", 0

segment .bss
    array       resd SIZE
    start_pos   resd 1
    end_pos     resd 1

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

;  initialise array[i] = i + 1 (as in task2_array) 
    mov     ecx, 0
.init_loop:
    mov     eax, ecx
    inc     eax
    mov     [array + ecx*4], eax
    inc     ecx
    cmp     ecx, SIZE
    jl      .init_loop

;  sum of the whole array (as in task2_array) 
    mov     eax, 0
    mov     ecx, 0
.total_loop:
    add     eax, [array + ecx*4]
    inc     ecx
    cmp     ecx, SIZE
    jl      .total_loop
    mov     ebx, eax
    mov     eax, msg_total
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

;  read and validate the start position: 1 <= start <= 100 
    mov     eax, ask_start
    call    print_string
    call    read_number
    jc      .not_a_number
    cmp     eax, 1
    jl      .out_of_bounds
    cmp     eax, SIZE
    jg      .out_of_bounds
    mov     [start_pos], eax

;  read and validate the end position: start <= end <= 100 
    mov     eax, ask_end
    call    print_string
    call    read_number
    jc      .not_a_number
    cmp     eax, 1
    jl      .out_of_bounds
    cmp     eax, SIZE
    jg      .out_of_bounds
    cmp     eax, [start_pos]
    jl      .wrong_order
    mov     [end_pos], eax

; sum positions start..end  (array indexes start-1 .. end-1) 
    mov     eax, 0              ; eax = sum
    mov     ecx, [start_pos]
    dec     ecx                 ; ecx = index of the first element
    mov     edx, [end_pos]      ; edx = index one past the last element
.range_loop:
    add     eax, [array + ecx*4]
    inc     ecx
    cmp     ecx, edx
    jl      .range_loop         ; while (index < end)

    mov     ebx, eax            ; print "Sum of elements a to b = sum"
    mov     eax, msg_sum1
    call    print_string
    mov     eax, [start_pos]
    call    print_int
    mov     eax, msg_sum2
    call    print_string
    mov     eax, [end_pos]
    call    print_int
    mov     eax, msg_sum3
    call    print_string
    mov     eax, ebx
    call    print_int
    call    print_nl

    popa
    mov     eax, 0
    leave
    ret

; errors: print the message in EAX and return 1 
.not_a_number:
    mov     eax, err_nan
    jmp     .error
.out_of_bounds:
    mov     eax, err_bounds
    jmp     .error
.wrong_order:
    mov     eax, err_order
.error:
    call    print_string
    call    print_nl
    popa
    mov     eax, 1
    leave
    ret
