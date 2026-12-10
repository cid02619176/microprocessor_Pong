#include <xc.inc>

global tick_div, frame_pending
global game_state, ball_x, ball_y, dir_x, dir_y, left_y, right_y, score_l, score_r
global serve_dir, button_edges, buttons_last, adc_left, adc_count, adc_sum_l, adc_sum_h
global target_y, temp, temp2, draw_x, draw_page, draw_pattern, clear_page, clear_columns
global delay_cnt_l, delay_cnt_h, delay_cnt_ms, mem_blocks, mem_count
global pixel_x, pixel_y, rect_x, rect_y, rect_w, rect_h
global rect_col, rect_row, text_x, glyph_count, framebuffer, display_shadow, Variables_Init

; all the 1 byte variables
psect udata_acs
tick_div:        ds 1
frame_pending:   ds 1
game_state:      ds 1
ball_x:          ds 1
ball_y:          ds 1
dir_x:           ds 1
dir_y:           ds 1
left_y:          ds 1
right_y:         ds 1
score_l:         ds 1
score_r:         ds 1
serve_dir:       ds 1
button_edges:    ds 1
buttons_last:    ds 1
adc_left:        ds 1
adc_count:       ds 1
adc_sum_l:       ds 1
adc_sum_h:       ds 1
target_y:        ds 1
temp:            ds 1
temp2:           ds 1
draw_x:          ds 1
draw_page:       ds 1
draw_pattern:    ds 1
clear_page:      ds 1
clear_columns:   ds 1
delay_cnt_l:     ds 1
delay_cnt_h:     ds 1
delay_cnt_ms:    ds 1
mem_blocks:      ds 1
mem_count:       ds 1
pixel_x:         ds 1
pixel_y:         ds 1
rect_x:          ds 1
rect_y:          ds 1
rect_w:          ds 1
rect_h:          ds 1
rect_col:        ds 1
rect_row:        ds 1
text_x:          ds 1
glyph_count:     ds 1

; 2 screen pictures, 1024 bytes each. bank 1-4 is the new picture and bank 5-8 is
; the copy of what is on the LCD
psect udata_bank1
framebuffer:     ds 0x100
psect udata_bank2
                 ds 0x100
psect udata_bank3
                 ds 0x100
psect udata_bank4
                 ds 0x100
psect udata_bank5
display_shadow:  ds 0x100
psect udata_bank6
                 ds 0x100
psect udata_bank7
                 ds 0x100
psect udata_bank8
                 ds 0x100

psect code

; tick_div, frame_pending and buttons_last get read before anything sets them so set to zero,
; and paddles start in middle because Paddle_Filter reads them as the old row
Variables_Init:
    clrf tick_div, A
    clrf frame_pending, A
    clrf buttons_last, A
    movlw 30
    movwf left_y, A
    movwf right_y, A
    return

end
