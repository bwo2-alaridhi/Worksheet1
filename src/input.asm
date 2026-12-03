; input.asm - safer keyboard input routines for Worksheet 1, Task 2
;
; Why this file exists:
;   asm_io's read_int uses scanf("%i"), which has two problems found in testing:
;     1. If the user types letters, scanf fails and read_int returns whatever
;        garbage was on the stack (e.g. 134529052) - there is no error signal.
;     2. "%i" treats a leading 0 as octal, so typing 075 gives 61.
;   read_number below reads the line character by character with read_char,
;   so it can reject bad input and always reads decimal.
;
; Both routines follow the asm_io style: arguments/results in registers, and
; every register except EAX is preserved.

%include "asm_io.inc"

segment .text
    global  read_line, read_number

; ---------------------------------------------------------------------------
; read_line - read one line of text into a buffer and null-terminate it.
;   Input:  EAX = address of the buffer
;           ECX = size of the buffer in bytes (room for the 0 is kept)
;   Output: EAX = number of characters stored (the newline is not stored)
;   Characters that do not fit are read and thrown away, so the next read
;   always starts on a new line.
; ---------------------------------------------------------------------------
read_line:
    push    edi
    push    edx
    push    ecx
    mov     edi, eax            ; edi = buffer address
    xor     edx, edx            ; edx = characters stored so far
    dec     ecx                 ; ecx = max characters (leave room for the 0)
.next_char:
    call    read_char           ; eax = next character, or -1 at end of input
    cmp     eax, 10             ; newline ends the line
    je      .done
    cmp     eax, -1             ; end of input (e.g. Ctrl-D or end of a file)
    je      .done
    cmp     edx, ecx            ; buffer full?
    jae     .next_char          ;   yes: discard this character
    mov     [edi + edx], al     ;   no:  store it
    inc     edx
    jmp     .next_char
.done:
    mov     byte [edi + edx], 0 ; null-terminate the string
    mov     eax, edx            ; return the length
    pop     ecx
    pop     edx
    pop     edi
    ret

; ---------------------------------------------------------------------------
; read_number - read one line and convert it to a signed decimal integer.
;   Accepts: optional spaces, optional '-', one or more digits, optional spaces.
;   Output:  CF = 0 and EAX = value          if the line was a valid integer
;            CF = 1 (EAX meaningless)        if it was empty, had other
;                                            characters, or did not fit in
;                                            32 bits (-2147483648..2147483647)
;   Usage:   call read_number
;            jc   invalid_input
; ---------------------------------------------------------------------------
%define NEGATIVE    1           ; flag bits kept in ECX
%define SAW_DIGIT   2
%define BAD_INPUT   4

read_number:
    push    ebx                 ; ebx = magnitude built up so far (unsigned)
    push    ecx                 ; ecx = flags (NEGATIVE / SAW_DIGIT / BAD_INPUT)
    push    edx
    push    esi                 ; esi = value of the current digit
    xor     ebx, ebx
    xor     ecx, ecx

.skip_leading_spaces:
    call    read_char
    cmp     eax, ' '
    je      .skip_leading_spaces
    cmp     eax, '-'            ; optional minus sign
    jne     .digit_loop
    or      ecx, NEGATIVE
    call    read_char

.digit_loop:                    ; while (eax is '0'..'9')
    cmp     eax, '0'
    jl      .after_digits
    cmp     eax, '9'
    jg      .after_digits
    sub     eax, '0'            ; character -> digit value 0..9
    mov     esi, eax
    mov     eax, ebx            ; magnitude = magnitude * 10 + digit
    mov     edx, 10
    mul     edx                 ; edx:eax = eax * 10, CF = 1 if > 32 bits
    jc      .overflow
    add     eax, esi
    jc      .overflow
    mov     ebx, eax
    or      ecx, SAW_DIGIT
    call    read_char
    jmp     .digit_loop
.overflow:
    or      ecx, BAD_INPUT      ; too big - remember, but keep reading the line
    or      ecx, SAW_DIGIT
    call    read_char
    jmp     .digit_loop

.after_digits:                  ; allow trailing spaces
    cmp     eax, ' '
    jne     .check_end
    call    read_char
    jmp     .after_digits
.check_end:
    cmp     eax, 10             ; newline: line finished
    je      .end_of_line
    cmp     eax, -1             ; end of input
    je      .end_of_line
    or      ecx, BAD_INPUT      ; anything else (letters, '.', etc.) is invalid
.discard_rest:                  ; throw away the rest of the line
    call    read_char
    cmp     eax, 10
    je      .end_of_line
    cmp     eax, -1
    jne     .discard_rest

.end_of_line:
    test    ecx, SAW_DIGIT      ; no digits at all (empty line, "-", "abc")
    jz      .invalid
    test    ecx, BAD_INPUT
    jnz     .invalid
    test    ecx, NEGATIVE
    jnz     .make_negative
    cmp     ebx, 0x7FFFFFFF     ; largest positive 32-bit signed value
    ja      .invalid
    mov     eax, ebx
    jmp     .valid
.make_negative:
    cmp     ebx, 0x80000000     ; magnitude of the most negative value
    ja      .invalid
    mov     eax, ebx
    neg     eax                 ; two's complement negation

.valid:
    pop     esi
    pop     edx
    pop     ecx
    pop     ebx
    clc                         ; CF = 0: success (pop does not change flags)
    ret
.invalid:
    pop     esi
    pop     edx
    pop     ecx
    pop     ebx
    stc                         ; CF = 1: invalid input
    ret
