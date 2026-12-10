#include <xc.inc>
#include "pong.inc"

global ADC_Init, Inputs_Update, Buttons_Update
extrn left_y, right_y, button_edges, buttons_last, adc_left, adc_count
extrn adc_sum_l, adc_sum_h, target_y, temp, temp2

psect code

; set up ADC with AN1 and AN7
; reference is 5V supply since knobs go up to 5V
ADC_Init:
    banksel ANCON0
    bsf ANSEL1
    bsf ANSEL7
    movlb 0
    clrf ADCON1, A
    movlw 0x3E
    movwf ADCON2, A
    movlw 0x05
    movwf ADCON0, A
    return

; read one knob, W has the ADCON0 value that picks the knob. does 4 conversions
; and the average of the 4 high bytes come back in W
ADC_Read:
    movwf ADCON0, A
    clrf adc_sum_l, A
    clrf adc_sum_h, A
    movlw 4
    movwf adc_count, A
adc_next:
    bsf GO
adc_loop:
    btfsc GO
    bra adc_loop
    movf ADRESH, W, A
    addwf adc_sum_l, F, A
    movlw 0
    addwfc adc_sum_h, F, A
    decfsz adc_count, A
    bra adc_next
    bcf CARRY
    rrcf adc_sum_h, F, A
    rrcf adc_sum_l, F, A
    bcf CARRY
    rrcf adc_sum_h, F, A
    rrcf adc_sum_l, W, A
    return

; change knob reading (0-255) to the paddle top row (10-51).
ADC_Map:
    mullw 42
    movf PRODH, W, A
    addlw PADDLE_MIN
    return

; read both knobs and move both paddles, called every frame
Inputs_Update:
    movlw 0x05
    call ADC_Read
    movwf adc_left, A
    call ADC_Map
    movwf target_y, A
    movf left_y, W, A
    call Paddle_Filter
    movwf left_y, A
    movlw 0x1D
    call ADC_Read
    call ADC_Map
    movwf target_y, A
    movf right_y, W, A
    call Paddle_Filter
    movwf right_y, A
    return

; stops paddle shaking. if the knob only wants to move it 1 row we ignore it,
; but top and bottom row is always allowed.
Paddle_Filter:
    movwf temp, A
    movlw PADDLE_MIN
    cpfsgt target_y, A
    bra filter_new
    movlw PADDLE_MAX
    cpfslt target_y, A
    bra filter_new
    movf temp, W, A
    subwf target_y, W, A
    bc filter_check
    movf target_y, W, A
    subwf temp, W, A
filter_check:
    movwf temp2, A
    movlw 1
    cpfsgt temp2, A
    bra filter_old
filter_new:
    movf target_y, W, A
    return
filter_old:
    movf temp, W, A
    return

; read Start (RE0) and Restart (RE1). button_edges = buttons pressed now but not
; in last frame. we only read them every 20ms
Buttons_Update:
    movf PORTE, W, A
    andlw 0x03
    movwf temp, A
    comf buttons_last, W, A
    andwf temp, W, A
    movwf button_edges, A
    movff temp, buttons_last
    return

end
