.equ LEDR_BASE, 0xff200000
.equ HEX3_HEX0_BASE, 0xff200020
.equ HEX5_HEX4_BASE, 0xff200030
.equ KEY_BASE, 0xff200050
.equ TIMER_BASE, 0xff202000
.equ STACK_TOP, 0x04000000
.equ TIMER_PERIOD, 500000
.equ IRQ_TIMER, 16
.equ IRQ_KEY, 18

.text
_start:
    li sp, STACK_TOP
    li t0, TIMER_BASE
    li t1, 8
    sw t1, 4(t0)
    sw zero, 0(t0)
    li t1, TIMER_PERIOD
    sw t1, 8(t0)
    srli t1, t1, 16
    sw t1, 12(t0)
    li t1, 6
    sw t1, 4(t0)
    li t0, KEY_BASE
    sw zero, 8(t0)
    li t1, 15
    sw t1, 12(t0)
    jal ra, UPDATE_DISPLAY
IDLE:
    li t0, TIMER_BASE
    lw t1, 0(t0)
    andi t1, t1, 1
    beq t1, zero, POLL_KEY
    jal ra, TIMER_ISR
POLL_KEY:
    li t0, KEY_BASE
    lw t1, 12(t0)
    andi t1, t1, 3
    beq t1, zero, IDLE
    jal ra, KEY_ISR
    jal zero, IDLE

TIMER_ISR:
    addi sp, sp, -16
    sw ra, 0(sp)
    li t0, TIMER_BASE
    sw zero, 0(t0)

    li t0, RUNNING
    lw t1, 0(t0)
    beq t1, zero, TIMER_DONE

    li t0, CENTIS
    lw t1, 0(t0)
    addi t1, t1, 1
    li t2, 100
    bne t1, t2, TIMER_STORE_CS
    sw zero, 0(t0)
    li t0, SECONDS
    lw t1, 0(t0)
    addi t1, t1, 1
    li t2, 60
    bne t1, t2, TIMER_STORE_SEC
    sw zero, 0(t0)
    li t0, MINUTES
    lw t1, 0(t0)
    addi t1, t1, 1
    li t2, 100
    bne t1, t2, TIMER_STORE_MIN
    li t1, 0
TIMER_STORE_MIN:
    sw t1, 0(t0)
    jal zero, TIMER_SHOW
TIMER_STORE_SEC:
    sw t1, 0(t0)
    jal zero, TIMER_SHOW
TIMER_STORE_CS:
    sw t1, 0(t0)
TIMER_SHOW:
    jal ra, UPDATE_DISPLAY
TIMER_DONE:
    lw ra, 0(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

KEY_ISR:
    addi sp, sp, -16
    sw ra, 0(sp)
    li t0, KEY_BASE
    lw t1, 12(t0)
    sw t1, 12(t0)

    andi t2, t1, 0x2
    beq t2, zero, KEY_CHECK0
    li t0, RUNNING
    sw zero, 0(t0)
    li t0, CENTIS
    sw zero, 0(t0)
    li t0, SECONDS
    sw zero, 0(t0)
    li t0, MINUTES
    sw zero, 0(t0)
    jal zero, KEY_SHOW
KEY_CHECK0:
    andi t2, t1, 0x1
    beq t2, zero, KEY_SHOW
    li t0, RUNNING
    lw t1, 0(t0)
    xori t1, t1, 1
    sw t1, 0(t0)
KEY_SHOW:
    jal ra, UPDATE_DISPLAY
    lw ra, 0(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

UPDATE_DISPLAY:
    addi sp, sp, -16
    sw ra, 0(sp)
    li t0, SECONDS
    lw a0, 0(t0)
    jal ra, TWO_DIGITS
    slli a2, a0, 16
    li t0, CENTIS
    lw a0, 0(t0)
    jal ra, TWO_DIGITS
    or a2, a2, a0
    li t0, HEX3_HEX0_BASE
    sw a2, 0(t0)
    li t0, MINUTES
    lw a0, 0(t0)
    jal ra, TWO_DIGITS
    li t0, HEX5_HEX4_BASE
    sw a0, 0(t0)
    li t0, RUNNING
    lw a1, 0(t0)
    li t0, LEDR_BASE
    sw a1, 0(t0)
    lw ra, 0(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

TWO_DIGITS:
    li t1, 10
    divu t2, a0, t1
    remu t3, a0, t1
    li t1, SEG7
    add t2, t2, t1
    lbu t2, 0(t2)
    add t3, t3, t1
    lbu t3, 0(t3)
    slli a0, t2, 8
    or a0, a0, t3
    jalr zero, 0(ra)

.data
RUNNING: .word 0
CENTIS: .word 0
SECONDS: .word 0
MINUTES: .word 0
SEG7: .byte 0x3f, 0x06, 0x5b, 0x4f, 0x66, 0x6d, 0x7d, 0x07, 0x7f, 0x6f
