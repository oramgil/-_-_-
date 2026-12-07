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
    li s0, PIXEL
    li s1, 0
    li s2, 0
    li s3, -2048
    li s4, -1120
    li s5, 19
    li s6, 48
    li s7, 4194304
    li s8, 160
    li s9, 120
    li s10, KEY
    li t0, 15
    sw t0, 12(s10)
    li s11, 0
RENDER:
    li s1, 0
ROW:
    li s2, 0
    mul a1, s1, s5
    add a1, a1, s4
    slli a2, s1, 9
    add a2, s0, a2
COLUMN:
    mul a0, s2, s5
    add a0, a0, s3
    li t0, 0
    li t1, 0
    li t2, 0
ITERATE:
    mul t3, t0, t0
    mul t4, t1, t1
    add t5, t3, t4
    bge t5, s7, ESCAPE
    sub t3, t3, t4
    srai t3, t3, 10
    mul t4, t0, t1
    srai t4, t4, 9
    add t0, t3, a0
    add t1, t4, a1
    addi t2, t2, 1
    blt t2, s6, ITERATE
    mul t3, t0, t0
    mul t4, t1, t1
    add t5, t3, t4
    bge t5, s7, ESCAPE
    li t6, 0
    jal zero, PAINT
ESCAPE:
    beq s11, zero, PALETTE_ONE
    li t6, 1179
    mul t6, t6, t2
    jal zero, PAINT
PALETTE_ONE:
    li t6, 2081
    mul t6, t6, t2
PAINT:
    sh t6, 0(a2)
    addi a2, a2, 2
    addi s2, s2, 1
    blt s2, s8, COLUMN
    addi s1, s1, 1
    blt s1, s9, ROW
FRACTAL_IDLE:
    lw t0, 12(s10)
    andi t0, t0, 1
    beq t0, zero, FRACTAL_IDLE
    sw t0, 12(s10)
    xori s11, s11, 1
    jal zero, RENDER
