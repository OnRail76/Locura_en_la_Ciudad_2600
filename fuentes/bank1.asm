; ------------------------------------------------------------
; BANCO 1: cuadro de juego
;   Kernel de zonas: cada zona recoloca P1 y dibuja su suelo.
;   Fila = 2 lineas: P0 y P1 con color por fila, M0/M1/BL de altura
;   variable (mascara) y PF1 izquierdo y derecho independientes.
; ------------------------------------------------------------
        SUBROUTINE
Text48b1 stx t1
        sta WSYNC
        ldx #11
.w      dex
        bne .w
        nop
        nop
        nop
.tl     lda t1                  ; 76 ciclos exactos por linea
        lsr
        tay
        lda (sp),y
        sta GRP0
        lda (sp+2),y
        sta GRP1
        lda (sp+4),y
        sta GRP0
        lda (sp+6),y
        sta t2
        lda (sp+8),y
        tax
        lda (sp+10),y
        tay
        lda t2
        sta GRP1
        stx GRP0
        sty GRP1
        sta GRP0
        dec t1
        bpl .tl
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        rts
        MAC LINE1               ; 75 ciclos con WSYNC. A=GRP1, X=color de P0, C=1
        sta GRP1
        lda bwm
        sax COLUP0
        and t1
        sta COLUP1
        lda (pfl),y
        sta PF1
        ldx #ENABL
        txs
        tya
        sbc bly
        and blm
        php
        lda (pfr),y
        sta PF1
        sec
        tya
        sbc m1y
        and m1m
        php
        sec
        tya
        sbc m0y
        and m0m
        php
        ENDM
        MAC HERO                ; SkipDraw de P0: A=grafico, X=color
        lda #HH-1
        dcp p0d
        bcs .dr
        lda #0
        ldx lascol
        jmp .w
.dr     lda (p0c),y
        tax
        lda (p0g),y
.w      sta GRP0
        ENDM
; ============ kernel de 2 lineas ============
        SUBROUTINE
KRow    sta WSYNC
        LINE1
        sta WSYNC
        lda (pfl),y
        sta PF1
        HERO
        lda p1h
        dcp p1d
        bcs .dr1
        lda (pfr),y
        sta PF1
        lda m1col
        sta t1
        lda #0
        beq .w1
.dr1    lda (pfr),y
        sta PF1
        lda (p1c),y
        sta t1
        lda (p1g),y
.w1     dey
        cpy zend
        bne KRow
; ---- cambio de zona: filas A, B, C. Suelo, color de fondo y P1 nuevo
        SUBROUTINE
KGap    sta WSYNC               ; A, linea 1
        LINE1
        sta WSYNC               ; A, linea 2: empieza el suelo (76)
        ldx zn
        lda pfcF
        sta COLUPF
        lda FP0,x
        sta PF0
        lda FP1,x
        sta PF1
        lda FP2,x
        sta PF2
        HERO
        stx t3
        ldx zn
        lda ZBK,x
        and bwm
        sta t4
        dey
        sta WSYNC               ; B, linea 1 (76)
        tya
        bmi .end
        lda #0
        sta GRP1
        lda bwm
        and t3
        sta COLUP0
        lda #HH-1               ; HERO, con el salto de salida en medio
        dcp p0d
        bcs .dr
        lda #0
        ldx lascol
        jmp .w
.end    jmp KEnd
.dr     lda (p0c),y
        tax
        lda (p0g),y
.w      sta GRP0
        stx t3
        dey
        ldx zi
        inc zi
        lda z_lo,x
        sta p1g
        sta p1c
        lda z_d,x
        sta p1d
        sta WSYNC               ; B, linea 2: coloca P1
        ldx zi
        lda z_pos-1,x
        sta HMP1
        and #15
        tax
.pz     dex
        bne .pz
        sta RESP1
        sta WSYNC               ; C, linea 1: fin del suelo
        sta HMOVE
        lda t4
        sta COLUBK
        lda #0
        sta GRP1
        sta PF0
        sta PF1
        sta PF2
        lda bwm
        and t3
        sta COLUP0
        sec
        tya
        sbc m0y
        and m0m
        ldx #ENAM0
        txs
        php
        ldx zi
        lda zt-1,x
        tax
        lda TYN,x
        sta NUSIZ1
        sta WSYNC               ; C, linea 2
        ldx zn
        lda ZEND+1,x
        sta zend
        lda ZPL,x
        sta pfl
        lda ZPR,x
        sta pfr
        inc zn
        lda pfcZ
        sta COLUPF
        HERO
        dey
        lda #0
        jmp (kvec)
; ============ fase 3: viga de celosia, hueco (P1) y ciudad al fondo ============
        SUBROUTINE
BRow    sta WSYNC
        sta GRP1
        lda bwm
        sax COLUP0
        lda bcol
        sta COLUPF
        lda bp0
        sta PF0
        lda bp1
        sta PF1
        ldx btyp
        lda LP2,x
        sta PF2
        lda BRW,y
        cmp #4
        bcs .s
        adc bph
        and #3
.s      sta btyp
        tax
        lda LP0,x
        sta bp0
        lda BCO,x
        and bwm
        sta bcol
        sta WSYNC
        lda LP1,x
        sta bp1
        HERO
        lda #$80                ; el hueco es P1 del color del cielo
        and bwm
        sta COLUP1
        lda #0
        sta ENAM1
        sta ENAM0
        sta ENABL
        lda GAPM,y
        and gapg
        dey
        bpl BRow
        sta WSYNC
        jmp KEnd
        SUBROUTINE
GameLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #46                 ; 38 lineas de calculo
        sta WSYNC
        ldx #0
        stx VSYNC
        sta TIM64T
        inc frame
        lda rnd
        lsr
        bcc .nx
        eor #$B4
.nx     sta rnd
        jsr AddPts
; --- marcador (P0,P1) y M0, M1, BL
        lda #59
        ldx #0
        jsr PosX
        lda #67
        inx
        jsr PosX
        lda m0x
        inx
        jsr PosX
        lda m1x
        inx
        jsr PosX
        lda blx
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        lda #>DIGITS
        ldx #11
.hi     sta sp,x
        dex
        dex
        bpl .hi
        ldx #0
        stx t1
        ldy #0
.dg     ldx t1
        lda score,x
        pha
        lsr
        lsr
        lsr
        lsr
        tax
        lda Mul5,x
        sta sp,y
        pla
        and #15
        tax
        lda Mul5,x
        sta sp+2,y
        iny
        iny
        iny
        iny
        inc t1
        cpy #12
        bne .dg
        sta HMCLR
; --- interruptor COLOR / BN
        lda #$FF
        ldx SWCHB
        stx t1
        tax
        lda t1
        and #8
        bne .col
        ldx #$0F
.col    stx bwm
; --- escenario
        ldx phase
        lda LayI,x
        clc
        adc sub
        tay                     ; numero de escenario
        sty t4
        lda LCF,y
        and bwm
        sta pfcF
        lda LCZ,y
        and bwm
        sta pfcZ
        ldx LAYO,y
        stx zn
        ldx LNZ,y
        stx t3                  ; zonas
        ldx phase
        lda PM1M,x
        sta m1m
        lda PBLM,x
        sta blm
        lda PM1C,x
        sta m1col
        lda PLAS,x
        sta lascol
        lda #7
        sta p1h
        lda #<KRow
        sta kvec
        lda #>KRow
        sta kvec+1
        cpy #7
        bne .nb
        lda #15                 ; dragon: 16 filas
        sta p1h
        jsr HpBar
.nb
; --- heroe
        ldx hg
        lda P0GT,x
        sec
        sbc hy
        sta p0lo
        lda #PR
        sec
        sbc hy
        ldy inv
        beq .vis
        ldy dying
        bne .vis
        pha
        lda frame
        and #4
        tay
        pla
        cpy #0
        beq .vis
        lda #200
.vis    sta p0d
        lda hx
        jsr Calc
        sta p0pos
; --- objetos de P1 por zona
        ldx t3
        dex
        lda zn
        clc
        adc t3
        tay                     ; Y = zn de la zona X, mas uno
.zl     dey
        sty t2
        lda zx,x
        jsr Calc
        sta z_pos,x
        ldy zt,x
        lda frame
        and #8
        beq .fa
        lda TYA,y
.fa     clc
        adc TYG,y
        sta z_lo,x              ; de momento, el grafico
        lda #200
        sta z_d,x
        lda phase
        cmp #2
        bcs .yo
        lda #0
        beq .yy
.yo     lda zf,x
.yy     sta t1
        lda t4
        cmp #7
        bne .nd
        lda t1                  ; cabeza del dragon sobre el cuerpo
        clc
        adc #27
        sta t1
.nd     cpy #T_COCHE            ; tipo NADA: invisible
        bcc .zn
        cpy #T_HUECO
        bcs .zn
        ldy t2
        lda ZEND,y
        sec                     ; +1
        adc t1
        sta t1                  ; fila de abajo
        lda ZEND-1,y
        sbc #1                  ; C=0 aqui: resta 2
        sec
        sbc t1
        sta z_d,x
        lda z_lo,x
        sec
        sbc t1
        sta z_lo,x
.zn     ldy t2
        dex
        bpl .zl
; --- fase 3: viga
        ldx phase
        cpx #2
        bne .nobeam
        lda #<BRow
        sta kvec
        lda #>BRow
        sta kvec+1
        lda #5
        sta btyp
        lda #0
        sta bp0
        sta bp1
        lda pfcZ
        sta bcol
        lda m1v
        sta bph
        jsr Gap
.nobeam
        lda t4                  ; el cuerpo del dragon sube y baja con zf
        cmp #7
        bne .ndr
        lda #<PFCOL+80
        sec
        sbc zf
        .byte $2C
.ndr    lda #0
        sta t4                  ; pfr de la primera zona
        lda #0
        sta CTRLPF
        sta REFP0
        sta REFP1
        sta GRP0
        sta GRP1
        sta PF0
        sta PF1
        sta PF2
        sta COLUBK
        lda #1
        sta VDELP0
        sta VDELP1
        lda #$33
        sta NUSIZ0
        sta NUSIZ1
        lda #$1C
        and bwm
        sta COLUP0
        sta COLUP1
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
; ======== 192 lineas visibles ========
        sta WSYNC
        ldx #9
        jsr Text48b1
; ---- entre marcador y juego: coloca P0 y P1 y prepara punteros
        lda #0
        sta VDELP1
        lda p0pos
        sta HMP0
        and #15
        tax
        sta WSYNC
        nop
        nop
        nop
        nop
        nop
        nop
        nop
.p0     dex
        bne .p0
        sta RESP0
        sta WSYNC
        lda z_pos
        sta HMP1
        and #15
        tax
        nop
        nop
.p1     dex
        bne .p1
        sta RESP1
        sta WSYNC
        sta HMOVE
        lda #>P0S_G
        sta p0g+1
        lda #>P0S_G
        sta p0c+1
        lda #>P1S_G
        sta p1g+1
        lda #>P1S_C
        sta p1c+1
        lda #>PFCOL
        sta pfl+1
        sta pfr+1
        sta HMCLR
        lda p0lo
        sta p0g
        ldx hg
        lda P0CT,x
        sec
        sbc hy
        sta p0c
        lda z_lo
        sta p1g
        sta p1c
        sta WSYNC
        ldx zn
        lda ZPL-1,x
        sta pfl
        lda t4
        bne .dr
        lda ZPR-1,x
.dr     sta pfr
        lda z_d
        sta p1d
        lda ZEND,x
        sta zend
        lda #1
        sta zi
        ldy phase
        lda PNU0,y
        sta NUSIZ0
        lda PCTR,y
        sta CTRLPF
        ldy zt
        lda TYN,y
        sta NUSIZ1
        sta WSYNC
        lda hface
        sta REFP0
        lda ZBK-1,x
        and bwm
        tax
        lda flash               ; destello
        and #4
        beq .nf
        ldx #$64                ; violeta oscuro a proposito: nada de fogonazos blancos
.nf
        lda pfcZ
        sta CXCLR
        ldy m1col
        sty t1
        sta WSYNC
        stx COLUBK
        sta COLUPF
        ldy #PR-1
        ldx lascol
        lda #0
        sec
        jmp KRow

        SUBROUTINE
KEnd    ldx #$FF                ; ---- fin de la zona de juego
        txs
        lda #0
        sta GRP0
        sta GRP1
        sta GRP0
        sta ENAM0
        sta ENAM1
        sta ENABL
        sta WSYNC
        sta PF0
        sta PF1
        sta PF2
        sta COLUBK
        ldx phase
        lda PanC,x
        and bwm
        sta COLUPF
        lda #0
        sta VDELP0
        sta REFP0
        sta NUSIZ1
        lda #1
        sta CTRLPF
        lda #10
        ldx #0
        jsr PosX
        lda #140
        inx
        jsr PosX
        sta WSYNC
        sta HMOVE
        ldx lives
        lda LifeN,x
        sta NUSIZ0
        lda #$3E
        and bwm
        sta COLUP0
        ldy #$02                ; Michi: apagado mientras espera, plateado a salvo
        ldx phase
        cpx #2
        bcc .mg
        ldy #$0C
.mg     tya
        and bwm
        sta COLUP1
        ldx bar
        lda BARM,x
        sta t1
        ldx #7
.pl     sta WSYNC
        lda ICOH,x
        ldy lives
        cpy #2
        bcs .li
        lda #0
.li     sta GRP0
        lda ICOM,x
        sta GRP1
        lda t1
        cpx #1
        bcc .ba
        cpx #7
        bne .bb
.ba     lda #0
.bb     sta PF2
        dex
        bpl .pl
        sta WSYNC
        lda #0
        sta GRP0
        sta GRP1
        sta PF2
; ---- overscan
        lda #2
        sta WSYNC
        sta VBLANK
        lda #29                 ; vence a mitad de linea: siempre 262
        sta WSYNC
        sta WSYNC
        sta TIM64T
        jsr Sound
        lda phase
        bne .nc
        jsr Cars
.nc     jsr CallLogic
EnGame  lda req                 ; empezar fase (1) o reaparecer (2)
        beq .osw
        jsr DoReq
        lda #0
        sta req
.osw    lda state
        cmp #ST_PLAY
        beq .os2
.os1    lda INTIM
        bne .os1
        jmp GoScreen
.os2    lda INTIM
        bne .os2
        jmp GameLoop

        SUBROUTINE
PosX    sec
        sta WSYNC
.l      sbc #15
        bcs .l
        eor #7
        asl
        asl
        asl
        asl
        sta HMP0,x
        sta RESP0,x
        rts
; ============ inicio de fase, tramo o pantalla ============
        SUBROUTINE
DoReq   lsr
        bcs InitPh
        jmp Coloca
InitPh  lda #0
        ldx #2
.z      sta zf,x
        sta zt+3,x
        sta zt+4,x
        sta zt,x
        dex
        bpl .z
        sta flash
        sta dying
        sta tm3
        lda #$FC
        sta m0m
        lda #8
        sta bar
        lda #1
        sta hold
        lda phase
        cmp #2
        bcs .p34
        asl                     ; fases 1 y 2: tabla de objetos
        adc phase               ; 0 o 3
        adc sub
        tay
        lda ZInO,y
        tay
        ldx #0
.c      lda ZInT,y
        sta zt,x
        lda ZInX,x
        sta zx,x
        iny
        inx
        cpx #7
        bne .c
        lda phase
        bne .noh
        ldx sub                 ; barra: tramos que faltan
        lda TrBar,x
        sta bar
        lda loopn               ; bucles altos: mas coches
        beq .noh
        ldx #5
.mc     lda zt,x
        and #$FE
        cmp #T_COCHE
        bne .mn
        lda zt,x
        clc
        adc #T_PAR-T_COCHE
        sta zt,x
.mn     dex
        bne .mc
.noh    jmp Coloca
.p34    cmp #3
        beq .p4
        lda #T_HUECO
        sta zt+1
        lda #0
        sta bar
        jmp Coloca
.p4     lda sub
        bne .boss
        sta bar
        lda #40
        sta zf
        lda #90
        sta zf+1
        lda #130
        sta zf+2
        jmp Coloca
.boss   lda #T_DRAGON
        sta zt
        lda #96
        sta zx
        lda #16
        sta zf
        ldx loopn
        lda DrHp,x
        sta hp
        lda #100
        sta tm1
        asl
        sta tm2
        ldx #1
        lda #FX_ROAR
        sta sfx+1
        lda #0
        sta sfxt+1
        SUBROUTINE              ; coloca al heroe tras morir o empezar
Coloca lda #OFF
        sta m0y
        sta m1y
        sta bly
        lda #70
        sta inv
        asl                     ; respiro antes del primer peligro
        sta tm1
        sta tm2
        lda #3                  ; margen antes de mirar si hay suelo
        sta hvy
        lda #0
        sta hf
        sta hst
        sta hface
        sta spr
        ldx phase
        lda RsX,x
        sta hx
        lda RsY,x
        sta hy
        lda RsG,x
        sta hg
        cpx #1
        bne .n2
        lda #8                  ; edificio: vuelve a la planta donde estaba
        sta bar
        lda req
        lsr
        bcs .new
        ldx hz
        lda FloorB,x
        sta hy
        lda #40                 ; lejos del ascensor y de los huecos
        sta hx
        rts
.new    lda #4
        sta hz
        rts
.n2     cpx #2
        bne .r
        lda #0
        sta zx+1
        sta zt
        lda #90
        sta tm1
        lda #220
        sta tm2
.r      rts

ZInO    .byte 0,7,14,21,26
ZInT    .byte 0,T_TAXI,0,T_BUS+1,0,T_COCHE,0
        .byte 0,T_COCHE,T_TAXI+1,0,T_BUS,T_COCHE+1,0
        .byte 0,T_TAXI,T_BUS,T_COCHE+1,T_TAXI+1,T_COCHE,0
        .byte T_FUEGO,T_FUEGO+1,T_FUEGO,T_FUEGO+1,0
        .byte T_MICHI,T_FUEGO,T_FUEGO+1,T_FUEGO,T_FUEGO+1,0,0
ZInX    .byte 40,60,110,90,120,20,0
TrBar   .byte 2,5,8
RsX     .byte 76,110,36,20
RsY     .byte 1,1,21,36
RsG     .byte H_A,H_A,M_A,E_A
DrHp    .byte 12,16,20,24
FloorB   .byte 65,49,33,17,1
; Y = suceso; puntos segun el bucle (respeta X)
        SUBROUTINE
AddPts  ldy pts
        beq .z
        dey
        tya
        clc
        adc loopn
        tay
        sed
        clc
        lda score+2
        adc PtLo,y
        sta score+2
        lda score+1
        adc PtHi,y
        sta score+1
        bcc .nc
        lda score
        adc #0
        sta score
        lda lives               ; vida extra cada 10.000
        cmp #5
        bcs .nc
        inc lives
.nc     cld
        lda #0
        sta pts
.z      rts

; tramos 200/300 (+bucle), tramo 500, Michi 1.000, salto 100, Pterodactylus 150/300, dragon 3.000
PtHi    .byte $02,$03,$04,$06,$10,$05,$07,$11,$16,$10,$15,$22,$33,$01,$01,$02,$03,$01,$03,$06,$12,$24,$30,$30,$30,$30
PtLo    .byte $00,$00,$50,$75,$10,$00,$50,$25,$90,$00,$00,$50,$75,$00,$50,$25,$40,$50,$00,$00,$00,$00,$00,$00,$00,$00
; barra del dragon: hp*2/3
        SUBROUTINE
HpBar   lda hp
        asl
        clc
        adc #2
        ldx #0
.l      sec
        sbc #3
        bcc .e
        inx
        bne .l
.e      cpx #9
        bcc .k
        ldx #8
.k      stx bar
        rts
; ---- trafico de la fase 1 (se llama antes de la logica)
        SUBROUTINE
; maniobra: un carril frena hasta pararse, arranca, se pasa de velocidad y vuelve a la suya.
; tm1 = reloj (activa por debajo de 128), tm2 = carril. Velocidades en 1/16 de pixel.
Cars    dec tm1
        bne .go
.pick   lda frame               ; carril 1-5
        lsr
        lda rnd
        and #3
        adc #1
        sta tm2
        ldx loopn
        lda PanT,x
        sta tm1
.go     ldy tm1
        cpy #127
        beq .horn
        cpy #64
        bne .noh
.horn   ldx tm2                 ; claxon al frenar y al arrancar
        cpx #6
        bcs .noh
        lda zt,x
        beq .noh
        lda sfx
        bne .noh
        lda #FX_HORN
        sta sfx
.noh    lda #0
        cpy #128
        bcs .d
        tya
        and #63                 ; rampa 0-31-0
        cmp #32
        bcc .a
        eor #63
.a      cpy #64
        bcs .br
        lsr                     ; acelera hasta +15
        bpl .d
.br     eor #$FF                ; frena hasta -32
.d      sta t3
        ldx #5
.lane   lda zt,x
        beq .nx
        lda sub                 ; velocidad del carril
        asl
        asl
        asl
        stx t1
        clc
        adc t1
        tay
        lda LSpd,y
        asl
        asl
        clc
        adc loopn
        tay
        lda SpdC,y
        cpx tm2
        bne .n
        clc
        adc t3
        bpl .n
        lda #0
.n      clc                     ; cada carril acumula su fraccion: avance regular
        adc cacc,x
        tay
        and #15
        sta cacc,x
        tya
        lsr
        lsr
        lsr
        lsr
        sta t2
        lda zt,x
        lsr
        lda zx,x
        bcs .rt
        sec
        sbc t2
        bcs .st
        adc #160
        bcs .st
.rt     clc
        adc t2
        cmp #160
        bcc .st
        sbc #160
.st     sta zx,x
.nx     dex
        bne .lane
        rts
PanT    .byte 240,215,190,170
LSpd    .byte 0,2,0,1,0,1,0,0
        .byte 0,3,1,0,1,2,0,0
        .byte 0,4,1,2,1,3
SpdC    .byte 8,12,16,20, 12,16,20,24, 16,20,24,32, 20,24,32,40, 24,32,40,48
; x (0-159) -> HM en el nibble alto y vueltas en el bajo
CALK    = 6
        SUBROUTINE
Calc    clc
        adc #CALK
        cmp #CALK+159
        bcc .k
        sbc #160
.k      cmp #15                 ; RESP1 en el borrado sale 3 pixeles a la derecha
        bcs .k2
        sbc #2
.k2     ldy #0
        sec
.l      iny
        sbc #15
        bcs .l
        eor #7
        asl
        asl
        asl
        asl
        sty t1
        ora t1
        rts
; hueco de la viga: zx+1 = posicion + 32 (0 = no hay)
        SUBROUTINE
Gap     lda #0
        sta gapg
        lda zx+1
        beq .p                  ; sin hueco: posicion valida igualmente
        cmp #32
        bcs .in
        ; sale por la izquierda: n = pixeles/4 que quedan, pegados al borde
        clc
        adc #3
        lsr
        lsr
        tax
        lda #0
.gl     dex
        bmi .gs
        sec
        ror
        bne .gl
.gs     sta gapg
        lda #0
        beq .p
.in     sbc #32
        cmp #128
        bcc .full
        pha
        sec                     ; entra por la derecha
        sbc #124
        lsr
        lsr
        tax
        lda #$FF
.gr     dex
        bmi .gt
        asl
        bne .gr
.gt     sta gapg
        pla
        jmp .p
.full   ldx #$FF
        stx gapg
.p      jsr Calc
        sta z_pos+1
.r      rts
Mul5    .byte 0,5,10,15,20,25,30,35,40,45
LayI    .byte 0,3,5,6
PM1M    .byte $FE,$FC,$FC,$FE   ; altura de M1: -, -, Michi, fuego
PBLM    .byte $FE,$FE,$C0,$FC   ; altura de la bola: -, chispa, cable, meteorito
PM1C    .byte $1E,$0E,$0C,$2A
PLAS    .byte $42,$44,$0E,$1E   ; color de M0: charco, ascensor, rayo, bala
PNU0    .byte $30,$30,$10,$20   ; tamano de M0
PCTR    .byte $31,$21,$00,$31   ; reflejado y tamano de la bola
PanC    .byte $1A,$42,$9A,$44
LifeN   .byte 0,0,0,1,3,3
; marcador a la RAM de textos, para GAME OVER
        SUBROUTINE
Digits  ldx #29
        ldy #2
.b      lda score,y
        pha
        jsr .dg
        pla
        lsr
        lsr
        lsr
        lsr
        jsr .dg
        dey
        bpl .b
        rts
.dg     sty t1
        and #15
        tay
        lda Mul5,y
        clc
        adc #4
        tay
        lda #5
        sta t2
.r      lda DIGITS,y
        sta buf,x
        dey
        dex
        dec t2
        bne .r
        ldy t1
        rts
        SUBROUTINE
Sound   lda state
        cmp #ST_OVER
        bne .go
        jsr Digits
.go     ldx #1
.ch     ldy sfx,x
        beq .nx
        lda FxC,y
        sta AUDC0,x
        lda sfxt,x
        bne .ya
        lda FxL,y
        sta sfxt,x
.ya
        and FxM,y               ; vibracion
        clc
        adc FxF,y
        sta t1
        lda FxL,y               ; barrido: base + tiempo/4 * delta
        sec
        sbc sfxt,x
        lsr
        lsr
        sta t2
        lda FxD,y
        beq .nd
        bmi .dn
        lda t1
        clc
        adc t2
        jmp .sf
.dn     lda t1
        sec
        sbc t2
        jmp .sf
.nd     lda t1
.sf     sta AUDF0,x
        lda sfxt,x
        lsr
        cmp #14
        bcc .v
        lda #14
.v      sta AUDV0,x
        dec sfxt,x
        bne .nx
        lda #0
        sta sfx,x
        sta AUDV0,x
.nx     dex
        bpl .ch
; musica en el canal 1
        dec mtm
        bpl .env
        ldx phase
        lda Tempo,x
        sta mtm
        inc mstep
.env    lda sfx+1
        bne .r
        ldx state
        lda SngS,x
        cpx #ST_PLAY
        bne .sg
        ldx phase
        lda SngP,x
        cpx #3
        bne .sg
        ldy sub
        beq .sg
        lda #48
.sg     sta t1
        lda mstep
        and #15
        ora t1
        tay
        lda Songs,y
        beq .q
        ldx #6                  ; bajo
        asl
        bpl .bs
        ldx #12                 ; melodia
.bs     lsr
        and #31
        sta AUDF1
        stx AUDC1
        lda mtm
        clc
        adc #2
        cmp #8
        bcc .q
        lda #7
.q      sta AUDV1
.r      rts

;       fase   -    paso gun  hit  zap  jump run  horn boom good dead rumb thun roar meow
FxC     .byte 0,     1,   8,   4,   8,   4,   8,   6,   8,   4,   7,   3,   3,   3,   4
FxF     .byte 0,     8,   4,   10,  2,   24,  10,  10,  12,  16,  12,  28,  28,  20,  13
FxM     .byte 0,     0,   0,   3,   1,   0,   3,   4,   7,   4,   3,   3,   3,   7,   0
FxD     .byte 0,     0,   0,   1,   0,   $FF, 0,   0,   1,   $FF, 1,   0,   0,   1,   1
FxL     .byte 0,     4,   7,   12,  24,  28,  14,  30,  26,  40,  50,  44,  44,  90,  34
Tempo   .byte 7,8,6,6
SngS    .byte 64,64,0,0,80
SngP    .byte 0,16,32,16
; 0 silencio; bajo = F; melodia = 64+F
Songs   .byte 23,0,23,0,23,23,0,26, 19,0,19,0,20,20,0,23
        .byte 29,0,0,29,0,0,27,0, 29,0,0,31,0,0,24,0
        .byte 15,15,0,15,18,0,15,0, 19,19,0,19,23,0,20,0
        .byte 31,0,31,29,31,0,27,0, 31,0,31,29,24,24,26,26
        .byte 64+19,0,64+19,64+17,64+15,0,64+17,0, 64+19,0,64+23,0,64+25,0,0,0
        .byte 64+15,0,64+17,0,64+19,0,64+23,0, 64+29,0,0,0,0,0,0,0
        include "tablas.asm"
        include "gfx.asm"
