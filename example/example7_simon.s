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
    li s1, LEDR
    li s2, HEX
    li s3, SEQUENCE
    li s4, MTIME
    li t0, HEXHI
    sw zero, 0(t0)
NEW_GAME:
    sw zero, 0(s1)
    li t0, 0x40404040
    sw t0, 0(s2)
    li t0, 15
    sw t0, 12(s0)
    jal ra, READ_KEY
    lw s5, 0(s4)
    ori s5, s5, 1
    li s6, 1
LEVEL:
    slli t0, s5, 13
    xor s5, s5, t0
    srli t0, s5, 17
    xor s5, s5, t0
    slli t0, s5, 5
    xor s5, s5, t0
    andi t0, s5, 3
    li t1, 1
    sll t1, t1, t0
    addi t0, s6, -1
    add t0, s3, t0
    sb t1, 0(t0)
    li t0, SEG7
    andi t1, s6, 15
    add t0, t0, t1
    lbu t0, 0(t0)
    sw t0, 0(s2)
    li a0, 25000000
    jal ra, WAIT_TICKS
    li s7, 0
SHOW_SEQ:
    add t0, s3, s7
    lbu t0, 0(t0)
    sw t0, 0(s1)
    li a0, 20000000
    jal ra, WAIT_TICKS
    sw zero, 0(s1)
    li a0, 10000000
    jal ra, WAIT_TICKS
    addi s7, s7, 1
    bltu s7, s6, SHOW_SEQ
    li t0, 15
    sw t0, 12(s0)
    li s7, 0
INPUT_SEQ:
    jal ra, READ_KEY
    add t0, s3, s7
    lbu t0, 0(t0)
    bne a0, t0, LOSE
    sw a0, 0(s1)
    li a0, 5000000
    jal ra, WAIT_TICKS
    sw zero, 0(s1)
    addi s7, s7, 1
    bltu s7, s6, INPUT_SEQ
    li t0, 15
    beq s6, t0, WIN
    addi s6, s6, 1
    jal zero, LEVEL
LOSE:
    li t0, 0x71770638
    sw t0, 0(s2)
    li t0, 512
    sw t0, 0(s1)
    jal zero, GAME_END
WIN:
    li t0, 0x73776d6d
    sw t0, 0(s2)
    li t0, 1023
    sw t0, 0(s1)
GAME_END:
    li a0, 75000000
    jal ra, WAIT_TICKS
    jal zero, NEW_GAME
READ_KEY:
    lw a0, 12(s0)
    andi a0, a0, 15
    beq a0, zero, READ_KEY
    sw a0, 12(s0)
    addi t0, a0, -1
    and t0, t0, a0
    bne t0, zero, READ_KEY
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
SEQUENCE: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
