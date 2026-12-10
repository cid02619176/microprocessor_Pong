; Compose the 128 x 64 image in RAM: court, paddles, ball, score, and status.
#include <xc.inc>
#include "pong.inc"

global Display_Update, Buffers_Clear, Frame_Render
extrn GLCD_Flush, game_state, ball_x, ball_y, left_y, right_y
extrn score_l, score_r, mem_blocks, mem_count, pixel_x, pixel_y
extrn rect_x, rect_y, rect_w, rect_h, rect_col, rect_row, text_x, glyph_count

BUFFER_BLOCKS equ 4 ; Four 256-byte blocks per buffer.
GLYPH_COLUMNS equ 6 ; Five glyph columns plus one blank.
GLCD_COLUMNS equ 128
GLYPH_L     equ 10
GLYPH_R     equ 11
GLYPH_A     equ 12
GLYPH_E     equ 13
GLYPH_D     equ 14
GLYPH_Y     equ 15
GLYPH_P     equ 16
GLYPH_W     equ 17
GLYPH_I     equ 18
GLYPH_N     equ 19
GLYPH_SPACE equ 20
psect code
;Buffer records what to show at the moment and the following functions draw.
Display_Update:
    call Frame_Render
    call GLCD_Flush
    return

Buffers_Clear:
    movlw (2 * BUFFER_BLOCKS)
    bra buffer_clear_blocks

Frame_Clear:
    movlw BUFFER_BLOCKS

buffer_clear_blocks:
    lfsr 0, FB_BASE
    movwf mem_blocks, A
    clrf mem_count, A

buffer_clear_byte:
    clrf POSTINC0, A
    decfsz mem_count, F, A
    bra buffer_clear_byte
    decfsz mem_blocks, F, A
    bra buffer_clear_byte
    return

; Set pixel (pixel_x, pixel_y) in the framebuffer.
Draw_Pixel:
    ; Each page is 128 bytes. An odd page adds 128 to the low byte.
    movff pixel_x, FSR0L
    btfsc pixel_y, 3, A
    bsf FSR0L, 7, A

    ; Y bits 5:4 select the 256-byte block.
    swapf pixel_y, W, A
    andlw 0x03
    addlw high(FB_BASE)
    movwf FSR0H, A

    movlw low(mask_table)
    movwf TBLPTRL, A
    movlw high(mask_table)
    movwf TBLPTRH, A
    movlw low highword(mask_table)
    movwf TBLPTRU, A
    movf pixel_y, W, A
    andlw 0x07
    addwf TBLPTRL, F, A
    tblrd*+
    comf TABLAT, W, A
    comf INDF0, F, A
    andwf INDF0, F, A
    comf INDF0, F, A
    return
    
; Fill a rect_w by rect_h rectangle starting at (rect_x, rect_y).
Draw_Rect:
    movff rect_y, pixel_y
    movff rect_h, rect_row
rect_row_loop:
    movff rect_x, pixel_x
    movff rect_w, rect_col
rect_col_loop:
    call Draw_Pixel
    incf pixel_x, F, A
    decfsz rect_col, F, A
    bra rect_col_loop
    incf pixel_y, F, A
    decfsz rect_row, F, A
    bra rect_row_loop
    return

; WREG holds the glyph index. text_x is its first screen column.
Draw_Glyph:
    mullw GLYPH_COLUMNS
    movlw low(font_data)
    addwf PRODL, W, A
    movwf TBLPTRL, A
    movlw high(font_data)
    addwfc PRODH, W, A
    movwf TBLPTRH, A
    movlw low highword(font_data)
    movwf TBLPTRU, A

    movlw GLYPH_COLUMNS
    movwf glyph_count, A
    lfsr 0, FB_BASE
    movff text_x, FSR0L

glyph_loop:
    tblrd*+
    movff TABLAT, POSTINC0
    incf text_x, F, A
    decfsz glyph_count, F, A
    bra glyph_loop
    return

Frame_Render:
    call Frame_Clear

    ; Draw the borders on pages 1 and 7.
    lfsr 0, (FB_BASE + GLCD_COLUMNS)
    lfsr 1, (FB_BASE + (7 * GLCD_COLUMNS)) ; Brackets needed, pic-as does not do * before +.
    movlw GLCD_COLUMNS
    movwf mem_count, A

frame_border_loop:
    movlw 0x02                 ; Page 1, bit 1: y = 9.
    movwf POSTINC0, A
    movlw 0x80                 ; Page 7, bit 7: y = 63.
    movwf POSTINC1, A
    decfsz mem_count, F, A
    bra frame_border_loop

    ; Left paddle, 3 pixels wide and 12 pixels high.
    movlw 6
    movwf rect_x, A
    movff left_y, rect_y
    movlw 3
    movwf rect_w, A
    movlw 12
    movwf rect_h, A
    call Draw_Rect

    ; Right paddle uses the same width and height.
    movlw 119
    movwf rect_x, A
    movff right_y, rect_y
    call Draw_Rect

    ; Draw the 3 x 3 ball at its current coordinates.
    movff ball_x, rect_x
    movff ball_y, rect_y
    movlw 3
    movwf rect_w, A
    movwf rect_h, A
    call Draw_Rect
    ; Draw the left and right scores.
    movlw 4
    movwf text_x, A
    movlw GLYPH_L
    call Draw_Glyph
    movlw 16
    movwf text_x, A
    movf score_l, W, A
    call Draw_Glyph

    movlw 100
    movwf text_x, A
    movlw GLYPH_R
    call Draw_Glyph
    movlw 112
    movwf text_x, A
    movf score_r, W, A
    call Draw_Glyph

    ; Choose the status text.
    movlw 46
    movwf text_x, A
    movf game_state, F, A
    bz text_ready
    movlw STATE_PLAY
    cpfseq game_state, A
    bra text_win

    movlw GLYPH_P
    call Draw_Glyph
    movlw GLYPH_L
    call Draw_Glyph
    movlw GLYPH_A
    call Draw_Glyph
    movlw GLYPH_Y
    call Draw_Glyph
    return

text_ready:
    movlw GLYPH_R
    call Draw_Glyph
    movlw GLYPH_E
    call Draw_Glyph
    movlw GLYPH_A
    call Draw_Glyph
    movlw GLYPH_D
    call Draw_Glyph
    movlw GLYPH_Y
    call Draw_Glyph
    return

text_win:
    movlw STATE_LWIN
    cpfseq game_state, A
    bra text_right_win
    movlw GLYPH_L
    bra text_win_suffix

text_right_win:
    movlw GLYPH_R

text_win_suffix:
    call Draw_Glyph
    movlw GLYPH_SPACE
    call Draw_Glyph
    movlw GLYPH_W
    call Draw_Glyph
    movlw GLYPH_I
    call Draw_Glyph
    movlw GLYPH_N
    call Draw_Glyph
    return

; 5x7 glyphs, least significant bit is top row. Six bytes each (even).
; 0..9, L,R,A,E,D,Y,P,W,I,N,blank.
font_data:
    db 0x3E,0x51,0x49,0x45,0x3E,0
    db 0,0x42,0x7F,0x40,0,0
    db 0x42,0x61,0x51,0x49,0x46,0
    db 0x21,0x41,0x45,0x4B,0x31,0
    db 0x18,0x14,0x12,0x7F,0x10,0
    db 0x27,0x45,0x45,0x45,0x39,0
    db 0x3C,0x4A,0x49,0x49,0x30,0
    db 0x01,0x71,0x09,0x05,0x03,0
    db 0x36,0x49,0x49,0x49,0x36,0
    db 0x06,0x49,0x49,0x29,0x1E,0
    db 0x7F,0x40,0x40,0x40,0x40,0
    db 0x7F,0x09,0x19,0x29,0x46,0
    db 0x7E,0x11,0x11,0x11,0x7E,0
    db 0x7F,0x49,0x49,0x49,0x41,0
    db 0x7F,0x41,0x41,0x22,0x1C,0
    db 0x07,0x08,0x70,0x08,0x07,0
    db 0x7F,0x09,0x09,0x09,0x06,0
    db 0x3F,0x40,0x38,0x40,0x3F,0
    db 0,0x41,0x7F,0x41,0,0
    db 0x7F,0x02,0x04,0x08,0x7F,0
    db 0,0,0,0,0,0

    align 8
mask_table:
    db 0x01,0x02,0x04,0x08,0x10,0x20,0x40,0x80

end
