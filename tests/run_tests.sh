#!/usr/bin/env bash
# run_tests.sh - automated tests for Worksheet 1.  Run with:  make test
#
# Each test feeds input to a program (as if typed on the keyboard) and checks:
#   - the exit status (0 = success, 1 = the program reported an error)
#   - the output contains every expected piece of text
#     ("!text" means the output must NOT contain that text,
#      "=text" means the whole output must be exactly that text)
# Output lines are joined with " | " so several lines can be checked at once.
# Every program runs under a 10 second timeout, so an infinite loop is a FAIL.

BIN=build
PASS=0
FAIL=0

# check ID PROGRAM INPUT EXIT_STATUS EXPECTED...
check() {
    local id=$1 prog=$2 input=$3 want_status=$4
    shift 4
    local out status ok=1 problem=""
    out=$(printf "%b" "$input" | timeout 10 "./$BIN/$prog" 2>&1)
    status=$?
    out=$(printf "%s" "$out" | sed ':a;N;$!ba;s/\n/ | /g')
    if [ "$status" -ne "$want_status" ]; then
        ok=0; problem="exit status $status, expected $want_status"
    fi
    for expect in "$@"; do
        case "$expect" in
            !*) [[ "$out" == *"${expect:1}"* ]] && { ok=0; problem="found unwanted '${expect:1}'"; } ;;
            =*) [[ "$out" == "${expect:1}" ]]   || { ok=0; problem="output is not exactly '${expect:1}'"; } ;;
            *)  [[ "$out" == *"$expect"* ]]     || { ok=0; problem="missing '$expect'"; } ;;
        esac
    done
    if [ $ok -eq 1 ]; then
        PASS=$((PASS + 1)); printf "PASS  %s\n" "$id"
    else
        FAIL=$((FAIL + 1)); printf "FAIL  %s  (%s)\n      output: %s\n" "$id" "$problem" "$out"
    fi
}

# result ID CONDITION_TEXT TRUE/FALSE - for tests computed in the script itself
result() {
    if [ "$3" = "true" ]; then PASS=$((PASS + 1)); printf "PASS  %s\n" "$1"
    else FAIL=$((FAIL + 1)); printf "FAIL  %s  (%s)\n" "$1" "$2"; fi
}

echo "==== Task 1: task1 (slide 18) ===="
check "T1.1  15 + 6 printed"                    task1   ""                0 "=21"

echo "==== Task 1: task1_2 (slide 22) ===="
check "T1.2  15 + 6"                            task1_2 "15\n6\n"         0 "The sum of 15 and 6 is: 21"
check "T1.3  zeros"                             task1_2 "0\n0\n"          0 "The sum of 0 and 0 is: 0"
check "T1.4  negative + positive"               task1_2 "-7\n3\n"         0 "The sum of -7 and 3 is: -4"
check "T1.5  two negatives"                     task1_2 "-5\n-10\n"       0 "The sum of -5 and -10 is: -15"
check "T1.6  overflow wraps (2147483647 + 1)"   task1_2 "2147483647\n1\n" 0 "is: -2147483648"
check "T1.7  read_int reads 075 as octal (61)"  task1_2 "075\n010\n"      0 "The sum of 61 and 8 is: 69"

echo "==== Task 2: task2_if  (1) EAX==0  (2) EAX>=5 JGE  (3) EAX>=5 JS/JO ===="
R1="(1) if (EAX == 0)            -> EBX = "
R2="(2) if (EAX >= 5) using JGE  -> EBX = "
R3="(3) if (EAX >= 5) using JS/JO -> EBX = "
check "IF.1  EAX = 0"                    task2_if "0\n"           0 "${R1}1" "${R2}2" "${R3}2"
check "IF.2  EAX = 5 (boundary)"         task2_if "5\n"           0 "${R1}2" "${R2}1" "${R3}1"
check "IF.3  EAX = 4 (just below)"       task2_if "4\n"           0 "${R1}2" "${R2}2" "${R3}2"
check "IF.4  EAX = -1 (signed compare)"  task2_if "-1\n"          0 "${R1}2" "${R2}2" "${R3}2"
check "IF.5  EAX = 2147483647 (max)"     task2_if "2147483647\n"  0 "${R1}2" "${R2}1" "${R3}1"
check "IF.6  EAX = -2147483648 (min, CMP overflows)" task2_if "-2147483648\n" 0 "${R1}2" "${R2}2" "${R3}2"
check "IF.7  letters rejected"           task2_if "abc\n"         1 "please enter a whole number"
check "IF.8  too big for 32 bits"        task2_if "2147483648\n"  1 "please enter a whole number"

echo "==== Task 2: task2_loops  (a) LOOP  (b) while  (c) do-while ===="
LA="(a) LOOP instruction : sum = "
LB="(b) while loop       : sum = "
LC="(c) do-while loop    : sum = "
check "LP.1  n = 10 (the book's program)" task2_loops "10\n"    0 "${LA}55 " "${LB}55 " "${LC}55"
check "LP.2  n = 1"                       task2_loops "1\n"     0 "${LA}1 " "${LB}1 " "${LC}1"
check "LP.3  n = 0 (LOOP guard needed)"   task2_loops "0\n"     0 "${LA}0 " "${LB}0 " "${LC}0"
check "LP.4  n = -3 (do-while runs once)" task2_loops "-3\n"    0 "${LA}0 " "${LB}0 " "${LC}-3"
check "LP.5  n = 65535 (largest that fits)" task2_loops "65535\n" 0 "${LA}2147450880 " "${LB}2147450880 " "${LC}2147450880"
check "LP.6  n = 65536 (sum overflows)"   task2_loops "65536\n" 0 "${LA}-2147450880 " "${LB}-2147450880 " "${LC}-2147450880"
check "LP.7  letters rejected"            task2_loops "x\n"     1 "please enter a whole number"

echo "==== Task 2: task2_prime ===="
P="Find primes up to: "
check "PR.1  primes up to 20"       task2_prime "20\n" 0 "=${P}2 | 3 | 5 | 7 | 11 | 13 | 17 | 19"
check "PR.2  limit 0 prints nothing" task2_prime "0\n" 0 "=${P}"
check "PR.3  limit 1 prints nothing" task2_prime "1\n" 0 "=${P}"
check "PR.4  limit 2"               task2_prime "2\n"  0 "=${P}2"
check "PR.5  limit 3"               task2_prime "3\n"  0 "=${P}2 | 3"
check "PR.6  squares are not prime (limit 25)" task2_prime "25\n" 0 "| 23" "!| 9 |" "!| 15 |" "!| 21 |" "!| 25"
check "PR.7  negative rejected"     task2_prime "-5\n" 1 "whole number of 0 or more"
COUNT=$(printf "1000\n" | timeout 10 ./$BIN/task2_prime | wc -l)
result "PR.8  168 primes below 1000 (known value)" "got $COUNT" "$([ "$COUNT" -eq 168 ] && echo true)"

echo "==== Task 2: task2_welcome (valid count is 51..99) ===="
check "WE.1  count 51 (lowest valid)"   task2_welcome "Ali\n51\n"  0 "1: Welcome, Ali!" "51: Welcome, Ali!" "!52: Welcome"
check "WE.2  count 99 (highest valid)"  task2_welcome "Ali\n99\n"  0 "99: Welcome, Ali!" "!100: Welcome"
check "WE.3  count 75 (typical)"        task2_welcome "Ali\n75\n"  0 "75: Welcome, Ali!" "!76: Welcome"
check "WE.4  count 50 (boundary)"       task2_welcome "Ali\n50\n"  1 "too small" "!Welcome, Ali"
check "WE.5  count 100 (boundary)"      task2_welcome "Ali\n100\n" 1 "too large" "!Welcome, Ali"
check "WE.6  count 0"                   task2_welcome "Ali\n0\n"   1 "too small"
check "WE.7  negative count"            task2_welcome "Ali\n-60\n" 1 "too small"
check "WE.8  letters"                   task2_welcome "Ali\nabc\n" 1 "please enter a whole number"
check "WE.9  empty count"               task2_welcome "Ali\n\n"    1 "please enter a whole number"
check "WE.10 decimal point"             task2_welcome "Ali\n7.5\n" 1 "please enter a whole number"
check "WE.11 huge number"               task2_welcome "Ali\n99999999999\n" 1 "please enter a whole number"
check "WE.12 leading zero is decimal"   task2_welcome "Ali\n075\n" 0 "75: Welcome" "!76: Welcome"
check "WE.13 spaces around the number"  task2_welcome "Ali\n 60 \n" 0 "60: Welcome, Ali!" "!61: Welcome"
check "WE.14 empty name"                task2_welcome "\n75\n"     1 "name cannot be empty"
check "WE.15 name with spaces"          task2_welcome "Muhammad Ali Khan\n55\n" 0 "55: Welcome, Muhammad Ali Khan!"
LONG=$(printf 'A%.0s' $(seq 1 100))
CUT=$(printf 'A%.0s' $(seq 1 63))
check "WE.16 100-char name cut to 63"   task2_welcome "$LONG\n55\n" 0 "55: Welcome, $CUT!"

echo "==== Task 2: task2_array ===="
check "AR.1  first element is 1"   task2_array "" 0 "array[0]  = 1"
check "AR.2  last element is 100"  task2_array "" 0 "array[99] = 100"
check "AR.3  sum is 5050"          task2_array "" 0 "Sum of all 100 elements = 5050"

echo "==== Task 2: task2_range (valid: 1 <= start <= end <= 100) ===="
check "RA.1  whole array 1..100"   task2_range "1\n100\n"   0 "Sum of all 100 elements = 5050" "Sum of elements 1 to 100 = 5050"
check "RA.2  10..20"               task2_range "10\n20\n"   0 "Sum of elements 10 to 20 = 165"
check "RA.3  single element 50"    task2_range "50\n50\n"   0 "Sum of elements 50 to 50 = 50"
check "RA.4  first element only"   task2_range "1\n1\n"     0 "Sum of elements 1 to 1 = 1"
check "RA.5  last element only"    task2_range "100\n100\n" 0 "Sum of elements 100 to 100 = 100"
check "RA.6  start 0"              task2_range "0\n10\n"    1 "between 1 and 100"
check "RA.7  end 101"              task2_range "1\n101\n"   1 "between 1 and 100"
check "RA.8  start 101"            task2_range "101\n102\n" 1 "between 1 and 100"
check "RA.9  negative start"       task2_range "-5\n10\n"   1 "between 1 and 100"
check "RA.10 end before start"     task2_range "20\n10\n"   1 "cannot be before the start"
check "RA.11 letters for start"    task2_range "abc\n10\n"  1 "please enter a whole number"
check "RA.12 letters for end"      task2_range "10\nabc\n"  1 "please enter a whole number"

# RA.13: compare 200 ranges against the formula (a + b) * (b - a + 1) / 2
BAD=0
for a in $(seq 1 100); do
    for b in $a 100; do
        want=$(( (a + b) * (b - a + 1) / 2 ))
        got=$(printf "%d\n%d\n" $a $b | ./$BIN/task2_range | tail -1 | sed 's/.*= //')
        [ "$got" = "$want" ] || BAD=$((BAD + 1))
    done
done
result "RA.13 200 ranges match (a+b)(b-a+1)/2" "$BAD ranges wrong" "$([ $BAD -eq 0 ] && echo true)"

echo
echo "Passed: $PASS   Failed: $FAIL"
[ $FAIL -eq 0 ]
