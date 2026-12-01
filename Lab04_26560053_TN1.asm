# Full name: Phạm Nguyễn Minh Tâm
# Student ID: 26560053
# Course: CSBU102 - Computer System
# Lab: LAB 04
# Experiment: 1 - The lost return address
# Purpose: Convert a quiz score from a scale of 25 to a scale of 100.
#
# Register Plan
# $a0: input to times4 or twice, and the print argument.
# $v0: procedure result or syscall service number.
# $s0: score kept in main while the message prints.
# $zero: supplies zero for loading and copying values.
# $sp: stack pointer. $ra: return address.
#
# Stack Frame Layout
# times4 (4 bytes): 0($sp) holds the saved $ra.
# main and twice use no frame.

.data
msg:    .asciiz "Score out of 100: "
.text
.globl main
main:
    addi $a0, $zero, 18     # quiz score out of 25
    jal  times4             # $v0 = times4(18)
    add  $s0, $v0, $zero    # keep the result
    li   $v0, 4
    la   $a0, msg
    syscall
    li   $v0, 1
    add  $a0, $s0, $zero
    syscall
    li   $v0, 10
    syscall

# Step 1.1: Each nested jal overwrote the return address to main.
# The second jal left $ra pointing at the old jr, so it looped there.
# Step 1.2: Save and restore the return address in times4.
times4:
    addi $sp, $sp, -4
    sw   $ra, 0($sp)
    jal  twice
    add  $a0, $v0, $zero
    jal  twice
    lw   $ra, 0($sp)
    addi $sp, $sp, 4
    jr   $ra

# twice(x): returns x + x in $v0 (a leaf procedure)
twice:
    add  $v0, $a0, $a0
    jr   $ra
