.equ LEDR_BASE, 0xff200000
.equ HEX3_HEX0_BASE, 0xff200020
.equ HEX5_HEX4_BASE, 0xff200030
.equ KEY_BASE, 0xff200050
.equ JTAG_UART_BASE, 0xff201000
.equ MTIME_BASE, 0xff202100
.equ STACK_TOP, 0x04000000
.equ TICKS_PER_MS, 50000
.equ LEDR9, 0x200
.equ SEG_DASH4, 0x40404040
.equ SEG_FAIL, 0x71770638

.text
_start:
    li sp, STACK_TOP
    li t0, HEX5_HEX4_BASE
    sw zero, 0(t0)
    li t0, HEX3_HEX0_BASE
    li t1, SEG_DASH4
    sw t1, 0(t0)
    li a0, STR_BANNER
    jal ra, PUT_STR

ROUND:
    li t0, LEDR_BASE
    sw zero, 0(t0)
    li t0, KEY_BASE
    li t1, 0xf
    sw t1, 12(t0)
    li a0, STR_PRESS
    jal ra, PUT_STR
WAIT_START:
    jal ra, KEY0_RELEASED
    beq a0, zero, WAIT_START

    li t0, MTIME_BASE
    lw t1, 0(t0)
    li t2, 3000
    remu t1, t1, t2
    addi t1, t1, 1000
    li t2, TICKS_PER_MS
    mul s1, t1, t2
    lw s0, 0(t0)
    li t0, HEX3_HEX0_BASE
    sw zero, 0(t0)
    li a0, STR_WAIT
    jal ra, PUT_STR
WAIT_DELAY:
    li t0, MTIME_BASE
    lw t1, 0(t0)
    sub t1, t1, s0
    bgeu t1, s1, LED_ON
    jal ra, KEY0_RELEASED
    bne a0, zero, FAIL
    jal zero, WAIT_DELAY

LED_ON:
    li t0, LEDR_BASE
    li t1, LEDR9
    sw t1, 0(t0)
    li t0, MTIME_BASE
    lw s0, 0(t0)
WAIT_REACT:
    jal ra, KEY0_RELEASED
    beq a0, zero, WAIT_REACT
    li t0, MTIME_BASE
    lw t1, 0(t0)
    sub t1, t1, s0
    li t2, TICKS_PER_MS
    divu s0, t1, t2
    li t0, LEDR_BASE
    sw zero, 0(t0)

    addi a0, s0, 0
    jal ra, HEX_SHOW_DEC
    li a0, STR_RESULT
    jal ra, PUT_STR
    addi a0, s0, 0
    jal ra, PUT_DEC
    li a0, STR_MS
    jal ra, PUT_STR
    jal zero, ROUND

FAIL:
    li t0, HEX3_HEX0_BASE
    li t1, SEG_FAIL
    sw t1, 0(t0)
    li a0, STR_FAIL
    jal ra, PUT_STR
    jal zero, ROUND

KEY0_RELEASED:
    li t0, KEY_BASE
    lw t1, 12(t0)
    andi a0, t1, 1
    beq a0, zero, KR_DONE
    li t1, 1
    sw t1, 12(t0)
KR_DONE:
    jalr zero, 0(ra)

HEX_SHOW_DEC:
    li t0, 9999
    bgeu t0, a0, HSD_OK
    addi a0, t0, 0
HSD_OK:
    li t5, SEG7
    li t1, 10
    remu t2, a0, t1
    divu a0, a0, t1
    add t2, t2, t5
    lbu t6, 0(t2)
    remu t2, a0, t1
    divu a0, a0, t1
    add t2, t2, t5
    lbu t2, 0(t2)
    slli t2, t2, 8
    or t6, t6, t2
    remu t2, a0, t1
    divu a0, a0, t1
    add t2, t2, t5
    lbu t2, 0(t2)
    slli t2, t2, 16
    or t6, t6, t2
    add t2, a0, t5
    lbu t2, 0(t2)
    slli t2, t2, 24
    or t6, t6, t2
    li t0, HEX3_HEX0_BASE
    sw t6, 0(t0)
    jalr zero, 0(ra)

PUT_JTAG:
    li t0, JTAG_UART_BASE
PJ_WAIT:
    lw t1, 4(t0)
    srli t1, t1, 16
    beq t1, zero, PJ_WAIT
    sw a0, 0(t0)
    jalr zero, 0(ra)

PUT_STR:
    addi sp, sp, -16
    sw ra, 4(sp)
    addi t2, a0, 0
PS_LOOP:
    lbu a0, 0(t2)
    beq a0, zero, PS_DONE
    jal ra, PUT_JTAG
    addi t2, t2, 1
    jal zero, PS_LOOP
PS_DONE:
    lw ra, 4(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

PUT_DEC:
    addi sp, sp, -32
    sw ra, 28(sp)
    addi t3, a0, 0
    li t4, 0
    li t5, 10
PD_CONV:
    remu t6, t3, t5
    addi t6, t6, 48
    add t2, sp, t4
    sb t6, 0(t2)
    addi t4, t4, 1
    divu t3, t3, t5
    bne t3, zero, PD_CONV
PD_OUT:
    addi t4, t4, -1
    add t2, sp, t4
    lbu a0, 0(t2)
    jal ra, PUT_JTAG
    bne t4, zero, PD_OUT
    lw ra, 28(sp)
    addi sp, sp, 32
    jalr zero, 0(ra)

.data
SEG7: .byte 0x3f, 0x06, 0x5b, 0x4f, 0x66, 0x6d, 0x7d, 0x07, 0x7f, 0x6f
STR_BANNER: .byte 0x0a, 0x3d, 0x3d, 0x3d, 0x20, 0x52, 0x65, 0x61, 0x63, 0x74, 0x69, 0x6f, 0x6e, 0x20, 0x74, 0x69, 0x6d, 0x65, 0x20, 0x74, 0x65, 0x73, 0x74, 0x65, 0x72, 0x20, 0x3d, 0x3d, 0x3d, 0x0a, 0x00
STR_PRESS: .byte 0x50, 0x72, 0x65, 0x73, 0x73, 0x20, 0x4b, 0x45, 0x59, 0x30, 0x20, 0x74, 0x6f, 0x20, 0x73, 0x74, 0x61, 0x72, 0x74, 0x2e, 0x0a, 0x00
STR_WAIT: .byte 0x57, 0x61, 0x69, 0x74, 0x20, 0x66, 0x6f, 0x72, 0x20, 0x4c, 0x45, 0x44, 0x52, 0x39, 0x2e, 0x2e, 0x2e, 0x0a, 0x00
STR_RESULT: .byte 0x52, 0x65, 0x61, 0x63, 0x74, 0x69, 0x6f, 0x6e, 0x20, 0x74, 0x69, 0x6d, 0x65, 0x3a, 0x20, 0x00
STR_MS: .byte 0x20, 0x6d, 0x73, 0x0a, 0x00
STR_FAIL: .byte 0x46, 0x41, 0x49, 0x4c, 0x3a, 0x20, 0x74, 0x6f, 0x6f, 0x20, 0x65, 0x61, 0x72, 0x6c, 0x79, 0x21, 0x0a, 0x00
