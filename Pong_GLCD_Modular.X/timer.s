; Timer2 interrupts every 1 ms. Count those ticks to request a game update.
#include <xc.inc>

global Timer_ISR, Timer_Init, Wait_For_Frame
extrn tick_div, frame_pending

FRAME_PERIOD_MS equ 20

psect code
Timer_ISR:
    btfss TMR2IF
    retfie f
    bcf TMR2IF

    incf tick_div, F, A
    movlw FRAME_PERIOD_MS
    cpfseq tick_div, A
    retfie f
    clrf tick_div, A

    movlw 1
    movwf frame_pending, A
    retfie f

Timer_Init:
    movlw 249                   ; 250 counts per match.
    movwf PR2, A

    bsf TMR2IE
    movlw 00011110B             ; Postscale 1:4, Timer2 on, prescale 1:16.
    movwf T2CON, A
    bsf PEIE
    bsf GIE
    return

Wait_For_Frame:
    movf frame_pending, F, A
    bz Wait_For_Frame
    clrf frame_pending, A
    return

end