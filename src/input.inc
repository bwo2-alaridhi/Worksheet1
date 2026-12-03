; input.inc - declarations for the safe input routines in input.asm
;
;   read_line   EAX = buffer address, ECX = buffer size -> EAX = length
;   read_number                                        -> EAX = value, CF = 1 if invalid

    extern  read_line, read_number
