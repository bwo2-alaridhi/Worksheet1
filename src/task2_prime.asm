; task2_prime.asm - Worksheet 1, Task 2: translting a full C program
; (PC Assembly Language section 2.4, Figure 2.3 - finding prime numbers)
;
;   unsigned guess, factor, limit;
;   printf("Find primes up to: ");
;   scanf("%u", &limit);
;   printf("2\n");                       
;   printf("3\n");
;   guess = 5;
;   while (guess <= limit) {
;       factor = 3;
;       while (factor * factor < guess && guess % factor != 0)
;           factor += 2;
;       if (guess % factor != 0)
;           printf("%d\n", guess);
;       guess += 2;                      
;   }
;


%include "asm_io.inc"
%include "input.inc"

segment .data
    prompt      db  "Find primes up to: ", 0
    err_bad     db  "Error: please enter a whole number of 0 or more.", 0

segment .bss
    limit       resd 1
    guess       resd 1

segment .text
    global asm_main
asm_main:
    enter   0, 0
    pusha

    mov     eax, prompt
    call    print_string
    call    read_number
    jc      .invalid
    cmp     eax, 0              ; negative numbers are not allowed
    jl      .invalid
    mov     [limit], eax

    cmp     dword [limit], 2    ; printf("2\n") - only if 2 <= limit
    jb      .finished
    mov     eax, 2
    call    print_int
    call    print_nl
    cmp     dword [limit], 3    ; printf("3\n") - only if 3 <= limit
    jb      .finished
    mov     eax, 3
    call    print_int
    call    print_nl

    mov     dword [guess], 5    ; guess = 5
.while_limit:                   ; while (guess <= limit)
    mov     eax, [guess]
    cmp     eax, [limit]
    ja      .finished           ; unsigned "above" -> guess > limit -> stop

    mov     ebx, 3              ; ebx = factor = 3
.while_factor:
    mov     eax, ebx
    mul     eax                 ; edx:eax = factor * factor
    jc      .end_while_factor   ; does not fit in 32 bits -> certainly >= guess
    cmp     eax, [guess]
    jae     .end_while_factor   ; !(factor * factor < guess)
    mov     eax, [guess]
    xor     edx, edx            ; div divides edx:eax, so clear edx first
    div     ebx                 ; eax = guess / factor, edx = guess % factor
    cmp     edx, 0
    je      .end_while_factor   ; !(guess % factor != 0)
    add     ebx, 2              ; factor += 2
    jmp     .while_factor
.end_while_factor:

    mov     eax, [guess]        ; if (guess % factor != 0) print guess
    xor     edx, edx
    div     ebx
    cmp     edx, 0
    je      .next_guess
    mov     eax, [guess]
    call    print_int
    call    print_nl
.next_guess:
    add     dword [guess], 2    ; guess += 2
    jmp     .while_limit

.finished:
    popa
    mov     eax, 0
    leave
    ret

.invalid:
    mov     eax, err_bad
    call    print_string
    call    print_nl
    popa
    mov     eax, 1
    leave
    ret
