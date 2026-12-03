/*
 * driver.c - C entry point for all Worksheet 1 programs.
 *
 * The C runtime calls main(), which calls asm_main() (written in assembler).
 * cdecl means: arguments on the stack, return value in EAX.
 * Whatever asm_main leaves in EAX becomes the program's exit status.
 */
int __attribute__((cdecl)) asm_main( void );

int main() {
  int ret_status;
  ret_status = asm_main();
  return ret_status;
}
