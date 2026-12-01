# Full name: Phạm Nguyễn Minh Tâm
# Student ID: 26560053
# Course: CSBU102 - Computer System
# Lab: LAB 04
# Experiment: Extension - A procedure that calls itself
# Purpose: Read a non-negative integer and compute its sum recursively.
#
# Register Plan
# $a0: n for sum_to, or the result to print in main.
# $v0: syscall service number, input n, or recursive result.
# $zero: constant zero for the base case and copying values.
# $sp: stack pointer. $ra: return address of each call.
#
# Stack Frame Layout
# Each recursive frame is 8 bytes: 4($sp) saved $ra, 0($sp) saved n.
# The base case and main use no frame.

# Step E.1: Trace the recursive calls with n = 3.
# Step E.2: The personal input is 5 + 3 = 8.
.text
.globl main
main:
    li   $v0, 5             # read n (n >= 0)
    syscall
    add  $a0, $v0, $zero
    jal  sum_to             # $v0 = sum_to(n)
    add  $a0, $v0, $zero    # print the result
    li   $v0, 1
    syscall
    li   $v0, 10
    syscall

# sum_to(n = $a0): returns 1 + 2 + ... + n in $v0
sum_to:
    bne  $a0, $zero, st_rec # n != 0: go to the recursive case
    addi $v0, $zero, 0      # base case: sum_to(0) = 0
    jr   $ra
st_rec:
    addi $sp, $sp, -8       # frame: $ra and n
    sw   $ra, 4($sp)
    sw   $a0, 0($sp)
    addi $a0, $a0, -1
    jal  sum_to             # $v0 = sum_to(n - 1)
    lw   $a0, 0($sp)        # n again
    add  $v0, $v0, $a0      # n + sum_to(n - 1)
    lw   $ra, 4($sp)
    addi $sp, $sp, 8
    jr   $ra
