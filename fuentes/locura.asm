; ============================================================
; LOCURA EN LA CIUDAD  -  Atari 2600, 8 KB F8, NTSC
;   banco 0: pantallas de texto, logica de las 4 fases y sonido
;   banco 1: cuadro de juego (kernel de zonas), graficos y escenarios
; ============================================================
        processor 6502
        include "vcs.h"
        include "tipos.asm"

PR      = 80            ; filas de la zona de juego (2 lineas cada una)
HH      = 10            ; filas del heroe
; estados
ST_TITLE = 0
ST_INTRO = 1
ST_PLAY  = 2
ST_OVER  = 3
ST_DAWN  = 4
; efectos canal 0
FX_STEP  = 1
FX_GUN   = 2
FX_HIT   = 3
FX_ZAP   = 4
FX_JUMP  = 5
FX_RUN   = 6
FX_HORN  = 7
FX_BOOM  = 8
FX_GOOD  = 9
FX_DEAD  = 10
; efectos canal 1
FX_RUMB  = 11
FX_THUN  = 12
FX_ROAR  = 13
FX_MEOW  = 14

        SEG.U vars
        ORG $80
frame   ds 1
rnd     ds 1
state   ds 1
stmr    ds 1
phase   ds 1            ; 0-3
sub     ds 1            ; tramo / pantalla / oleada-jefe
loopn   ds 1            ; bucle, 0-3 (3 = Apocalipsis)
lives   ds 1
score   ds 3            ; BCD, byte alto primero
bar     ds 1            ; barra central del panel, 0-8
hold    ds 1            ; boton pulsado
dying   ds 1
inv     ds 1
hx      ds 1
hy      ds 1            ; fila del dato de abajo
hvy     ds 1            ; velocidad vertical en 1/16 de fila
hf      ds 1            ; fraccion
hst     ds 1            ; 0 suelo, 1 aire, 2 escalera
hz      ds 1            ; planta del edificio
blx     ds 1
cacc    = hvy-1         ; fase 1: fraccion de pixel de los carriles 1-5
hg      ds 1            ; sprite
hface   ds 1            ; REFP0
spr     ds 1            ; sprint
m0x     ds 1
m0y     ds 1
m1x     ds 1
m1y     ds 1
m1v     ds 1
bly     ds 1
m0m     ds 1            ; mascaras de altura
zx      ds 7            ; objeto de P1 de cada zona
zt      ds 7
zf      ds 3
tm1     ds 1
tm2     ds 1
tm3     ds 1
hp      ds 1
flash   ds 1
sfx     ds 2
sfxt    ds 2
mstep   ds 1
mtm     ds 1
swsel   ds 1
; --- kernel / punteros de texto (compartidos)
sp      ds 12
p0g     = sp
p0c     = sp+2
p1g     = sp+4
p1c     = sp+6
pfl     = sp+8
pfr     = sp+10
p0d     ds 1
p1d     ds 1
p1h     ds 1
t1      ds 1
t2      ds 1
t3      ds 1
t4      ds 1
m1m     ds 1
req     ds 1
pts     ds 1
blm     ds 1
zend    ds 1
zn      ds 1
bwm     ds 1
buf                             ; 30 bytes para montar textos
zi      ds 1
lascol  ds 1
m1col   ds 1
kvec    ds 2
pfcF    ds 1
pfcZ    ds 1
p0lo    ds 1
p0pos   ds 1
z_lo    ds 7
z_d     ds 7
z_pos   ds 7
btyp    = z_d+6         ; viga de la fase 3
gapg    = z_d+5
bph     = z_d+4         ; desplazamiento de la celosia
bp0     = z_lo+4
bp1     = z_lo+5
bcol    = z_lo+6
FINRAM
        ECHO "RAM usada:",(FINRAM-$80)d," libres para pila:",($100-FINRAM)d

        MAC COMMON              ; identico en los dos bancos
        RORG $FFC0
Reset   sei
        cld
        ldx #$FF
        txs
        sta $FFF8
        jmp Boot
CallLogic
        sta $FFF8
        jsr Logic
        sta $FFF9
        rts
CallSound
        sta $FFF9
        jsr Sound
        sta $FFF8
        rts
GoGame  sta $FFF9
        jmp EnGame
GoScreen
        sta $FFF8
        jmp ScreenLoop
        ENDM

        SEG code
        ORG $1000
        RORG $F000
        include "bank0.asm"
        ECHO "Banco 0 libre:",($FFC0-*)d
        ORG $1FC0
        COMMON
        ORG $1FFC
        RORG $FFFC
        .word Reset,Reset

        ORG $2000
        RORG $F000
        include "bank1.asm"
        ECHO "Banco 1 libre:",($FFC0-*)d
        ORG $2FC0
        RORG $FFC0
        sei
        cld
        ldx #$FF
        txs
        sta $FFF8
        jmp Boot
        sta $FFF8
        jsr Logic
        sta $FFF9
        rts
        sta $FFF9
        jsr Sound
        sta $FFF8
        rts
        sta $FFF9
        jmp EnGame
        sta $FFF8
        jmp ScreenLoop
        ORG $2FFC
        RORG $FFFC
        .word Reset,Reset
