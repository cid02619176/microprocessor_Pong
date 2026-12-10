; Shared game state identifiers, playfield limits, buffer addresses and GLCD wiring.
GLCD_CS1_BIT equ 0
GLCD_CS2_BIT equ 1
GLCD_DI_BIT  equ 2
GLCD_RW_BIT  equ 3
GLCD_E_BIT   equ 4
GLCD_RST_BIT equ 5
STATE_READY equ 0
STATE_PLAY  equ 1
STATE_LWIN  equ 2
STATE_RWIN  equ 3
PADDLE_MIN equ 10
PADDLE_MAX equ 51
BALL_MIN_Y equ 10
BALL_MAX_Y equ 60
FB_BASE equ 0x100
SHADOW_BASE equ 0x500
