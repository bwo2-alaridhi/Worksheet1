# Worksheet 1 - Assembler

Name:  
Student ID: 

This worksheet was about writing small programs in NASM assembler and calling them from C. All the code is in the `src` folder and everything is built with the Makefile in the main folder.

## Repository layout

```
worksheet1/
    README.md
    Makefile                 builds all the programs (Task 3)
    .gitignore               stops the build folder going into git
    src/
        asm_io.asm           input/output functions (given on Blackboard)
        asm_io.inc           declarations for asm_io (given on Blackboard)
        driver.c             C main() that calls asm_main
        task1.asm            Task 1 - slide 18
        task1_2.asm          Task 1 - slide 22
        input.asm            my functions for reading input safely
        input.inc            declarations for input.asm
        task2_if.asm         Task 2 - if statements from the book
        task2_loops.asm      Task 2 - for loop from the book, done 3 ways
        task2_prime.asm      Task 2 - prime numbers program from the book
        task2_welcome.asm    Task 2 - name and welcome message
        task2_array.asm      Task 2 - array of 100 numbers
        task2_range.asm      Task 2 - sum of a range in the array
    tests/
        run_tests.sh         test script (make test)
    screenshots/             screenshots used in this README
```

When you run `make`, a `build` folder is created with all  object files and programs. It is not in repo because `make` can always make it again.

## How to build and run

```bash
make             
./build/task1     # run a program
make test         # runs my test script
make clean       
```

![make and make test](screenshots/make_test.png)

---

## Task 1

For this task I made two programs: `task1.asm` (from slide 18) and `task1_2.asm` (from slide 22).

### How it works

The program starts in C. `driver.c` has the `main()` function and all it does is call my assembler function `asm_main`:

```c
int __attribute__((cdecl)) asm_main( void );
...
ret_status = asm_main();
```

`cdecl` is  calling convention, it means value  function returns comes back in  EAX register. So whatever is in EAX when `asm_main` finishes becomes  return value of  program.

In `task1.asm`  two numbers are stored in `.data` section and  result goes in `.bss`, which is just reserved space:

```nasm
segment .data
    integer1    dd  15
    integer2    dd  6
segment .bss
    result      resd 1
...
    mov     eax, [integer1]     ; load the value of integer1
    add     eax, [integer2]     ; add integer2 to it
    mov     [result], eax       ; save the answer
    call    print_int           ; prints whatever is in EAX
```

The square brackets mean " value stored at this address". Without brackets, like `mov eax, msg1` in `task1_2.asm`, EAX gets the adress itself. That is what `print_string` needs, because it has to know where string starts in memory.

`task1_2.asm` asks for two numbers with `read_int`, adds them and prints the sentence "The sum of X and Y is: Z".

To build it by hand I used the comands from  worksheet:

```bash
nasm -f elf task1.asm -o task1.o
nasm -f elf asm_io.asm -o asm_io.o
gcc -m32 -c driver.c -o driver.o
gcc -m32 driver.o task1.o asm_io.o -o task1
```

`-m32` is neded because `nasm -f elf` makes 32-bit code, and you can't link 32-bit and 64-bit files together.

### Results

![task1 and task1_2 running](screenshots/task1.png)

| Input | Expected | Got |
|-------|----------|-----|
| task1 | 21 | 21 |
| 15 and 6 | 21 | 21 |
| -7 and 3 | -4 | -4 |
| 2147483647 and 1 | too big for 32 bits | -2147483648 |
| 075 and 010 | 75 + 10 = 85 | 61 + 8 = 69 |
| abc | an error | a random number |

The normal cases all worked. The last three were more interesting:

- 2147483647 is  biggest number that fits in a signed 32-bit register, so adding 1 to it wraps round to  most negative number.
- `read_int` uses `scanf("%i")`, and `%i` reads a number starting with 0 as octal. So 075 became 61.
- If you type letters, `read_int` doesn't give any error, it just returns a random number.

Because of  last two problems I wrote my own input function for Task 2.

---

## Task 2

### Reading input safely (`input.asm`)

Task 2 needs to check what user types, so I wrote two functions in `input.asm`:

- `read_number` reads  line one character at a time with `read_char` and builds  number itself. It only accepts digits (with optional minus sign), and it sets the carry flag if input is not a valid number. It always reads in decimal.
- `read_line` reads a line of text ( name) into a buffer. If  text is longer than the buffer,  extra characters is thrown away so nothing gets overwritten.

```nasm
    sub     eax, '0'        ; turn the character '7' into the number 7
    ...
    mul     edx             ; number = number * 10
    jc      .overflow       ; too big for 32 bits
    add     eax, esi        ; + the new digit
```

The other programs use it like this:

```nasm
    call    read_number
    jc      .not_a_number   ; carry flag set = invalid input
```

### C programs translated to assembler

From sections 2.2 and 2.3 of  PC Assembly book I translated  if statements and loop. I also did  prime number program from section 2.4.

**If statements (`task2_if.asm`)**

```c
if (EAX == 0) EBX = 1; else EBX = 2;
if (EAX >= 5) EBX = 1; else EBX = 2;
```

In assembler  if is a `cmp` followed by a jump. `cmp` does a subtraction but only keeps  flags, not  answer:

```nasm
    cmp     eax, 5
    jge     .then2          ; jump if eax >= 5
    mov     ebx, 2          ; else part
    jmp     .next2
.then2:
    mov     ebx, 1          ; then part
.next2:
```

I also wrote the `>= 5` test a second time using only `js` and `jo`, like  book does, to see what `jge` really checks. For signed numbers "greater or equal" means  sign flag equals  overflow flag.

![task2_if running](screenshots/task2_if.png)

**Loop (`task2_loops.asm`)**

```c
sum = 0;
for (i = n; i > 0; i--)
    sum += i;
```

I did this loop three ways: with  `LOOP` instruction, as while loop and as a do-while loop. The while loop checks  condition at  top:

```nasm
.while_start:
    cmp     ecx, 0
    jle     .while_end      ; stop when i <= 0
    add     eax, ecx        ; sum += i
    dec     ecx             ; i--
    jmp     .while_start
.while_end:
```

**Prime numbers (`task2_prime.asm`)**

This prints all primes up to a number. For each odd number it tries dividing by odd factors until factor x factor is bigger than  number. The C code uses `unsigned` variables, so I used unsigned jumps (`ja`, `jb`, `jae`), and `div` to get  ramainder.

![loops and primes running](screenshots/task2_loops_prime.png)

| Program | Input | Expected | Got |
|---------|-------|----------|-----|
| if | 0 | EBX = 1, 2, 2 | same |
| if | 5 | EBX = 2, 1, 1 | same |
| if | -1 | EBX = 2, 2, 2 | same |
| if | -2147483648 | EBX = 2, 2, 2 | same |
| loops | 10 | 55 three times | same |
| loops | 0 | 0 | 0 (after fixing LOOP) |
| loops | -3 | 0 | 0, 0 and -3 |
| prime | 20 | 2 3 5 7 11 13 17 19 | same |
| prime | 1 | nothing | nothing (after fixing) |
| prime | 1000 | 168 primes | 168 |

What I noticed:

- `LOOP` takes 1 away from ECX before it checks it. So when n is 0, ECX becomes 0xFFFFFFFF and the loop runs over 4 billion times. I added a check before the loop so it skips the loop when n <= 0,  same as  C `for` loop.
- With -3 the do-while gives -3. That's because a do-while always runs its body once before it checks the condition.
- The book's prime program always prints 2 and 3, even if limit is 0 or 1. I changed it to only print them if they is within  limit.
- For -2147483648, `cmp eax, 5` overflows, so  sign flag on its own gives  wrong answer. That's why `jge` checks  overflow flag too.

### Welcome program (`task2_welcome.asm`)

This asks for your name and how many times to print a welcome message. The number has to be more than 50 and less than 100:

```nasm
    cmp     eax, 50
    jle     .too_small      ; 50 or less
    cmp     eax, 100
    jge     .too_large      ; 100 or more
```

If the number is ok it prints "Welcome, name!" that many times, with the line number in front so you can check the count. Otherwise it prints an error message and returns 1 instead of 0.

![welcome program running](screenshots/task2_welcome.png)

| Input | Expected | Got |
|-------|----------|-----|
| 51 | 51 lines | 51 lines |
| 99 | 99 lines | 99 lines |
| 50 | too small error | too small error |
| 100 | too large error | too large error |
| -60 | too small error | too small error |
| abc | not a number error | not a number error |
| 7.5 | not a number error | not a number error |
| 075 | 75 lines | 75 lines |
| empty name | name error | name error |
| 100 letter name | cut to 63 letters | cut to 63 letters |

The most important tests was 50, 51, 99 and 100. If I had used `jl` instead of `jle`, the program would still work for most numbers and only go wrong at exactly 50.

### Array (`task2_array.asm`) and range sum (`task2_range.asm`)

The array is 100 numbers, reserved with `resd 100`. Each number takes 4 bytes, so element i is at `array + i*4`:

```nasm
.init_loop:
    mov     eax, ecx
    inc     eax                     ; value = i + 1
    mov     [array + ecx*4], eax    ; array[i] = i + 1
    inc     ecx
    cmp     ecx, 100
    jl      .init_loop
```

A second loop adds them all up, which gives 5050.

`task2_range.asm` does same, then asks for a start and end position (1 to 100). It checks that both is between 1 and 100 and that  end is not before  start, then adds up just that part of  array.

![array and range running](screenshots/task2_array_range.png)

| Input | Expected | Got |
|-------|----------|-----|
| whole array | 5050 | 5050 |
| 10 to 20 | 165 | 165 |
| 1 to 1 | 1 | 1 |
| 100 to 100 | 100 | 100 |
| 0 to 10 | error | error |
| 1 to 101 | error | error |
| 20 to 10 | error | error |
| abc | error | error |

For range program,  test script also tries 200 different ranges and checks each answer against the formula (a + b) x (b - a + 1) / 2.

---

## Task 3 - Makefile

The Makefile builds all  programs from Task 1 and 2. `all` is  first rule, so typing `make` builds everything. There is also a rule for each program, so `make task1` builds just that one.

Each program has a rule that says which object files it needs:

```make
$(BUILD)/task2_welcome: $(COMMON) $(INPUT) $(BUILD)/task2_welcome.o
	$(CC) $(LDFLAGS) $^ -o $@
```

`$^` means all the files after  colon and `$@` means the file being made. One pattern rule turns any `.asm` file into a `.o` file, so I didn't have to write it out for every program:

```make
$(BUILD)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc $(SRC)/input.inc | $(BUILD)
	$(AS) $(ASFLAGS) $< -o $@
```

`make` checks the time each file was last changed and only rebuilds what is out of date. In the screenshot,  first `make` does nothing because nothing changed. After `touch` on one file, only that program gets rebuilt.

![make only rebuilding what changed](screenshots/make_incremental.png)

I also added `-no-pie` when linking. Without it gcc gives a warning, because my assembler uses fixed addresses like `[integer1]`.

---

## Testing

`tests/run_tests.sh` (run with `make test`) runs every program with different inputs and checks  output and  return value. It has 62 tests. They cover:

- normal inputs
- boundary values, e.g. 50, 51, 99 and 100 for the welcome program
- wrong input such as letters, empty lines, decimals and numbers too big for 32 bits

Each program also has a 10 second time limit, so if a loop never ends  test fails instead of getting stuck. To check the script can actually catch a bug, I changed  welcome program's upper limit to 101, and the 100 test failed.

![all tests passing](screenshots/tests.png)

---

## What I learned

- In assembler every if and loop is just `cmp` and a jump, and  jump only looks at the flags. You have to pick signed jumps (`jl`, `jg`) or unsigned ones (`jb`, `ja`) yourself, which C does for you.
- An array is just a start address plus an offset, and `[array + ecx*4]` is basically what C does with `array[i]`.
- Testing odd inputs found real problems:  octal input,  random number from leters,  `LOOP` bug and  prime program printing 2 and 3. I would not has found them with normal inputs.
- The programs only use 32-bit numbers, so very big sums wrap round. Also, if the input is wrong  program just stops. Next time I would make it ask again.
