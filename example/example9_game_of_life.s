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
    li s2, SW
    li s3, KEY
    li t0, 15
    sw t0, 12(s3)
LIFE_RESET:
    li s0, GRID_A
    li s1, GRID_B
    li t0, SEED
    li t1, 0
    li t2, 300
COPY_SEED:
    add t3, t0, t1
    lbu t4, 0(t3)
    add t3, s0, t1
    sb t4, 0(t3)
    add t3, s1, t1
    sb zero, 0(t3)
    addi t1, t1, 1
    blt t1, t2, COPY_SEED
LIFE_DRAW:
    li s4, 0
    li s5, 0
    li s6, 20
    li s7, 15
LIFE_ROW:
    li s4, 0
LIFE_COL:
    mul t0, s5, s6
    add t0, t0, s4
    add t0, t0, s0
    lbu t0, 0(t0)
    li a2, 0
    beq t0, zero, LIFE_TILE
    li a2, 0x07e0
LIFE_TILE:
    addi a0, s4, 0
    addi a1, s5, 0
    jal ra, DRAW_TILE
    addi s4, s4, 1
    blt s4, s6, LIFE_COL
    addi s5, s5, 1
    blt s5, s7, LIFE_ROW
LIFE_WAIT:
    li a0, 10000000
    jal ra, WAIT_TICKS
    lw t0, 12(s3)
    andi t0, t0, 1
    beq t0, zero, LIFE_PAUSE
    sw t0, 12(s3)
    jal zero, LIFE_RESET
LIFE_PAUSE:
    lw t0, 0(s2)
    andi t0, t0, 1
    bne t0, zero, LIFE_WAIT
    li s5, 1
    li s7, 14
    li s8, 19
GEN_ROW:
    li s4, 1
GEN_COL:
    mul t0, s5, s6
    add t0, t0, s4
    add t1, t0, s0
    add t2, t0, s1
    lbu t3, -21(t1)
    lbu t4, -20(t1)
    add t3, t3, t4
    lbu t4, -19(t1)
    add t3, t3, t4
    lbu t4, -1(t1)
    add t3, t3, t4
    lbu t4, 1(t1)
    add t3, t3, t4
    lbu t4, 19(t1)
    add t3, t3, t4
    lbu t4, 20(t1)
    add t3, t3, t4
    lbu t4, 21(t1)
    add t3, t3, t4
    li t4, 3
    beq t3, t4, BORN
    li t4, 2
    bne t3, t4, DEAD_CELL
    lbu t4, 0(t1)
    sb t4, 0(t2)
    jal zero, GEN_NEXT
BORN:
    li t4, 1
    sb t4, 0(t2)
    jal zero, GEN_NEXT
DEAD_CELL:
    sb zero, 0(t2)
GEN_NEXT:
    addi s4, s4, 1
    blt s4, s8, GEN_COL
    addi s5, s5, 1
    blt s5, s7, GEN_ROW
    addi t0, s0, 0
    addi s0, s1, 0
    addi s1, t0, 0
    jal zero, LIFE_DRAW
DRAW_TILE:
    li t0, PIXEL
    slli t1, a1, 12
    add t0, t0, t1
    slli t1, a0, 4
    add t0, t0, t1
    li t2, 8
TILE_ROW:
    addi t3, t0, 0
    li t4, 8
TILE_COL:
    sh a2, 0(t3)
    addi t3, t3, 2
    addi t4, t4, -1
    bne t4, zero, TILE_COL
    addi t0, t0, 512
    addi t2, t2, -1
    bne t2, zero, TILE_ROW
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
GRID_A: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
GRID_B: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
SEED: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
.byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
