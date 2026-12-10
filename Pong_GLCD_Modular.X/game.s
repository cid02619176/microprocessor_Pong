; Pong rules: serve game states, ball motion, wall and paddle collisions, game points, and first to nine.
#include <xc.inc>
#include "pong.inc"

global Game_Reset, Game_Tick, Ball_Step, Paddle_Overlap
extrn game_state, ball_x, ball_y, dir_x, dir_y, left_y, right_y, score_l, score_r, serve_dir
extrn button_edges, temp

SERVE_X         equ 62
SERVE_Y         equ 34
BALL_MAX_X      equ 125
RIGHT_CONTACT_X equ 117
LEFT_CONTACT_X  equ 8
BALL_HEIGHT     equ 3
PADDLE_HEIGHT   equ 12
WIN_SCORE       equ 9

psect code

; Restart keeps both paddles in place.
Game_Reset:
    clrf score_l, A
    clrf score_r, A
    movlw 1                  ; First serve goes right.
    movwf serve_dir, A
    call Serve_Reset
    return

Serve_Reset:
    clrf game_state, A       ; STATE_READY = 0.
    movlw SERVE_X
    movwf ball_x, A
    movlw SERVE_Y
    movwf ball_y, A
    movff serve_dir, dir_x
    movlw 1                  ; Vertical direction is down.
    movwf dir_y, A
    return

Game_Tick:
    btfss button_edges, 1, A  ; RE1: Restart has priority.
    bra game_check_play
    call Game_Reset
    return

game_check_play:
    movlw STATE_PLAY
    cpfseq game_state, A
    bra game_check_start
    call Ball_Step
    return

game_check_start:
    movlw STATE_READY
    cpfseq game_state, A
    return                    ; After a win, wait for Restart.

    btfss button_edges, 0, A  ; RE0: Start.
    return
    movlw STATE_PLAY
    movwf game_state, A
    return

; ball_x and ball_y locate the ball's top-left pixel.
; Update Y before checking for paddle contact.
Ball_Step:
    movf dir_y, F, A
    bz ball_up

    movlw BALL_MAX_Y
    cpfseq ball_y, A
    bra ball_down_step
    clrf dir_y, A           ; Bounce up at the bottom wall.
    bra ball_up_step

ball_up:
    movlw BALL_MIN_Y
    cpfseq ball_y, A
    bra ball_up_step
    movlw 1                  ; Bounce down at the top wall.
    movwf dir_y, A

ball_down_step:
    incf ball_y, F, A
    bra ball_horizontal

ball_up_step:
    decf ball_y, F, A
ball_horizontal:
    movf dir_x, F, A
    bz ball_left
    movlw BALL_MAX_X
    cpfseq ball_x, A
    bra ball_right_step
    call Score_Left
    return

ball_right_step:
    incf ball_x, F, A
    movlw RIGHT_CONTACT_X
    cpfseq ball_x, A
    return
    movf right_y, W, A
    call Paddle_Overlap
    btfss WREG, 0, A
    bra ball_step_done
    clrf dir_x, A
    movlw (RIGHT_CONTACT_X - 1)
    movwf ball_x, A
    return

ball_left:
    movf ball_x, F, A
    bnz ball_left_step
    call Score_Right
    return

ball_left_step:
    decf ball_x, F, A
    movlw LEFT_CONTACT_X
    cpfseq ball_x, A
    return
    movf left_y, W, A
    call Paddle_Overlap
    btfss WREG, 0, A
    bra ball_step_done
    movlw 1
    movwf dir_x, A
    movlw (LEFT_CONTACT_X + 1)
    movwf ball_x, A

ball_step_done:
    return

; WREG holds the paddle's top row. W = 1 if the ball overlaps it.
Paddle_Overlap:
    movwf temp, A
    addlw (PADDLE_HEIGHT - 1) ; W = paddle's bottom row.
    cpfsgt ball_y, A
    bra overlap_check_ball_bottom
    bra overlap_miss

overlap_check_ball_bottom:
    movf ball_y, W, A
    addlw (BALL_HEIGHT - 1)   ; W = ball's bottom row.
    cpfsgt temp, A
    bra overlap_hit

overlap_miss:
    movlw 0
    return

overlap_hit:
    movlw 1
    return

Score_Left:
    incf score_l, F, A
    movlw 1                   ; Next serve goes right.
    movwf serve_dir, A
    call Serve_Reset
    movlw WIN_SCORE
    cpfseq score_l, A
    return
    movlw STATE_LWIN
    movwf game_state, A
    return

Score_Right:
    incf score_r, F, A
    clrf serve_dir, A         ; Next serve goes left.
    call Serve_Reset
    movlw WIN_SCORE
    cpfseq score_r, A
    return
    movlw STATE_RWIN
    movwf game_state, A
    return

end
