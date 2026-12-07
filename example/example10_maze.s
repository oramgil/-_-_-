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
    li s1, SW
    li s2, LEDR
    li s3, MAZE_MAP
    li t0, 15
    sw t0, 12(s0)
MAZE_RESET:
    sw zero, 0(s2)
    li s4, 1
    li s5, 1
    li s6, 0
    li s7, 0
    li s8, 20
    li s9, 15
MAP_ROW:
    li s6, 0
MAP_COL:
    mul t0, s7, s8
    add t0, t0, s6
    add t0, t0, s3
    lbu t0, 0(t0)
    li a2, 0
    beq t0, zero, MAP_TILE
    li a2, 0x001f
    li t1, 1
    beq t0, t1, MAP_TILE
    li a2, 0x07e0
MAP_TILE:
    addi a0, s6, 0
    addi a1, s7, 0
    jal ra, DRAW_TILE
    addi s6, s6, 1
    blt s6, s8, MAP_COL
    addi s7, s7, 1
    blt s7, s9, MAP_ROW
    jal zero, SHOW_PLAYER
MAZE_IDLE:
    lw t0, 12(s0)
    sw t0, 12(s0)
    andi t1, t0, 2
    bne t1, zero, MAZE_RESET
    andi t0, t0, 1
    beq t0, zero, MAZE_IDLE
    addi s6, s4, 0
    addi s7, s5, 0
    lw t0, 0(s1)
    andi t0, t0, 3
    beq t0, zero, MOVE_RIGHT
    li t1, 1
    beq t0, t1, MOVE_DOWN
    li t1, 2
    beq t0, t1, MOVE_LEFT
    addi s7, s7, -1
    jal zero, CHECK_CELL
MOVE_RIGHT:
    addi s6, s6, 1
    jal zero, CHECK_CELL
MOVE_DOWN:
    addi s7, s7, 1
    jal zero, CHECK_CELL
MOVE_LEFT:
    addi s6, s6, -1
CHECK_CELL:
    mul t0, s7, s8
    add t0, t0, s6
    add t0, t0, s3
    lbu s10, 0(t0)
    li t1, 1
    beq s10, t1, MAZE_IDLE
    addi a0, s4, 0
    addi a1, s5, 0
    li a2, 0
    jal ra, DRAW_TILE
    addi s4, s6, 0
    addi s5, s7, 0
    li t0, 2
    beq s10, t0, MAZE_WIN
SHOW_PLAYER:
    addi a0, s4, 0
    addi a1, s5, 0
    li a2, 0xffe0
    jal ra, DRAW_TILE
    jal zero, MAZE_IDLE
MAZE_WIN:
    addi a0, s4, 0
    addi a1, s5, 0
    li a2, 0xffff
    jal ra, DRAW_TILE
    li t0, 1023
    sw t0, 0(s2)
WIN_WAIT:
    lw t0, 12(s0)
    andi t0, t0, 2
    beq t0, zero, WIN_WAIT
    sw t0, 12(s0)
    jal zero, MAZE_RESET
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

.data
MAZE_MAP: .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
.byte 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1
.byte 1, 1, 1, 0, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 1
.byte 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 1
.byte 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1
.byte 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1
.byte 1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1
.byte 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1
.byte 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1
.byte 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1
.byte 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 1
.byte 1, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1
.byte 1, 0, 1, 0, 1, 1, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 0, 1, 1
.byte 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, 1, 1
.byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
