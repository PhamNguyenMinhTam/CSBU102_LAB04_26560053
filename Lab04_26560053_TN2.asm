# Full name: Phạm Nguyễn Minh Tâm
# Student ID: 26560053
# Course: CSBU102 - Computer System
# Lab: LAB 04
# Experiment: 2 - Keeping a value across a call
# Purpose: Print the difference between the highest and lowest scores in each class.
#
# Register Plan
# $a0: array address or syscall print argument.
# $a1: array length or number to print with show.
# $v0: current extreme, spread result, or syscall service number.
# $s0: maximum kept across the call to min_array.
# $t0: array index. $t1: comparison flag.
# $t2: byte offset and then element address. $t3: element value.
# $zero: constant zero. $sp: stack pointer. $ra: return address.
#
# Stack Frame Layout
# spread (16 bytes): 12($sp) saved $ra, 8($sp) saved $s0,
# 4($sp) array address, 0($sp) array length.
# The other procedures use no frame.

.data
classA: .word 72, 55, 90, 48, 63, 85, 39, 77, 60, 94
classB: .word 45, 81, 66, 50, 92, 38, 70, 59
msgA:   .asciiz "Class A spread: "
msgB:   .asciiz "Class B spread: "
nl:     .asciiz "\n"
.text
.globl main
# Step 2.1: Find both extremes and print the spread of each class.
main:
    la   $a0, classA
    addi $a1, $zero, 10
    jal  spread             # $v0 = spread of class A
    la   $a0, msgA
    add  $a1, $v0, $zero
    jal  show
    la   $a0, classB
    addi $a1, $zero, 8
    jal  spread             # $v0 = spread of class B
    la   $a0, msgB
    add  $a1, $v0, $zero
    jal  show
    li   $v0, 10
    syscall

# Step 2.2: min_array uses $t0 as its index and overwrote the old maximum.
# Step 2.3: Keep the maximum in $s0 and preserve its caller's value.
spread:
    addi $sp, $sp, -16      # frame: four words
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $a0, 4($sp)        # keep addr
    sw   $a1, 0($sp)        # keep n
    jal  max_array
    add  $s0, $v0, $zero    # keep the largest in $s0
    lw   $a0, 4($sp)
    lw   $a1, 0($sp)
    jal  min_array
    sub  $v0, $s0, $v0
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
    jr   $ra

# max_array(addr = $a0, n = $a1): returns the largest of n words in $v0
max_array:
    lw   $v0, 0($a0)        # largest = element 0
    addi $t0, $zero, 1      # i = 1
max_loop:
    slt  $t1, $t0, $a1      # $t1 = 1 if i < n
    beq  $t1, $zero, max_end
    sll  $t2, $t0, 2
    add  $t2, $t2, $a0      # $t2 = address of element i
    lw   $t3, 0($t2)
    slt  $t1, $v0, $t3      # $t1 = 1 if largest < element i
    beq  $t1, $zero, max_next
    add  $v0, $t3, $zero    # new largest
max_next:
    addi $t0, $t0, 1        # i = i + 1
    j    max_loop
max_end:
    jr   $ra

# min_array(addr = $a0, n = $a1): returns the smallest of n words in $v0
min_array:
    lw   $v0, 0($a0)        # smallest = element 0
    addi $t0, $zero, 1      # i = 1
min_loop:
    slt  $t1, $t0, $a1      # $t1 = 1 if i < n
    beq  $t1, $zero, min_end
    sll  $t2, $t0, 2
    add  $t2, $t2, $a0      # $t2 = address of element i
    lw   $t3, 0($t2)
    slt  $t1, $t3, $v0      # $t1 = 1 if element i < smallest
    beq  $t1, $zero, min_next
    add  $v0, $t3, $zero    # new smallest
min_next:
    addi $t0, $t0, 1        # i = i + 1
    j    min_loop
min_end:
    jr   $ra

# show prints the label in $a0 and the integer in $a1.
show:
    li   $v0, 4
    syscall
    add  $a0, $a1, $zero
    li   $v0, 1
    syscall
    la   $a0, nl
    li   $v0, 4
    syscall
    jr   $ra
