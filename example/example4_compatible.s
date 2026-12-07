.equ LEDR_BASE, 0xff200000
.equ HEX3_HEX0_BASE, 0xff200020
.equ HEX5_HEX4_BASE, 0xff200030
.equ SW_BASE, 0xff200040
.equ JTAG_UART_BASE, 0xff201000
.equ TIMER_BASE, 0xff202000
.equ STACK_TOP, 0x04000000
.equ IRQ_TIMER, 16
.equ TICKS_PER_MS, 50000
.equ LINE_MAX, 64

.text
_start:
    li sp, STACK_TOP
    li t0, TIMER_BASE
    li t1, 8
    sw t1, 4(t0)
    sw zero, 0(t0)
    li t0, HEX3_HEX0_BASE
    sw zero, 0(t0)
    li t0, HEX5_HEX4_BASE
    sw zero, 0(t0)
    jal ra, UPDATE_LEDS
    li a0, STR_BANNER
    jal ra, PUT_STR
MAIN_LOOP:
    li a0, STR_PROMPT
    jal ra, PUT_STR
    li a0, LINE
    li a1, LINE_MAX
    jal ra, READ_LINE
    li a0, LINE
    jal ra, EXECUTE
    jal zero, MAIN_LOOP

POLL_TIMER:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw t0, 8(sp)
    sw t1, 4(sp)
    sw t2, 0(sp)
    li t0, TIMER_BASE
    lw t1, 0(t0)
    andi t1, t1, 1
    beq t1, zero, PT_DONE
    sw zero, 0(t0)
    li t0, LED9
    lw t1, 0(t0)
    xori t1, t1, 1
    sw t1, 0(t0)
    jal ra, UPDATE_LEDS
PT_DONE:
    lw t2, 0(sp)
    lw t1, 4(sp)
    lw t0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

EXECUTE:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)
    jal ra, SKIP_SPACES
    addi s0, a0, 0
    addi s1, a0, 0
EX_FIND_END:
    lbu t0, 0(s1)
    beq t0, zero, EX_NO_ARG
    li t1, 32
    beq t0, t1, EX_SPLIT
    addi s1, s1, 1
    jal zero, EX_FIND_END
EX_SPLIT:
    sb zero, 0(s1)
    addi s1, s1, 1
    addi a0, s1, 0
    jal ra, SKIP_SPACES
    addi s1, a0, 0
EX_NO_ARG:
    lbu t0, 0(s0)
    beq t0, zero, EX_DONE

    addi a0, s0, 0
    li a1, CMDS_HELP
    jal ra, STR_EQ
    bne a0, zero, EX_HELP
    addi a0, s0, 0
    li a1, CMDS_LED
    jal ra, STR_EQ
    bne a0, zero, EX_LED
    addi a0, s0, 0
    li a1, CMDS_HEX
    jal ra, STR_EQ
    bne a0, zero, EX_HEX
    addi a0, s0, 0
    li a1, CMDS_SW
    jal ra, STR_EQ
    bne a0, zero, EX_SW
    addi a0, s0, 0
    li a1, CMDS_TIMER
    jal ra, STR_EQ
    bne a0, zero, EX_TIMER
    li a0, STR_UNKNOWN1
    jal ra, PUT_STR
    addi a0, s0, 0
    jal ra, PUT_STR
    li a0, STR_UNKNOWN2
    jal ra, PUT_STR
    jal zero, EX_DONE

EX_HELP:
    li a0, STR_HELP
    jal ra, PUT_STR
    jal zero, EX_DONE

EX_LED:
    addi a0, s1, 0
    jal ra, PARSE_NUMBER
    beq a0, zero, EX_LED_USAGE
    andi s2, a1, 0x1ff
    li t0, LED_VALUE
    sw s2, 0(t0)
    jal ra, UPDATE_LEDS
    li a0, STR_LED_RES
    jal ra, PUT_STR
    addi a0, s2, 0
    jal ra, PUT_HEX
    li a0, STR_NL
    jal ra, PUT_STR
    jal zero, EX_DONE
EX_LED_USAGE:
    li a0, STR_LED_USAGE
    jal ra, PUT_STR
    jal zero, EX_DONE

EX_HEX:
    addi a0, s1, 0
    jal ra, CMD_HEX_DISPLAY
    jal zero, EX_DONE

EX_SW:
    li t0, SW_BASE
    lw s2, 0(t0)
    andi s2, s2, 0x3ff
    li a0, STR_SW_RES
    jal ra, PUT_STR
    addi a0, s2, 0
    jal ra, PUT_HEX
    li a0, STR_PAREN
    jal ra, PUT_STR
    addi a0, s2, 0
    jal ra, PUT_DEC
    li a0, STR_CPAREN
    jal ra, PUT_STR
    jal zero, EX_DONE

EX_TIMER:
    addi a0, s1, 0
    jal ra, PARSE_NUMBER
    beq a0, zero, EX_TIMER_USAGE
    li t0, 60000
    bltu t0, a1, EX_TIMER_USAGE
    addi a0, a1, 0
    jal ra, CMD_TIMER
    jal zero, EX_DONE
EX_TIMER_USAGE:
    li a0, STR_TIMER_USAGE
    jal ra, PUT_STR
EX_DONE:
    lw s2, 0(sp)
    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

CMD_HEX_DISPLAY:
    addi sp, sp, -32
    sw ra, 28(sp)
    sw s0, 24(sp)
    sw s1, 20(sp)
    sw s2, 16(sp)
    sw zero, 0(sp)
    sw zero, 4(sp)
    addi s0, a0, 0
    li s1, 0
CH_COUNT:
    add t0, s0, s1
    lbu a0, 0(t0)
    jal ra, HEX_DIGIT
    blt a0, zero, CH_COUNTED
    addi s1, s1, 1
    jal zero, CH_COUNT
CH_COUNTED:
    beq s1, zero, CH_USAGE
    li t0, 6
    bltu t0, s1, CH_USAGE
    li s2, 0
CH_FILL:
    sub t0, s1, s2
    addi t0, t0, -1
    add t0, s0, t0
    lbu a0, 0(t0)
    jal ra, HEX_DIGIT
    li t0, SEG7
    add t0, t0, a0
    lbu t1, 0(t0)
    add t0, sp, s2
    sb t1, 0(t0)
    addi s2, s2, 1
    bltu s2, s1, CH_FILL
    lw t0, 0(sp)
    li t1, HEX3_HEX0_BASE
    sw t0, 0(t1)
    lhu t0, 4(sp)
    li t1, HEX5_HEX4_BASE
    sw t0, 0(t1)
    jal zero, CH_DONE
CH_USAGE:
    li a0, STR_HEX_USAGE
    jal ra, PUT_STR
CH_DONE:
    lw s2, 16(sp)
    lw s1, 20(sp)
    lw s0, 24(sp)
    lw ra, 28(sp)
    addi sp, sp, 32
    jalr zero, 0(ra)

CMD_TIMER:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    addi s0, a0, 0
    li t0, TIMER_BASE
    li t1, 0x8
    sw t1, 4(t0)
    sw zero, 0(t0)
    bne s0, zero, CT_START
    li a0, STR_TIMER_STOP
    jal ra, PUT_STR
    jal zero, CT_DONE
CT_START:
    li t1, TICKS_PER_MS
    mul t1, s0, t1
    addi t1, t1, -1
    sw t1, 8(t0)
    srli t1, t1, 16
    sw t1, 12(t0)
    li t1, 6
    sw t1, 4(t0)
    li a0, STR_TIMER_RES1
    jal ra, PUT_STR
    addi a0, s0, 0
    jal ra, PUT_DEC
    li a0, STR_TIMER_RES2
    jal ra, PUT_STR
CT_DONE:
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

UPDATE_LEDS:
    li t0, LED9
    lw t1, 0(t0)
    slli t1, t1, 9
    li t0, LED_VALUE
    lw t2, 0(t0)
    andi t2, t2, 0x1ff
    or t1, t1, t2
    li t0, LEDR_BASE
    sw t1, 0(t0)
    jalr zero, 0(ra)

READ_LINE:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)
    addi s0, a0, 0
    addi s1, a1, -1
    li s2, 0
RL_LOOP:
    jal ra, GET_JTAG
    blt a0, zero, RL_LOOP
    li t0, 13
    beq a0, t0, RL_ENTER
    li t0, 10
    beq a0, t0, RL_ENTER
    li t0, 0x08
    beq a0, t0, RL_BS
    li t0, 0x7f
    beq a0, t0, RL_BS
    li t0, 0x20
    bltu a0, t0, RL_LOOP
    li t0, 0x7f
    bgeu a0, t0, RL_LOOP
    bgeu s2, s1, RL_LOOP
    add t0, s0, s2
    sb a0, 0(t0)
    addi s2, s2, 1
    jal ra, PUT_JTAG
    jal zero, RL_LOOP
RL_BS:
    beq s2, zero, RL_LOOP
    addi s2, s2, -1
    li a0, STR_BS
    jal ra, PUT_STR
    jal zero, RL_LOOP
RL_ENTER:
    li a0, STR_NL
    jal ra, PUT_STR
    add t0, s0, s2
    sb zero, 0(t0)
    lw s2, 0(sp)
    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

STR_EQ:
    lbu t0, 0(a0)
    lbu t1, 0(a1)
    li t2, 97
    bltu t0, t2, SE_CMP
    li t2, 122
    bltu t2, t0, SE_CMP
    addi t0, t0, -32
SE_CMP:
    bne t0, t1, SE_NO
    beq t0, zero, SE_YES
    addi a0, a0, 1
    addi a1, a1, 1
    jal zero, STR_EQ
SE_YES: li a0, 1
    jalr zero, 0(ra)
SE_NO: li a0, 0
    jalr zero, 0(ra)

SKIP_SPACES:
    lbu t0, 0(a0)
    li t1, 32
    bne t0, t1, SS_DONE
    addi a0, a0, 1
    jal zero, SKIP_SPACES
SS_DONE:
    jalr zero, 0(ra)

HEX_DIGIT:
    li t0, 48
    bltu a0, t0, HD_NO
    li t0, 57
    bltu t0, a0, HD_AF
    addi a0, a0, -48
    jalr zero, 0(ra)
HD_AF: ori a0, a0, 0x20
    li t0, 97
    bltu a0, t0, HD_NO
    li t0, 102
    bltu t0, a0, HD_NO
    addi a0, a0, -87
    jalr zero, 0(ra)
HD_NO: li a0, -1
    jalr zero, 0(ra)

PARSE_NUMBER:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw s0, 8(sp)
    sw s1, 4(sp)
    sw s2, 0(sp)
    addi s0, a0, 0
    li s1, 0
    li s2, 0
    lbu t0, 0(s0)
    li t1, 48
    bne t0, t1, PN_DEC
    lbu t0, 1(s0)
    ori t0, t0, 0x20
    li t1, 120
    bne t0, t1, PN_DEC
    addi s0, s0, 2
PN_HEX:
    lbu a0, 0(s0)
    jal ra, HEX_DIGIT
    blt a0, zero, PN_END
    slli s1, s1, 4
    add s1, s1, a0
    li s2, 1
    addi s0, s0, 1
    jal zero, PN_HEX
PN_DEC:
    lbu t0, 0(s0)
    li t1, 48
    bltu t0, t1, PN_END
    li t1, 57
    bltu t1, t0, PN_END
    addi t0, t0, -48
    li t1, 10
    mul s1, s1, t1
    add s1, s1, t0
    li s2, 1
    addi s0, s0, 1
    jal zero, PN_DEC
PN_END:
    addi a1, s1, 0
    li a0, 0
    beq s2, zero, PN_RET
    lbu t0, 0(s0)
    beq t0, zero, PN_OK
    li t1, 32
    bne t0, t1, PN_RET
PN_OK: li a0, 1
PN_RET:
    lw s2, 0(sp)
    lw s1, 4(sp)
    lw s0, 8(sp)
    lw ra, 12(sp)
    addi sp, sp, 16
    jalr zero, 0(ra)

PUT_JTAG:
    li t0, JTAG_UART_BASE
PJ_WAIT:
    addi sp, sp, -16
    sw ra, 12(sp)
    jal ra, POLL_TIMER
    lw ra, 12(sp)
    addi sp, sp, 16
    lw t1, 4(t0)
    srli t1, t1, 16
    beq t1, zero, PJ_WAIT
    sw a0, 0(t0)
    jalr zero, 0(ra)

GET_JTAG:
    addi sp, sp, -16
    sw ra, 12(sp)
    jal ra, POLL_TIMER
    lw ra, 12(sp)
    addi sp, sp, 16
    li t0, JTAG_UART_BASE
    lw t1, 0(t0)
    li t0, 0x8000
    and t0, t1, t0
    beq t0, zero, GJ_NONE
    andi a0, t1, 0xff
    jalr zero, 0(ra)
GJ_NONE:
    li a0, -1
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

PUT_HEX:
    addi sp, sp, -32
    sw ra, 28(sp)
    addi t3, a0, 0
    li t4, 0
    li t5, HEXCHARS
PH_CONV:
    andi t6, t3, 0xf
    add t6, t5, t6
    lbu t6, 0(t6)
    add t2, sp, t4
    sb t6, 0(t2)
    addi t4, t4, 1
    srli t3, t3, 4
    bne t3, zero, PH_CONV
    li a0, 48
    jal ra, PUT_JTAG
    li a0, 120
    jal ra, PUT_JTAG
PH_OUT:
    addi t4, t4, -1
    add t2, sp, t4
    lbu a0, 0(t2)
    jal ra, PUT_JTAG
    bne t4, zero, PH_OUT
    lw ra, 28(sp)
    addi sp, sp, 32
    jalr zero, 0(ra)

.data
LED_VALUE: .word 0
LED9: .word 0
LINE: .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
SEG7: .byte 0x3f, 0x06, 0x5b, 0x4f, 0x66, 0x6d, 0x7d, 0x07, 0x7f, 0x6f, 0x77, 0x7c, 0x39, 0x5e, 0x79, 0x71
HEXCHARS: .byte 0x30, 0x31, 0x32, 0x33, 0x34, 0x35, 0x36, 0x37, 0x38, 0x39, 0x41, 0x42, 0x43, 0x44, 0x45, 0x46
CMDS_HELP: .byte 0x48, 0x45, 0x4c, 0x50, 0x00
CMDS_LED: .byte 0x4c, 0x45, 0x44, 0x00
CMDS_HEX: .byte 0x48, 0x45, 0x58, 0x00
CMDS_SW: .byte 0x53, 0x57, 0x00
CMDS_TIMER: .byte 0x54, 0x49, 0x4d, 0x45, 0x52, 0x00
STR_BANNER: .byte 0x0a, 0x3d, 0x3d, 0x3d, 0x20, 0x52, 0x49, 0x53, 0x43, 0x2d, 0x56, 0x20, 0x44, 0x45, 0x31, 0x30, 0x2d, 0x4c, 0x69, 0x74, 0x65, 0x20, 0x63, 0x6f, 0x6d, 0x6d, 0x61, 0x6e, 0x64, 0x20, 0x73, 0x68, 0x65, 0x6c, 0x6c, 0x20, 0x3d, 0x3d, 0x3d, 0x0a, 0x74, 0x79, 0x70, 0x65, 0x20, 0x48, 0x45, 0x4c, 0x50, 0x20, 0x66, 0x6f, 0x72, 0x20, 0x63, 0x6f, 0x6d, 0x6d, 0x61, 0x6e, 0x64, 0x73, 0x0a, 0x00
STR_PROMPT: .byte 0x3e, 0x20, 0x00
STR_NL: .byte 0x0a, 0x00
STR_BS: .byte 0x08, 0x20, 0x08, 0x00
STR_HELP: .byte 0x63, 0x6f, 0x6d, 0x6d, 0x61, 0x6e, 0x64, 0x73, 0x3a, 0x20, 0x48, 0x45, 0x4c, 0x50, 0x20, 0x7c, 0x20, 0x4c, 0x45, 0x44, 0x20, 0x3c, 0x76, 0x61, 0x6c, 0x75, 0x65, 0x3e, 0x20, 0x7c, 0x20, 0x48, 0x45, 0x58, 0x20, 0x3c, 0x64, 0x69, 0x67, 0x69, 0x74, 0x73, 0x3e, 0x20, 0x7c, 0x20, 0x53, 0x57, 0x20, 0x7c, 0x20, 0x54, 0x49, 0x4d, 0x45, 0x52, 0x20, 0x3c, 0x6d, 0x73, 0x3e, 0x0a, 0x00
STR_LED_USAGE: .byte 0x75, 0x73, 0x61, 0x67, 0x65, 0x3a, 0x20, 0x4c, 0x45, 0x44, 0x20, 0x3c, 0x76, 0x61, 0x6c, 0x75, 0x65, 0x3e, 0x20, 0x20, 0x20, 0x65, 0x2e, 0x67, 0x2e, 0x20, 0x4c, 0x45, 0x44, 0x20, 0x30, 0x78, 0x31, 0x35, 0x35, 0x0a, 0x00
STR_LED_RES: .byte 0x4c, 0x45, 0x44, 0x52, 0x38, 0x2d, 0x30, 0x20, 0x3d, 0x20, 0x00
STR_HEX_USAGE: .byte 0x75, 0x73, 0x61, 0x67, 0x65, 0x3a, 0x20, 0x48, 0x45, 0x58, 0x20, 0x3c, 0x31, 0x2d, 0x36, 0x20, 0x68, 0x65, 0x78, 0x20, 0x64, 0x69, 0x67, 0x69, 0x74, 0x73, 0x3e, 0x0a, 0x00
STR_SW_RES: .byte 0x53, 0x57, 0x39, 0x2d, 0x30, 0x20, 0x3d, 0x20, 0x00
STR_PAREN: .byte 0x20, 0x28, 0x00
STR_CPAREN: .byte 0x29, 0x0a, 0x00
STR_TIMER_USAGE: .byte 0x75, 0x73, 0x61, 0x67, 0x65, 0x3a, 0x20, 0x54, 0x49, 0x4d, 0x45, 0x52, 0x20, 0x3c, 0x6d, 0x73, 0x3e, 0x20, 0x20, 0x28, 0x30, 0x20, 0x3d, 0x20, 0x73, 0x74, 0x6f, 0x70, 0x29, 0x0a, 0x00
STR_TIMER_STOP: .byte 0x74, 0x69, 0x6d, 0x65, 0x72, 0x20, 0x73, 0x74, 0x6f, 0x70, 0x70, 0x65, 0x64, 0x0a, 0x00
STR_TIMER_RES1: .byte 0x4c, 0x45, 0x44, 0x52, 0x39, 0x20, 0x74, 0x6f, 0x67, 0x67, 0x6c, 0x65, 0x73, 0x20, 0x65, 0x76, 0x65, 0x72, 0x79, 0x20, 0x00
STR_TIMER_RES2: .byte 0x20, 0x6d, 0x73, 0x0a, 0x00
STR_UNKNOWN1: .byte 0x75, 0x6e, 0x6b, 0x6e, 0x6f, 0x77, 0x6e, 0x20, 0x63, 0x6f, 0x6d, 0x6d, 0x61, 0x6e, 0x64, 0x3a, 0x20, 0x00
STR_UNKNOWN2: .byte 0x20, 0x20, 0x28, 0x74, 0x79, 0x70, 0x65, 0x20, 0x48, 0x45, 0x4c, 0x50, 0x29, 0x0a, 0x00
