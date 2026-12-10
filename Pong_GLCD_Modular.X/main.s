; Two-player Pong: reset and interrupt vectors, startup, and the game loop.
#include <xc.inc>

global main, start, main_loop, frame_complete
extrn Timer_ISR, Timer_Init, Wait_For_Frame, IO_Init, ADC_Init, Inputs_Update
extrn Buttons_Update, Game_Reset, Game_Tick, Display_Update, Buffers_Clear, Frame_Render
extrn GLCD_Flush, GLCD_Init, GLCD_DisplayOn, GLCD_Clear, Variables_Init

psect pong_vectors,class=CODE,abs,reloc=2
    org 0x0000
main:
    goto start
    org 0x0008
    goto Timer_ISR
    org 0x0018
    retfie 1

psect code
start:
    call IO_Init
    call Variables_Init
    call ADC_Init
    call GLCD_Init
    call GLCD_Clear
    call Buffers_Clear
    call Game_Reset
    call Inputs_Update
    call Frame_Render
    call GLCD_Flush
    call GLCD_DisplayOn
    call Timer_Init

main_loop:
    call Wait_For_Frame
    call Inputs_Update
    call Buttons_Update
    call Game_Tick
    call Display_Update
frame_complete:
    bra main_loop

end main
