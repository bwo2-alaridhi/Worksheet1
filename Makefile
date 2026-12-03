# Makefile - Worksheet 1, Task 3
#
# Builds every program from Tasks 1 and 2. Run from the repository root:
#   make              build everything (the default rule 'all')
#   make task1        build one program (any name from PROGRAMS)
#   make test         build everything, then run the automated tests
#   make clean        delete everything that was built
#
# Object files and executables go in build/, so src/ only holds source code.
# Run a program with e.g.  ./build/task1

SRC   := src
BUILD := build

# -f elf   : 32-bit ELF object files
# -I       : where %include looks for asm_io.inc and input.inc
AS      := nasm
ASFLAGS := -f elf -I$(SRC)/

# -m32     : 32-bit code, to match the 32-bit objects from nasm
# -no-pie  : our assembler uses absolute addresses (e.g. mov eax, [integer1]),
#            so link a normal executable rather than a position-independent one
CC      := gcc
CFLAGS  := -m32 -Wall
LDFLAGS := -m32 -no-pie

PROGRAMS := task1 task1_2 \
            task2_if task2_loops task2_prime \
            task2_welcome task2_array task2_range

# Object files every program needs: the C driver and the asm_io library
COMMON := $(BUILD)/driver.o $(BUILD)/asm_io.o
# The safe input routines used by the Task 2 programs that read numbers
INPUT  := $(BUILD)/input.o

# 'all' is first, so it is the default when you type just 'make'
all: $(addprefix $(BUILD)/,$(PROGRAMS))

# Short names: 'make task1' builds build/task1
$(PROGRAMS): %: $(BUILD)/%

# ---- Linking: one rule per executable (target: prerequisites) ----
$(BUILD)/task1:         $(COMMON) $(BUILD)/task1.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task1_2:       $(COMMON) $(BUILD)/task1_2.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task2_if:      $(COMMON) $(INPUT) $(BUILD)/task2_if.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task2_loops:   $(COMMON) $(INPUT) $(BUILD)/task2_loops.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task2_prime:   $(COMMON) $(INPUT) $(BUILD)/task2_prime.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task2_welcome: $(COMMON) $(INPUT) $(BUILD)/task2_welcome.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task2_array:   $(COMMON) $(BUILD)/task2_array.o
	$(CC) $(LDFLAGS) $^ -o $@

$(BUILD)/task2_range:   $(COMMON) $(INPUT) $(BUILD)/task2_range.o
	$(CC) $(LDFLAGS) $^ -o $@

# ---- Compiling: pattern rules turn any src/X.asm or src/X.c into build/X.o ----
# $< = the first prerequisite (the source file), $@ = the target (the .o file)
# The .inc files are prerequisites too, so editing them rebuilds the objects.
$(BUILD)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc $(SRC)/input.inc | $(BUILD)
	$(AS) $(ASFLAGS) $< -o $@

$(BUILD)/%.o: $(SRC)/%.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

# Create build/ if it does not exist ('| $(BUILD)' above = order-only:
# the folder must exist, but its timestamp never forces a rebuild)
$(BUILD):
	mkdir -p $(BUILD)

# ---- Testing and cleaning ----
test: all
	bash tests/run_tests.sh

clean:
	rm -rf $(BUILD)

# These targets are actions, not files
.PHONY: all test clean $(PROGRAMS)
