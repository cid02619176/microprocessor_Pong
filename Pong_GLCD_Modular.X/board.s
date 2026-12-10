; Set up the board before starting the ADC, GLCD and timer.
#include <xc.inc>

global IO_Init

psect code
IO_Init:
    clrf LATD, A
    movlw 00000011B             ; Both active-low chip selects are high.
    movwf LATB, A

    clrf TRISD, A               ; RD0-RD7: GLCD data.
    movlw 11000000B             ; RB0-RB5: GLCD control outputs.
    movwf TRISB, A

    bsf TRISA, PORTA_RA1_POSN, A ; Left knob.
    bsf TRISF, PORTF_RF2_POSN, A ; Right knob.
    bsf TRISE, PORTE_RE0_POSN, A ; Start.
    bsf TRISE, PORTE_RE1_POSN, A ; Restart.
    return

end