; task2_welcome.asm - Worksheet 1, Task 2
;
; Asks for the user's name and how many times to print a welcome message.
; The number must be greater than 50 and less than 100 (so 51..99).
; Prints the welcome message that many times, or an error message.
;
; C equivalent:
;   read name; read count;
;   if (count <= 50)       error("too small");
;   else if (count >= 100) error("too large");
;   else for (i = 1; i <= count; i++) printf("%d: Welcome, %s!\n", i, name);

%include "asm_io.inc"
%include "input.inc"

%define NAME_SIZE   64          ; buffer size: up to 63 characters + the 0
%define LOWER_LIMIT 50          ; count must be  > 50
%define UPPER_LIMIT 100         ; count must be  < 100

segment .data
    ask_name    db  "What is your name? ", 0
    ask_count   db  "How many times should I welcome you (51-99)? ", 0
    welcome1    db  ": Welcome, ", 0
    welcome2    db  "!", 0
    err_name    db  "Error: the name cannot be empty.", 0
    err_nan     db  "Error: please enter a whole number.", 0
    err_small   db  "Error: the number is too small - it must be greater than 50.", 0
    err_large   db  "Error: the number is too large - it must be less than 100.", 0

segment .bss
    name        resb NAME_SIZE  ; the user's name (null-terminated string)
    count       resd 1          ; how many times to print

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

; ---- 1. read the name ----
    mov     eax, ask_name
    call    print_string
    mov     eax, name           ; EAX = buffer address
    mov     ecx, NAME_SIZE      ; ECX = buffer size
    call    read_line           ; EAX = number of characters read
    cmp     eax, 0
    je      .empty_name

; ---- 2. read the count ----
    mov     eax, ask_count
    call    print_string
    call    read_number         ; EAX = number, CF = 1 if not a number
    jc      .not_a_number

; ---- 3. check 50 < count < 100 (signed compares) ----
    cmp     eax, LOWER_LIMIT
    jle     .too_small          ; count <= 50
    cmp     eax, UPPER_LIMIT
    jge     .too_large          ; count >= 100
    mov     [count], eax

; ---- 4. print the welcome message count times ----
    mov     ecx, 1              ; ecx = i = 1
.print_loop:
    mov     eax, ecx
    call    print_int           ; line number, so the count is easy to check
    mov     eax, welcome1
    call    print_string        ; ": Welcome, "
    mov     eax, name
    call    print_string        ; the name
    mov     eax, welcome2
    call    print_string        ; "!"
    call    print_nl
    inc     ecx                 ; i++
    cmp     ecx, [count]
    jle     .print_loop         ; while (i <= count)

    popa
    mov     eax, 0              ; success
    leave
    ret

; ---- error handling: print the message in EAX, return 1 ----
.empty_name:
    mov     eax, err_name
    jmp     .error
.not_a_number:
    mov     eax, err_nan
    jmp     .error
.too_small:
    mov     eax, err_small
    jmp     .error
.too_large:
    mov     eax, err_large
.error:
    call    print_string
    call    print_nl
    popa
    mov     eax, 1              ; exit status 1 = error
    leave
    ret
