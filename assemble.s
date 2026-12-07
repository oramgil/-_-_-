.equ LEDR, 0xff200000
.equ SW, 0xff200040
.equ KEY, 0xff200050
.equ HEX, 0xff200020
.equ HEXHI, 0xff200030
.equ MTIME, 0xff202100
.equ PIXEL, 0x08000000
.equ STACK_TOP, 0x04000000

.text
_start:
    li sp, STACK_TOP
    li s0, KEY
    li s1, HEX
    li s2, LEDR
    li s3, MTIME
    li t0, HEXHI
    sw zero, 0(t0)
    li t0, 15
    sw t0, 12(s0)
    lw s4, 0(s3)
    ori s4, s4, 1
    jal zero, RESET_DICE
DICE_IDLE:
    lw t0, 12(s0)
    sw t0, 12(s0)
    andi t1, t0, 2
    bne t1, zero, RESET_DICE
    andi t0, t0, 1
    beq t0, zero, DICE_IDLE
    lw t0, 0(s3)
    xor s4, s4, t0
    ori s4, s4, 1
    li s5, 8
ROLL:
    addi a1, s4, 0
    jal ra, RANDOM_DIE
    addi s6, a0, 0
    addi s4, a1, 0
    addi a1, s4, 0
    jal ra, RANDOM_DIE
    addi s7, a0, 0
    addi s4, a1, 0
    jal ra, SHOW_DICE
    li a0, 3000000
    jal ra, WAIT_TICKS
    addi s5, s5, -1
    bne s5, zero, ROLL
    jal zero, DICE_IDLE
RESET_DICE:
    li s6, 1
    li s7, 1
    jal ra, SHOW_DICE
    jal zero, DICE_IDLE
RANDOM_DIE:
    slli t0, a1, 13
    xor a1, a1, t0
    srli t0, a1, 17
    xor a1, a1, t0
    slli t0, a1, 5
    xor a1, a1, t0
    li t0, 6
    remu a0, a1, t0
    addi a0, a0, 1
    jalr zero, 0(ra)
SHOW_DICE:
    li t0, SEG7
    add t1, t0, s6
    lbu t1, 0(t1)
    slli t1, t1, 8
    add t2, t0, s7
    lbu t2, 0(t2)
    or t1, t1, t2
    sw t1, 0(s1)
    add t0, s6, s7
    sw t0, 0(s2)
    jalr zero, 0(ra)
WAIT_TICKS:
    li t0, MTIME
    lw t1, 0(t0)
WAIT_LOOP:
    lw t2, 0(t0)
    sub t2, t2, t1
    bltu t2, a0, WAIT_LOOP
    jalr zero, 0(ra)

.data
SEG7: .byte 0x3f, 0x06, 0x5b, 0x4f, 0x66, 0x6d, 0x7d, 0x07, 0x7f, 0x6f, 0x77, 0x7c, 0x39, 0x5e, 0x79, 0x71
