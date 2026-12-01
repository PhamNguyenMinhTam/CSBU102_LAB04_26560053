# Full name: Phạm Nguyễn Minh Tâm
# Student ID: 26560053
# Course: CSBU102 - Computer System
# Lab: LAB 04
# Experiment: 3 - Three levels deep: the class report
# Purpose: Print the total, passing count, and spread for each class.
#
# Register Plan
# $a0: array address or syscall print argument.
# $a1: array length or number to print with show. $a2: pass mark.
# $v0: running total, passing count, extreme, spread, or syscall service.
# $s0: array address in report and maximum in spread.
# $s1: array length in report. $s2: pass mark in report.
# $t0: array pointer in sum_array/count_pass and index in max_array/min_array.
# $t1: remaining count in sum_array/count_pass and comparison in max_array/min_array.
# $t2: score in sum_array/count_pass and offset/address in max_array/min_array.
# $t3: pass comparison in count_pass and score in max_array/min_array.
# $zero: constant zero. $sp: stack pointer. $ra: return address.
#
# Stack Frame Layout
# report (16 bytes): 12($sp) saved $ra, 8($sp) saved $s0,
# 4($sp) saved $s1, 0($sp) saved $s2.
# spread (16 bytes): 12($sp) saved $ra, 8($sp) saved $s0,
# 4($sp) array address, 0($sp) array length.
# The other procedures use no frame.

.data
classA: .word 72, 55, 90, 48, 63, 85, 39, 77, 60, 94
classB: .word 45, 81, 66, 50, 92, 38, 70, 59
hdrA:   .asciiz "== Class A ==\n"
hdrB:   .asciiz "== Class B ==\n"
mTot:   .asciiz "Total: "
mPass:  .asciiz "Passed: "
mSpr:   .asciiz "Spread: "
nl:     .asciiz "\n"
.text
.globl main
main:
    li   $v0, 4
    la   $a0, hdrA
    syscall
    la   $a0, classA        # report(classA, 10, 67)
    addi $a1, $zero, 10
    addi $a2, $zero, 67     # pass mark
    jal  report
    li   $v0, 4
    la   $a0, hdrB
    syscall
    la   $a0, classB        # report(classB, 8, 67)
    addi $a1, $zero, 8
    addi $a2, $zero, 67
    jal  report
    li   $v0, 10
    syscall

# Step 3.1: Keep the class arguments across the calls in report.
# report(addr = $a0, n = $a1, mark = $a2): prints total, passes and spread
report:
    addi $sp, $sp, -16      # frame: $ra, $s0, $s1, $s2
    sw   $ra, 12($sp)
    sw   $s0, 8($sp)
    sw   $s1, 4($sp)
    sw   $s2, 0($sp)
    add  $s0, $a0, $zero    # $s0 = addr
    add  $s1, $a1, $zero    # $s1 = n
    add  $s2, $a2, $zero    # $s2 = mark
    jal  sum_array          # $v0 = total ($a0 and $a1 still hold addr, n)
    la   $a0, mTot
    add  $a1, $v0, $zero
    jal  show
    add  $a0, $s0, $zero
    add  $a1, $s1, $zero
    add  $a2, $s2, $zero
    jal  count_pass
    la   $a0, mPass
    add  $a1, $v0, $zero
    jal  show
    add  $a0, $s0, $zero
    add  $a1, $s1, $zero
    jal  spread
    la   $a0, mSpr
    add  $a1, $v0, $zero
    jal  show
    lw   $s2, 0($sp)
    lw   $s1, 4($sp)
    lw   $s0, 8($sp)
    lw   $ra, 12($sp)
    addi $sp, $sp, 16
    jr   $ra

# Step 3.2: At entry to max_array, both spread and report have active frames.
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

# sum_array returns the total of the array in $v0.
sum_array:
    move  $v0, $zero
    move  $t0, $a0
    move  $t1, $a1
sum_loop:
    beq   $t1, $zero, sum_done
    lw    $t2, 0($t0)
    addu  $v0, $v0, $t2
    addiu $t0, $t0, 4
    addiu $t1, $t1, -1
    j     sum_loop
sum_done:
    jr    $ra

# Arguments: $a0 array address, $a1 element count, $a2 passing mark.
# Returns $v0 = number of grades at or above the mark. Clobbers $t0-$t3.
count_pass:
    move  $v0, $zero
    move  $t0, $a0
    move  $t1, $a1
count_loop:
    beq   $t1, $zero, count_done
    lw    $t2, 0($t0)
    slt   $t3, $t2, $a2
    bne   $t3, $zero, count_next
    addiu $v0, $v0, 1
count_next:
    addiu $t0, $t0, 4
    addiu $t1, $t1, -1
    j     count_loop
count_done:
    jr    $ra
