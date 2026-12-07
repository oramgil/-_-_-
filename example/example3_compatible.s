.equ PIXEL_BUF_CTRL_BASE, 0xff203020
.equ CHAR_BUF_BASE, 0x09000000
.equ SDRAM_BACKBUF, 0x03f00000
.equ SW_BASE, 0xff200040
.equ KEY_BASE, 0xff200050
.equ STACK_TOP, 0x04000000
.equ SCREEN_W, 160
.equ SCREEN_H, 120
.equ BALL, 8
.equ MAX_X, 152
.equ MAX_Y, 112

.text
_start:
    li sp, STACK_TOP
    li s0, PIXEL_BUF_CTRL_BASE
    li s9, SW_BASE
    li s10, KEY_BASE
    li s1, 40
    li s2, 30
    li s3, 1
    li s4, 1
    li s5, 0
    li s6, 0
    li s7, 0

    li t0, SDRAM_BACKBUF
    sw t0, 4(s0)
    lw t0, 4(s0)
    li t1, PIXBUF
    sw t0, 0(t1)
    jal ra, CLEAR_SCREEN
    jal ra, WAIT_VSYNC
    lw t0, 4(s0)
    li t1, PIXBUF
    sw t0, 0(t1)
    jal ra, CLEAR_SCREEN

    li t0, OLDX
    sw s1, 0(t0)
    sw s1, 4(t0)
    li t0, OLDY
    sw s2, 0(t0)
    sw s2, 4(t0)

    li a0, 1
    li a1, 1
    li a2, STR_BOUNCE
    jal ra, WRITE_TEXT
    li a0, 1
    li a1, 2
    li a2, STR_SPEED
    jal ra, WRITE_TEXT
    li a0, 1
    li a1, 3
    li a2, STR_HELP
    jal ra, WRITE_TEXT
    li t0, 0xf
    sw t0, 12(s10)

MAIN_LOOP:

    lw s8, 0(s9)
    andi s8, s8, 0x7
    addi s8, s8, 1
    lw t0, 12(s10)
    beq t0, zero, MOVE
    sw t0, 12(s10)
    andi t1, t0, 0x1
    beq t1, zero, CHK_KEY1
    addi s7, s7, 1
    li t1, 6
    bltu s7, t1, CHK_KEY1
    li s7, 0
CHK_KEY1:
    andi t1, t0, 0x2
    beq t1, zero, MOVE
    li s6, 0

MOVE:
    mul t0, s3, s8
    add s1, s1, t0
    mul t0, s4, s8
    add s2, s2, t0
    blt zero, s1, X_MAX
    li s1, 0
    li s3, 1
    addi s6, s6, 1
X_MAX: li t0, MAX_X
    blt s1, t0, Y_MIN
    addi s1, t0, 0
    li s3, -1
    addi s6, s6, 1
Y_MIN: blt zero, s2, Y_MAX
    li s2, 0
    li s4, 1
    addi s6, s6, 1
Y_MAX: li t0, MAX_Y
    blt s2, t0, DRAW
    addi s2, t0, 0
    li s4, -1
    addi s6, s6, 1

DRAW:
    slli t0, s5, 2
    li t1, OLDX
    add t1, t1, t0
    lw a0, 0(t1)
    li t2, OLDY
    add t2, t2, t0
    lw a1, 0(t2)
    li a2, 0
    jal ra, DRAW_BOX
    addi a0, s1, 0
    addi a1, s2, 0
    li t0, COLORS
    slli t1, s7, 1
    add t0, t0, t1
    lhu a2, 0(t0)
    jal ra, DRAW_BOX
    slli t0, s5, 2
    li t1, OLDX
    add t1, t1, t0
    sw s1, 0(t1)
    li t1, OLDY
    add t1, t1, t0
    sw s2, 0(t1)

    li a0, 9
    li a1, 1
    addi a2, s6, 0
    li a3, 4
    jal ra, WRITE_DEC
    li a0, 9
    li a1, 2
    addi a2, s8, 0
    li a3, 1
    jal ra, WRITE_DEC

    jal ra, WAIT_VSYNC
    lw t0, 4(s0)
    li t1, PIXBUF
    sw t0, 0(t1)
    xori s5, s5, 1
    jal zero, MAIN_LOOP

DRAW_BOX:
    li t0, PIXBUF
    lw t0, 0(t0)
    slli t1, a1, 9
    add t0, t0, t1
    slli t1, a0, 1
    add t0, t0, t1
    li t2, BALL
DB_ROW:
    li t3, BALL
    addi t4, t0, 0
DB_COL:
    sh a2, 0(t4)
    addi t4, t4, 2
    addi t3, t3, -1
    bne t3, zero, DB_COL
    addi t0, t0, 512
    addi t2, t2, -1
    bne t2, zero, DB_ROW
    jalr zero, 0(ra)

CLEAR_SCREEN:
    li t0, PIXBUF
    lw t0, 0(t0)
    li t1, 15360
CS_LOOP:
    sw zero, 0(t0)
    addi t0, t0, 4
    addi t1, t1, -1
    bne t1, zero, CS_LOOP
    jalr zero, 0(ra)

WRITE_TEXT:
    li t0, CHAR_BUF_BASE
    slli t1, a1, 7
    add t0, t0, t1
    add t0, t0, a0
WT_LOOP:
    lbu t1, 0(a2)
    beq t1, zero, WT_DONE
    sb t1, 0(t0)
    addi t0, t0, 1
    addi a2, a2, 1
    jal zero, WT_LOOP
WT_DONE:
    jalr zero, 0(ra)

WRITE_DEC:
    li t0, CHAR_BUF_BASE
    slli t1, a1, 7
    add t0, t0, t1
    add t0, t0, a0
    add t0, t0, a3
    addi t0, t0, -1
    li t3, 10
WD_LOOP:
    remu t1, a2, t3
    addi t1, t1, 48
    sb t1, 0(t0)
    divu a2, a2, t3
    addi t0, t0, -1
    addi a3, a3, -1
    bne a3, zero, WD_LOOP
    jalr zero, 0(ra)

WAIT_VSYNC:
    li t0, PIXEL_BUF_CTRL_BASE
    li t1, 1
    sw t1, 0(t0)
WV_LOOP:
    lw t1, 12(t0)
    andi t1, t1, 1
    bne t1, zero, WV_LOOP
    jalr zero, 0(ra)

.data
PIXBUF: .word 0
OLDX: .word 40, 40
OLDY: .word 30, 30
COLORS: .half 0xf800, 0x07e0, 0x001f, 0xffe0, 0xf81f, 0xffff
STR_BOUNCE: .byte 0x42, 0x4f, 0x55, 0x4e, 0x43, 0x45, 0x3a, 0x00
STR_SPEED: .byte 0x53, 0x50, 0x45, 0x45, 0x44, 0x20, 0x3a, 0x00
STR_HELP: .byte 0x4b, 0x45, 0x59, 0x30, 0x20, 0x63, 0x6f, 0x6c, 0x6f, 0x72, 0x20, 0x20, 0x4b, 0x45, 0x59, 0x31, 0x20, 0x72, 0x65, 0x73, 0x65, 0x74, 0x20, 0x20, 0x53, 0x57, 0x32, 0x2d, 0x30, 0x20, 0x73, 0x70, 0x65, 0x65, 0x64, 0x00
