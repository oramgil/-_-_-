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
    li s0, LEDR
    li s1, SW
    li s2, KEY
    li s3, 1
    li s4, 1
    li t0, 15
    sw t0, 12(s2)
SCAN:
    sw s3, 0(s0)
    lw t0, 0(s1)
    andi t0, t0, 7
    addi t0, t0, 1
    li a0, 1250000
    mul a0, a0, t0
    jal ra, WAIT_TICKS
    lw t0, 12(s2)
    sw t0, 12(s2)
    andi t1, t0, 2
    bne t1, zero, RESET_SCAN
    andi t0, t0, 1
    beq t0, zero, CHECK_EDGE
    xori s4, s4, 1
CHECK_EDGE:
    li t0, 512
    beq s3, t0, GO_RIGHT
    li t0, 1
    beq s3, t0, GO_LEFT
    beq s4, zero, SHIFT_RIGHT
SHIFT_LEFT:
    slli s3, s3, 1
    jal zero, SCAN
SHIFT_RIGHT:
    srli s3, s3, 1
    jal zero, SCAN
GO_RIGHT:
    li s4, 0
    jal zero, SHIFT_RIGHT
GO_LEFT:
    li s4, 1
    jal zero, SHIFT_LEFT
RESET_SCAN:
    li s3, 1
    li s4, 1
    jal zero, SCAN
WAIT_TICKS:
    li t0, MTIME
    lw t1, 0(t0)
WAIT_LOOP:
    lw t2, 0(t0)
    sub t2, t2, t1
    bltu t2, a0, WAIT_LOOP
    jalr zero, 0(ra)
