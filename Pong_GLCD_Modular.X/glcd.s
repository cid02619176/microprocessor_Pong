#include <xc.inc>
#include "pong.inc"

global GLCD_Init, GLCD_DisplayOn, GLCD_Clear, GLCD_Flush
extrn draw_x, draw_page, draw_pattern, clear_page, clear_columns
extrn delay_cnt_l, delay_cnt_h, delay_cnt_ms

psect code

; send the new picture to LCD, but only the bytes that are different from.
;what the LCD is showing right now
GLCD_Flush:
    lfsr 0, FB_BASE
    lfsr 1, SHADOW_BASE
    clrf draw_page, A
flush_page:
    clrf draw_x, A
flush_byte:
    movf INDF0, W, A
    cpfseq INDF1, A
    call flush_send
    movf POSTINC0, W, A
    movf POSTINC1, W, A
    incf draw_x, F, A
    movlw 127
    cpfsgt draw_x, A
    bra flush_byte
    incf draw_page, F, A
    movlw 7
    cpfsgt draw_page, A
    bra flush_page
    return

; put the new byte into the copy and then send it to LCD
flush_send:
    movwf INDF1, A
    movwf draw_pattern, A
    call GLCD_WriteByteAt
    return
    
; write draw_pattern on the LCD at column draw_x, page draw_page.
; first pick the left or right half, each half have its own controller
GLCD_WriteByteAt:
    btfsc draw_x, 6, A
    bra write_right
    call GLCD_SelectLeft
    bra write_byte
write_right:
    call GLCD_SelectRight
write_byte:
    movf draw_page, W, A
    addlw 10111000B
    call GLCD_Command
    movf draw_x, W, A
    andlw 00111111B
    addlw 01000000B
    call GLCD_Command
    movf draw_pattern, W, A
    call GLCD_Data
    return

; select left half
GLCD_SelectLeft:
    bsf LATB, GLCD_CS2_BIT, A
    bcf LATB, GLCD_CS1_BIT, A
    return

; same thing for right half
GLCD_SelectRight:
    bsf LATB, GLCD_CS1_BIT, A
    bcf LATB, GLCD_CS2_BIT, A
    return

; start LCD after power on. we wait, let it out of reset and wait again
; display off and start line 0 for both halves
GLCD_Init:
    movlw 50
    call GLCD_delay_ms
    bsf LATB, GLCD_RST_BIT, A
    movlw 50
    call GLCD_delay_ms
    call GLCD_SelectLeft
    movlw 00111110B
    call GLCD_Command
    movlw 11000000B
    call GLCD_Command
    call GLCD_SelectRight
    movlw 00111110B
    call GLCD_Command
    movlw 11000000B
    call GLCD_Command
    return

; turn display on, both halves
GLCD_DisplayOn:
    call GLCD_SelectLeft
    movlw 00111111B
    call GLCD_Command
    call GLCD_SelectRight
    movlw 00111111B
    call GLCD_Command
    return

; clear whole LCD.we just write 0 to everything
; left half first then right half
GLCD_Clear:
    call GLCD_SelectLeft
    call clear_half
    call GLCD_SelectRight
    call clear_half
    return

; write 0 to all 8 pages x 64 columns of the half which is selected now
clear_half:
    clrf clear_page, A
clear_page_loop:
    movf clear_page, W, A
    addlw 10111000B
    call GLCD_Command
    movlw 01000000B
    call GLCD_Command
    movlw 64
    movwf clear_columns, A
clear_column_loop:
    movlw 0
    call GLCD_Data
    decfsz clear_columns, A
    bra clear_column_loop
    incf clear_page, F, A
    movlw 7
    cpfsgt clear_page, A
    bra clear_page_loop
    return

; send the instruction in W to LCD then wait 40us
GLCD_Command:
    movwf LATD, A
    bcf LATB, GLCD_DI_BIT, A
    call GLCD_Enable
    movlw 10
    call GLCD_delay_x4us
    return

; same as GLCD_Command下
GLCD_Data:
    movwf LATD, A
    bsf LATB, GLCD_DI_BIT, A
    call GLCD_Enable
    movlw 10
    call GLCD_delay_x4us
    return

; pulse E so LCD reads the byte
GLCD_Enable:
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bsf LATB, GLCD_E_BIT, A
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    bcf LATB, GLCD_E_BIT, A
    return

GLCD_delay_ms:
    movwf delay_cnt_ms, A
glcd_lp2:
    movlw 250
    call GLCD_delay_x4us
    decfsz delay_cnt_ms, A
    bra glcd_lp2
    return

; wait W x 4us 
GLCD_delay_x4us:
    movwf delay_cnt_l, A
    swapf delay_cnt_l, F, A
    movlw 0x0f
    andwf delay_cnt_l, W, A
    movwf delay_cnt_h, A
    movlw 0xf0
    andwf delay_cnt_l, F, A
    call glcd_delay
    return

; delay loop
glcd_delay:
    movlw 0x00
glcd_lp1:
    decf delay_cnt_l, F, A
    subwfb delay_cnt_h, F, A
    bc glcd_lp1
    return

end
