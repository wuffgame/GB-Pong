INCLUDE "hardware.inc"

; Defining musical notes and rest about music
DEF MUSIC_STEP_FRAMES EQU 10
DEF MUSIC_LENGTH EQU 32

DEF SFX_MENU_MOVE EQU 0
DEF SFX_MENU_SELECT EQU 1
DEF SFX_PADDLE EQU 2
DEF SFX_WALL EQU 3
DEF SFX_SCORE EQU 4

DEF N_C4 EQU 0
DEF N_D4 EQU 1
DEF N_E4 EQU 2
DEF N_F4 EQU 3
DEF N_G4 EQU 4
DEF N_A4 EQU 5
DEF N_B4 EQU 6
DEF N_C5 EQU 7
DEF N_D5 EQU 8
DEF N_E5 EQU 9
DEF N_F5 EQU 10
DEF N_G5 EQU 11
DEF N_A5 EQU 12
DEF N_REST EQU $FF

SECTION "Header", ROM0[$100]
    jp EntryPoint
    ds $150 - @, 0 ; Room for header

EntryPoint:

WaitVBlank:
    ld a, [rLY]
    cp 144
    jp c, WaitVBlank

    ; Turn LCD off
    ld a, 0
    ld [rLCDC], a

    ; Copy tile
    ld de, Tiles
    ld hl, $9000
    ld bc, TilesEnd - Tiles
    call MemCopy

    ld hl, $9800
    ld bc, 1024
.clear_bg:
    xor a
    ld [hli], a
    dec bc
    ld a, b
    or a, c
    jr nz, .clear_bg

    ; Copy Digits
    ld de, DigitsTiles
    ld hl, $9010
    ld bc, DigitsTilesEnd - DigitsTiles
    call MemCopy

    ; Copy letters
    ld de, LettersTiles
    ld hl,$90B0
    ld bc, LetterTitlesEnd - LettersTiles
    call MemCopy

    ; Copy Paddle01 tile
    ld de, Paddle01
    ld hl, $8000
    ld bc, PaddleEnd01 - Paddle01
    call MemCopy

    ; Copy Paddle02 tile
    ld de, Paddle02
    ld hl, $8010
    ld bc, PaddleEnd02 - Paddle02
    call MemCopy

    ; Copy Paddle03 tile
    ld de, Paddle03
    ld hl, $8020
    ld bc, PaddleEnd03 - Paddle03
    call MemCopy

    ; Copy Paddle11 tile
    ld de, Paddle11
    ld hl, $8030
    ld bc, PaddleEnd11 - Paddle11
    call MemCopy

    ; Copy Paddle12 tile
    ld de, Paddle12
    ld hl, $8040
    ld bc, PaddleEnd12 - Paddle12
    call MemCopy

    ; Copy Paddle13
    ld de, Paddle13
    ld hl, $8050
    ld bc, PaddleEnd13 - Paddle13
    call MemCopy

    ; Copy Ball
    ld de, Ball
    ld hl, $8060
    ld bc, BallEnd - Ball
    call MemCopy

    ld a, 0
    ld b, 160
    ld hl, STARTOF(OAM)
CleanOam:
    ld [hli], a
    dec b
    jp nz, CleanOam


    ; Initalize paddle01 in OAM - 0
    ld hl, STARTOF(OAM)
    ld a, 72 + 16 - 8
    ld [hli], a
    ld a, 155 + 8 - 4
    ld [hli], a
    ld a, 0
    ld [hli], a
    ld [hli], a
    ; Initalize paddle02 in OAM - 4
    ld a, 72 + 16
    ld [hli], a
    ld a, 155 + 8 - 4
    ld [hli], a
    ld a, 1
    ld [hli], a
    ld a, 0
    ld [hli], a
    ; Initalize paddle03 in OAM - 8
    ld a, 72 + 16 + 8
    ld [hli], a
    ld a, 155 + 8 - 4
    ld [hli], a
    ld a, 2
    ld [hli], a
    ld a, 0
    ld [hli], a
    ; Initalize paddle11 in OAM - 12
    ld a, 72 + 16 - 8
    ld [hli], a
    ld a, 0 + 8 + 4
    ld [hli], a
    ld a, 3
    ld [hli], a
    ld a, 0
    ld [hli], a
    ; Initalize paddle12 in OAM - 16
    ld a, 72 + 16
    ld [hli], a
    ld a, 0 + 8 + 4
    ld [hli], a
    ld a, 4
    ld [hli], a
    ld a, 0
    ld [hli], a
    ; Initalize paddle13 in OAM - 20
    ld a, 72 + 16 + 8
    ld [hli], a
    ld a, 0 + 8 + 4
    ld [hli], a
    ld a, 5
    ld [hli], a
    ld a, 0
    ld [hli], a
    ; Initalize ball in OAM - 24
    ld a, 72 + 16
    ld [hli], a
    ld a, 80 + 8 - 4
    ld [hli], a
    ld a, 6
    ld [hli], a
    ld a, 0
    ld [hli], a


    ; Initalize display registers
    ld a, %11100100
    ld [rOBP0], a

    ; Turn on LCD
    xor a
    ld [rSCX], a
    ld [rSCY], a
    ld a, LCDC_ON | LCDC_OBJ_ON | LCDC_BG_ON
    ld [rLCDC], a

    ; Initialize global variables
    ld a, 0
    ld [wFrameCounter], a
    ld [wPointsCounterPlayer], a
    ld [wPointsCounterBot], a
    ld [wCurKeys], a
    ld [wNewKeys], a
    ld a, 4
    ld [wBallDirection], a
    ld a, 60
    ld [wAIReactX], a
    ld a, 1
    ld [wAISlowMask], a

    call InitSound
    
DEF CURSOR_START EQU $9800 + 32 * 9 + 6
DEF CURSOR_EXIT EQU $9800 + 32 * 11 + 6

MainMenu:
    xor a
    ld [wMenuSel], a

    ; Turn off LCD
.wait_vb:
    ld a, [rLY]
    cp 144
    jr c, .wait_vb
    xor a
    ld [rLCDC], a

    call ClearBG

    ld hl, $9800 + 32 * 4 + 7
    ld de, TitleText
    call DrawText
    ld hl, $9800 + 32 * 9 + 8
    ld de, PlayText
    call DrawText
    ld hl, $9800 + 32 * 11 + 8
    ld de, ExitText
    call DrawText
    ld hl, $9800 + 32 * 16 + 1
    ld de, CreditText
    call DrawText

    ld a, LCDC_ON | LCDC_BG_ON
    ld [rLCDC], a

.loop:
.not_vb:
    ld a, [rLY]
    cp 144
    jr nc, .not_vb
.vb:
    ld a, [rLY]
    cp 144
    jr c, .vb

    call UpdateMusic
    call UpdateKeys

    ld a, [wNewKeys]
    and a, PAD_UP | PAD_DOWN
    jr z, .draw_cursor
    ld a, [wMenuSel]
    xor 1
    ld [wMenuSel], a
    ld a, SFX_MENU_MOVE
    call PlaySfx

.draw_cursor:
    ld a, [wMenuSel]
    or a
    jr nz, .cursor_exit
    ld a, T_CURSOR
    ld [CURSOR_START], a
    xor a
    ld [CURSOR_EXIT], a
    jr .confirm
.cursor_exit:
    xor a
    ld [CURSOR_START], a
    ld a, T_CURSOR
    ld [CURSOR_EXIT], a

.confirm:
    ld a, [wNewKeys]
    and a, PAD_START | PAD_A
    jr z, .loop

    ld a, [wMenuSel]
    or a
    jr nz, .exit

    ; Game start
    ld a, SFX_MENU_SELECT
    call PlaySfx
    xor a
    ld [rLCDC], a
    call ClearBG
    ld a, LCDC_ON | LCDC_OBJ_ON | LCDC_BG_ON
    ld [rLCDC], a
    jp Main

.exit:
    xor a
    ld [rLCDC], a
    ldh [rNR52], a
    di
.halt_forever:
    halt
    nop
    jr .halt_forever

Main:
    ; Wait until it's not VBlank
    ld a, [rLY]
    cp 144
    jp nc, Main
WaitVBlank2:
    ld a, [rLY]
    cp 144
    jp c, WaitVBlank2

    call UpdateMusic

    ; Update Score
    call UpdateScore

    ; Check current keys
    call UpdateKeys

    ; Bot move
    call UpdateBotAI

CheckUp:
    ld a, [wCurKeys]
    and a, PAD_UP
    jp z, CheckDown
Up:
    ; Move top right paddle one pixel to the up
    ld a, [STARTOF(OAM)]
    dec a
    cp a, 15
    jp z, Skip_paddle_move
    ld [STARTOF(OAM)], a

    ; Move middle right paddle one pixel to the up
    ld a, [STARTOF(OAM) + 4]
    dec a
    ld [STARTOF(OAM) + 4], a

    ; Move bottom right paddle one pixel to the up
    ld a, [STARTOF(OAM) + 8]
    dec a
    ld [STARTOF(OAM) + 8], a
    jp Ball_move

CheckDown:
    ld a, [wCurKeys]
    and a, PAD_DOWN
    jp z, Ball_move
Down:
    ; Move bottom right paddle one pixel to the down
    ld a, [STARTOF(OAM) + 8]
    inc a
    cp a, 160 - 7
    jp z, Skip_paddle_move
    ld [STARTOF(OAM) + 8], a

    ; Move top right paddle one pixel to the down
    ld a, [STARTOF(OAM)]
    inc a
    ld [STARTOF(OAM)], a

    ; Move middle right paddle one pixel to the down
    ld a, [STARTOF(OAM) + 4]
    inc a
    ld [STARTOF(OAM) + 4], a
Skip_paddle_move:

    ; Ball movement
Ball_move:
    call Check_Collision

    ld a, [wBallDirection]
    cp 0
    jr z, .move_up_left
    cp 1
    jr z, .move_left
    cp 2
    jr z, .move_down_left
    cp 3
    jr z, .move_up_right
    cp 4
    jr z, .move_right
    cp 5
    jr z, .move_down_right
    jr .end_ball_move

    .move_up_left:
        ld a, [STARTOF(OAM) + 24] ; y
        dec a
        ld [STARTOF(OAM) + 24], a
        ld a, [STARTOF(OAM) + 25] ; x
        dec a
        ld [STARTOF(OAM) + 25], a
        jr .end_ball_move
    .move_left:
        ld a, [STARTOF(OAM) + 25] ; x
        dec a
        ld [STARTOF(OAM) + 25], a
        jr .end_ball_move
    .move_down_left:
        ld a, [STARTOF(OAM) + 24] ; y
        inc a
        ld [STARTOF(OAM) + 24], a
        ld a, [STARTOF(OAM) + 25] ; x
        dec a
        ld [STARTOF(OAM) + 25], a
        jr .end_ball_move
    .move_up_right:
        ld a, [STARTOF(OAM) + 24] ; y
        dec a
        ld [STARTOF(OAM) + 24], a
        ld a, [STARTOF(OAM) + 25] ; x
        inc a
        ld [STARTOF(OAM) + 25], a
        jr .end_ball_move
    .move_right:
        ld a, [STARTOF(OAM) + 25] ; x
        inc a
        ld [STARTOF(OAM) + 25], a
        jr .end_ball_move
    .move_down_right:
        ld a, [STARTOF(OAM) + 24] ; y
        inc a
        ld [STARTOF(OAM) + 24], a
        ld a, [STARTOF(OAM) + 25] ; x
        inc a
        ld [STARTOF(OAM) + 25], a
        jr .end_ball_move


    .end_ball_move:
    jp Main

UpdateKeys:
  ; Poll half the controller
  ld a, JOYP_GET_BUTTONS
  call .onenibble
  ld b, a ; B7-4 = 1; B3-0 = unpressed buttons

  ; Poll the other half
  ld a, JOYP_GET_CTRL_PAD
  call .onenibble
  swap a ; A7-4 = unpressed directions; A3-0 = 1
  xor a, b ; A = pressed buttons + directions
  ld b, a ; B = pressed buttons + directions

  ; And release the controller
  ld a, JOYP_GET_NONE
  ldh [rJOYP], a

  ; Combine with previous wCurKeys to make wNewKeys
  ld a, [wCurKeys]
  xor a, b ; A = keys that changed state
  and a, b ; A = keys that changed to pressed
  ld [wNewKeys], a
  ld a, b
  ld [wCurKeys], a
  ret

.onenibble
  ldh [rJOYP], a ; switch the key matrix
  call .knownret ; burn 10 cycles calling a known ret
  ldh a, [rJOYP] ; ignore value while waiting for the key matrix to settle
  ldh a, [rJOYP]
  ldh a, [rJOYP] ; this read counts
  or a, $F0 ; A7-4 = 1; A3-0 = unpressed keys
.knownret
  ret

Check_Collision:
    ; Check ball collision with upper and lower wall
    ; Check upper wall collision
    ld a, [STARTOF(OAM) + 24]
    cp 16
    jr nz, .lower_wall
    call SfxWall
    ld a, [wBallDirection]
    cp 0 ; 5
    jr nz, .up_two
    ld a, 2
    ld [wBallDirection], a
    jr .right_paddle
.up_two:
    ld a, 5
    ld [wBallDirection], a
    jr .right_paddle
    
.lower_wall:
    ld a, [STARTOF(OAM) + 24]
    cp 152
    jr nz, .right_paddle
    call SfxWall
    ld a, [wBallDirection]
    cp 5
    jr nz, .down_two
    ld a, 3
    ld [wBallDirection], a
    jr .right_paddle
.down_two:
    ld a, 0
    ld [wBallDirection], a

    
.right_paddle:   
    ld a, [STARTOF(OAM) + 25]
    add a, 7
    cp 159
    jr c, .left_paddle
    cp 160
    jr nc, .left_paddle

    ld a, [STARTOF(OAM) + 24]
    add a, 4
    ld h, a

    ld a, [STARTOF(OAM)]
    sub a, 4
    cp h
    jr nc, .left_paddle

    add a, 11
    cp h
    jr nc, .hit_top

    add a, 8
    cp h
    jr nc, .hit_middle

    add a, 12
    cp h
    jr nc, .hit_bottom
    jr .left_paddle

.hit_top:    
    ld a, 0
    ld [wBallDirection], a
    call RollAim
    jp SfxPaddle

.hit_middle:
    ld a, 1
    ld [wBallDirection], a
    call RollAim
    jp SfxPaddle
.hit_bottom:
    ld a, 2
    ld [wBallDirection], a
    call RollAim
    jp SfxPaddle

.left_paddle:
    ld a, [STARTOF(OAM) + 25]
    cp 21
    jr nc, .right_wall
    cp 11
    jr c, .right_wall

    ld a, [STARTOF(OAM) + 24]
    add a, 4
    ld h, a

    ld a, [STARTOF(OAM) + 12]
    sub a, 4
    cp h
    jr nc, .right_wall

    add a, 11
    cp h
    jr nc, .left_hit_top

    add a, 8
    cp h
    jr nc, .left_hit_middle

    add a, 12
    cp h
    jr nc, .left_hit_bottom
    jr .right_wall

.left_hit_top:
    ld a, 20
    ld [STARTOF(OAM) + 25], a
    ld a, 3
    ld [wBallDirection], a
    jp SfxPaddle
.left_hit_middle:
    ld a, 20
    ld [STARTOF(OAM) + 25], a
    ld a, 4
    ld [wBallDirection], a
    jp SfxPaddle
.left_hit_bottom:
    ld a, 20
    ld [STARTOF(OAM) + 25], a
    ld a, 5
    ld [wBallDirection], a
    jp SfxPaddle

.right_wall:
    ld a, [STARTOF(OAM) + 25]
    cp 166
    jr c, .left_wall
    ld a, [wPointsCounterBot]
    inc a
    ld [wPointsCounterBot], a
    jr .reset_ball
.left_wall:
    ld a, [STARTOF(OAM) + 25]
    cp 8
    jr nc, .no_collision
    ld a, [wPointsCounterPlayer]
    inc a
    ld [wPointsCounterPlayer], a
.reset_ball:
    ld a, SFX_SCORE
    call PlaySfx
    ld a, 72 + 16
    ld [STARTOF(OAM) + 24], a
    ld a, 80 + 8 - 4
    ld [STARTOF(OAM) + 25], a
    ld a, 4
    ld [wBallDirection], a
    call RollAim
    ret

.no_collision:
    ret

UpdateBotAI:
    ld a, [wFrameCounter]
    inc a
    ld [wFrameCounter], a
    ld b, a
    ld a, [wAISlowMask]
    and a, b
    ret nz

    ld a, [wAIReactX]
    ld b, a
    ld a, [STARTOF(OAM) + 25]
    cp b
    ret nc

    ld a, [STARTOF(OAM) + 24]
    ld b, a
    ld a, [wBotAim]
    or a
    jr nz, .aim_bottom
    ld a, b
    add a, 2
    ld b, a
    jr .have_target
.aim_bottom:
    ld a, b
    sub a, 17
    jr nc, .no_underflow
    xor a
.no_underflow:
    ld b, a
.have_target:
    ld a, [STARTOF(OAM) + 12]
    cp b
    ret z
    jr c, .move_down

.move_up:
    ld a, [STARTOF(OAM) + 12]
    cp 16
    ret z
    ld hl, STARTOF(OAM) + 12
    dec [hl]
    ld hl, STARTOF(OAM) + 16
    dec [hl]
    ld hl, STARTOF(OAM) + 20
    dec [hl]
    ret
.move_down:
    ld a, [STARTOF(OAM) + 20]
    cp 152
    ret nc
    ld hl, STARTOF(OAM) + 12
    inc [hl]
    ld hl, STARTOF(OAM) + 16
    inc [hl]
    ld hl, STARTOF(OAM) + 20
    inc [hl]
    ret

RollAim:
    ldh a, [rDIV]
    ld b, a
    ld a, [wFrameCounter]
    xor a, b
    and a, 1
    ld [wBotAim], a
    ret

Tiles:
    ds 16, 0
TilesEnd:

Paddle01:
    dw `13331000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
PaddleEnd01:

Paddle02:
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
PaddleEnd02:

Paddle03:
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `32223000
    dw `13331000
PaddleEnd03:

Paddle11:
    dw `00013331
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
PaddleEnd11:

Paddle12:
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
PaddleEnd12:

Paddle13:
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00032223
    dw `00013331
PaddleEnd13:

Ball:
    dw `00033000
    dw `00311300
    dw `03111130
    dw `31111113
    dw `31111113
    dw `03111130
    dw `00311300
    dw `00033000
BallEnd:

DigitsTiles:
    ; 0
    db $7E,$00, $66,$00, $66,$00, $66,$00, $66,$00, $66,$00, $7E,$00, $00,$00
    ; 1
    db $18,$00, $38,$00, $18,$00, $18,$00, $18,$00, $18,$00, $7E,$00, $00,$00
    ; 2
    db $7E,$00, $66,$00, $06,$00, $3C,$00, $60,$00, $60,$00, $7E,$00, $00,$00
    ; 3
    db $7E,$00, $06,$00, $06,$00, $3C,$00, $06,$00, $06,$00, $7E,$00, $00,$00
    ; 4
    db $66,$00, $66,$00, $66,$00, $7E,$00, $06,$00, $06,$00, $06,$00, $00,$00
    ; 5
    db $7E,$00, $60,$00, $60,$00, $7E,$00, $06,$00, $06,$00, $7E,$00, $00,$00
    ; 6
    db $7E,$00, $60,$00, $7E,$00, $66,$00, $66,$00, $66,$00, $7E,$00, $00,$00
    ; 7
    db $7E,$00, $66,$00, $06,$00, $0C,$00, $18,$00, $18,$00, $18,$00, $00,$00
    ; 8
    db $7E,$00, $66,$00, $66,$00, $7E,$00, $66,$00, $66,$00, $7E,$00, $00,$00
    ; 9
    db $7E,$00, $66,$00, $66,$00, $7E,$00, $06,$00, $06,$00, $7E,$00, $00,$00
DigitsTilesEnd:

DEF T_G EQU 11
DEF T_B EQU 12
DEF T_P EQU 13
DEF T_O EQU 14
DEF T_N EQU 15
DEF T_S EQU 16
DEF T_T EQU 17
DEF T_A EQU 18
DEF T_R EQU 19
DEF T_E EQU 20
DEF T_X EQU 21
DEF T_I EQU 22
DEF T_Y EQU 23
DEF T_W EQU 24
DEF T_U EQU 25
DEF T_F EQU 26
DEF T_SPACE EQU 0
DEF T_CURSOR EQU 27
DEF T_L EQU 28

MACRO Glyph
    db \1,0, \2,0, \3,0, \4,0, \5,0, \6,0, \7,0, \8,0
ENDM

LettersTiles:
    Glyph $3C,$66,$60,$6E,$66,$66,$3E,$00 ; G
    Glyph $7C,$66,$66,$7C,$66,$66,$7C,$00 ; B
    Glyph $7C,$66,$66,$7C,$60,$60,$60,$00 ; P
    Glyph $3C,$66,$66,$66,$66,$66,$3C,$00 ; O
    Glyph $66,$76,$7E,$7E,$6E,$66,$66,$00 ; N
    Glyph $3E,$60,$60,$3C,$06,$06,$7C,$00 ; S
    Glyph $7E,$18,$18,$18,$18,$18,$18,$00 ; T
    Glyph $3C,$66,$66,$7E,$66,$66,$66,$00 ; A
    Glyph $7C,$66,$66,$7E,$6C,$66,$66,$00 ; R
    Glyph $7E,$60,$60,$7C,$60,$60,$7E,$00 ; E
    Glyph $66,$66,$3C,$18,$3C,$66,$66,$00 ; X
    Glyph $7E,$18,$18,$18,$18,$18,$7E,$00 ; I
    Glyph $66,$66,$3C,$18,$18,$18,$18,$00 ; Y
    Glyph $63,$63,$63,$6B,$7F,$77,$63,$00 ; W
    Glyph $66,$66,$66,$66,$66,$66,$3C,$00 ; U
    Glyph $7E,$60,$60,$6C,$60,$60,$60,$00 ; F
    Glyph $60,$30,$18,$0C,$18,$30,$60,$00 ; cursor
    Glyph $60,$60,$60,$60,$60,$60,$7E,$00 ; L
LetterTitlesEnd:

TitleText: db T_G, T_B, T_P, T_O, T_N, T_G, $FF
PlayText: db T_P, T_L, T_A, T_Y, $FF
ExitText: db T_E, T_X, T_I, T_T, $FF
CreditText: db T_B, T_Y, T_SPACE, T_W, T_U, T_F, T_F, $FF

NoteFreqs:
    dw $060B, $0642, $0672, $0689, $06B2, $06D6, $06F7 ; C4 B4
    dw $0706, $0721, $0739, $0744, $0759, $076B ; C5 A5

WaveData:
    db $01,$23,$45,$67,$89,$AB,$CD,$EF,$FE,$DC,$BA,$98,$76,$54,$32,$10

; NR10, NR11, NR12, NR13, NR14
SfxTable:
    db $00, $80, $A1, $6B, $87 ; move in menu (A5)
    db $00, $80, $C2, $83, $87 ; accept in menu (C6)
    db $00, $80, $A1, $39, $87 ; bounce from paddle (E5)
    db $00, $40, $91, $B2, $86 ; bounce from wall (G4)
    db $1B, $80, $C2, $D6, $86 ; point

MelodyPattern:
    db N_C5, N_E5, N_G5, N_E5, N_C5, N_E5, N_G5, N_REST ; C
    db N_B4, N_D5, N_G5, N_D5, N_B4, N_D5, N_G5, N_REST ; G
    db N_A4, N_C5, N_E5, N_C5, N_A4, N_C5, N_E5, N_REST ; Am
    db N_A4, N_C5, N_F5, N_C5, N_A4, N_C5, N_F5, N_REST ; F

BassPattern:
    db N_C4, N_REST, N_C4, N_REST, N_C4, N_REST, N_C4, N_REST
    db N_G4, N_REST, N_G4, N_REST, N_G4, N_REST, N_G4, N_REST
    db N_A4, N_REST, N_A4, N_REST, N_A4, N_REST, N_A4, N_REST
    db N_F4, N_REST, N_F4, N_REST, N_F4, N_REST, N_F4, N_REST

UpdateScore:
    ; Bot
    ld a, [wPointsCounterBot]
    ld hl, $9800 + 32 * 2 + 7
    call DrawNumber

    ; Player
    ld a, [wPointsCounterPlayer]
    ld hl, $9800 + 32 * 2 + 11
    call DrawNumber
    ret

ClearBG:
    ld hl, $9800
    ld bc, 1024
.loop:
    xor a
    ld [hli], a
    dec bc
    ld a, b
    or a, c
    jr nz, .loop
    ret

InitSound:
    ld a, $80
    ldh [rNR52], a ; sound on
    ld a, $FF
    ldh [rNR51], a ; both speakers
    ld a, $77
    ldh [rNR50], a ; max volume

    ; channel 3
    xor a
    ldh [rNR30], a
    ld hl, $FF30
    ld de, WaveData
    ld b, 16
.wave:
    ld a, [de]
    ld [hli], a
    inc de
    dec b
    jr nz, .wave
    ld a, $80
    ldh [rNR30], a

    ; channel 2
    ld a, $40
    ldh [rNR21], a
    ld a, $81
    ldh [rNR22], a

    xor a
    ld [wMusicPos], a
    ld [wMusicTimer], a
    ret

UpdateMusic:
    ld a, [wMusicTimer]
    or a
    jr z, .next_step
    dec a
    ld [wMusicTimer], a
    ret

.next_step:
    ld a, MUSIC_STEP_FRAMES - 1
    ld [wMusicTimer], a
    ld a, [wMusicPos]
    ld e, a
    ld d, 0

    ; channel 2
    ld hl, MelodyPattern
    add hl, de
    ld a, [hl]
    cp N_REST
    jr z, .bass
    call NoteToFreq
    ld a, l
    ldh [rNR23], a
    ld a, h
    or a, $80
    ldh [rNR24], a
.bass:
    ld hl, BassPattern
    add hl, de
    ld a, [hl]
    cp N_REST
    jr nz, .bass_note
    xor a
    ldh [rNR32], a
    jr .advance
.bass_note:
    call NoteToFreq
    ld a, $20
    ldh [rNR32], a
    ld a, l
    ldh [rNR33], a
    ld a, h
    or a, $80
    ldh [rNR34], a
.advance:
    ld a, e
    inc a
    cp MUSIC_LENGTH
    jr c, .store
    xor a
.store:
    ld [wMusicPos], a
    ret

; @param a: nute numbers
; @ret: value of freq register
NoteToFreq:
    add a, a
    ld c, a
    ld b, 0
    ld hl, NoteFreqs
    add hl, bc
    ld a, [hli]
    ld b, a
    ld h, [hl]
    ld l, b
    ret

; @param a: number of SFX
PlaySfx:
    ld c, a
    add a, a
    add a, a
    add a, c
    ld c, a
    ld b, 0
    ld hl, SfxTable
    add hl, bc
    ld a, [hli]
    ldh [rNR10], a
    ld a, [hli]
    ldh [rNR11], a
    ld a, [hli]
    ldh [rNR12], a
    ld a, [hli]
    ldh [rNR13], a
    ld a, [hl]
    ldh [rNR14], a
    ret

SfxPaddle:
    ld a, SFX_PADDLE
    jp PlaySfx

SfxWall:
    ld a, SFX_WALL
    jp PlaySfx

; @param hl: addres in tilemap
; @param de: text
DrawText:
    ld a, [de]
    cp $FF
    ret z
    ld [hli], a
    inc de
    jr DrawText

; @param a: number to show
; @param hl: addres in titlemap for tens digits
DrawNumber:
    cp 100
    jr c, .under_100
    ld a, 99
.under_100:
    ld b, 0
.tens_loop:
    cp 10
    jr c, .done
    sub 10
    inc b
    jr .tens_loop
.done:
    inc a
    ld c, a
    ld a, b
    inc a
    ld [hli], a
    ld a, c
    ld [hl], a
    ret

; @para de: Source
; @para hl: Destination
; @para bc: Lenght
MemCopy:
    ld a, [de]
    ld [hli], a
    inc de
    dec bc
    ld a, b
    or a, c
    jp nz, MemCopy
    ret


SECTION "Counter", WRAM0
wFrameCounter: db
wBallDirection: db
wPointsCounterPlayer: db
wPointsCounterBot: db
wAISlowMask: db
wAIReactX: db
wDifficulty: db
wMenuSel: db
wBotAim: db
wMusicPos: db
wMusicTimer: db

SECTION "Input Variables", WRAM0
wCurKeys: db
wNewKeys: db