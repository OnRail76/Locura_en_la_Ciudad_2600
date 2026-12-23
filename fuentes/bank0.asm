RP      SET 0
; ------------------------------------------------------------
; BANCO 0: pantallas, logica y sonido
; ------------------------------------------------------------
OFF     = 150           ; fila de los objetos escondidos
        include "dibujos.asm"
        SUBROUTINE
Boot    ldx #0
        txa
.clr    sta 0,x
        inx
        bne .clr
        lda #$A7
        sta rnd
        jmp ScreenLoop
; ============ pantallas de texto ============
        SUBROUTINE
ScreenLoop
        lda #2
        sta WSYNC
        sta VBLANK
        sta VSYNC
        sta WSYNC
        sta WSYNC
        lda #43
        sta WSYNC
        ldx #0
        stx VSYNC
        sta TIM64T
        inc frame
        jsr Rand
        lda #59
        ldx #0
        jsr Pos0
        lda #67
        inx
        jsr Pos0
        sta WSYNC
        sta HMOVE
        lda #3
        sta NUSIZ0
        sta NUSIZ1
        sta VDELP0
        sta VDELP1
        jsr CallSound
        jsr ScrLogic
        sta HMCLR
        ldy #$FF                ; interruptor COLOR / BN
        lda SWCHB
        and #8
        bne .col
        ldy #$0F
.col    sty bwm
.vbw    lda INTIM
        bne .vbw
        sta WSYNC
        sta VBLANK
        lda #230
        sta TIM64T
; lista: lineas de espera, texto, color, fondo
        ldx state
        lda ScrTab,x
        sta zn
.item   ldx zn
        ldy List,x
        bne .it2
        jmp .done
.it2
        lda List+3,x
        cmp #1                  ; 1 = color de la fase
        bne .nb
        ldx phase
        lda IntB,x
.nb     and bwm
        sta WSYNC
        sta COLUBK
.wait   sta WSYNC
        dey
        bne .wait
        ldx zn
        lda List+1,x
        cmp #$FE
        beq .nextj              ; solo una franja
        cmp #$F8
        bcc .nmap
        jmp .map
.nmap
        cmp #$F4
        bcs .tit
        cmp #$F0
        bcc .str
        asl                     ; $F0-$F2: textos de la fase
        asl
        and #$0F
        adc phase               ; C=1: suma 1
        tax
        lda IntT-1,x
        bcc .str                ; siempre
.nextj  jmp .next
.tit    cmp #$F5                ; $F5: lo que ya hay en la RAM (marcador)
        beq .prs
        lda frame               ; $F4: PULSA FUEGO alterna con la dificultad
        and #$40
        beq .pul
        lda swsel
        lsr
        lda #TXNOR
        bcc .str
        lda #TXAPO
        .byte $2C
.pul    lda #TXPUL
.str    tay                     ; ---- monta el texto en RAM: 6 columnas de 5 filas
        ldx #29
        lda #0
.c      sta buf,x
        dex
        bpl .c
        lda #$F0
        sta t2
        inx
.ch     lda STR,y
        sty t1
        pha
        and #$7F
        tay
        REPEAT 5
        lda FONT+RP,y
        and t2
        ora buf+RP,x
        sta buf+RP,x
RP      SET RP+1
        REPEND
        lda t2                  ; segundo caracter de la misma columna
        eor #$FF
        sta t2
        bpl .nxc
        txa
        clc
        adc #5
        tax
.nxc    ldy t1
        iny
        pla
        bpl .ch
.prs    ldx #10                 ; punteros a la RAM
        lda #buf+25
        ldy #0
.pr     sty sp+1,x
        sta sp,x
        sec
        sbc #5
        dex
        dex
        bpl .pr
        ldy #9
        bne .draw
.map    and #3                  ; ---- dibujo de la ROM
        asl
        asl
        asl
        tay
        ldx #10
.pt     lda BMT,y
        sta sp+1,x
        dex
        dex
        bpl .pt
        ldx #0
.pl     lda BMT+1,y
        sta sp,x
        iny
        inx
        inx
        cpx #12
        bne .pl
        lda BMT+1,y
        tay
.draw   sta WSYNC
        ldx zn
        lda List+2,x
        and bwm
        sta COLUP0
        sta COLUP1
        tya
        tax
        jsr Text48
.next   lda zn
        clc
        adc #4
        sta zn
        jmp .item
.done   sta WSYNC
        lda List+1,x            ; ultima franja
        and bwm
        sta COLUBK
.vw     lda INTIM
        bne .vw
        ldx #2
        sta WSYNC
        stx VBLANK
        lda #32                 ; vence a mitad de linea: siempre 262
        sta WSYNC
        sta WSYNC
        sta TIM64T
        lda state
        cmp #ST_PLAY
        bne .osw
        jmp GoGame
.osw    lda INTIM
        bne .osw
        jmp ScreenLoop

        SUBROUTINE
Rand    lda rnd
        lsr
        bcc .nx
        eor #$B4
.nx     sta rnd
        rts
        SUBROUTINE
Pos0    sec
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

; ---- logica de las pantallas
        SUBROUTINE
ScrLogic
        lda SWCHB
        lsr
        bcc NewGame             ; RESET
        lsr
        bcs .nosel              ; SELECT: Normal / Apocalipsis
        lda swsel
        bmi .sel
        eor #1
        ora #$80
        sta swsel
        lda #ST_TITLE
        sta state
.sel    jmp .cont
.nosel  lda swsel
        and #1
        sta swsel
.cont   lda stmr
        beq .ready
        dec stmr
        rts
.ready  ldx state
        cpx #ST_INTRO
        bne .btn
        lda #ST_PLAY
        sta state
        jmp ReqIni
.btn    cpx #ST_OVER
        bne .b1
        inc m1v                 ; y a los 5 segundos, solo al titulo
        beq .tit
.b1     lda INPT4
        bmi .up
        lda hold                ; hay que soltar antes el boton
        bne .rt
        cpx #ST_TITLE
        beq NewGame
        cpx #ST_DAWN
        beq .loop
.tit    lda #ST_TITLE
        sta state
        sta stmr
        inc hold
        rts
.up     lda #0
        sta hold
.rt     rts
.loop   lda loopn
        cmp #3
        bcs .l3
        inc loopn
.l3     lda #0
        beq ToPhase
NewGame ldx #0
        stx score
        stx score+1
        stx score+2
        stx sfx
        stx sfx+1
        lda swsel
        and #1
        beq .n
        lda #3                  ; Apocalipsis: dificultad del bucle 4
.n      sta loopn
        lda #4
        sta lives
        txa
; A = fase nueva
ToPhase sta phase
        lda #0
        sta sub
        sta mstep
        sta hst
        lda #ST_INTRO
        sta state
        lda #170
        sta stmr
        lda #ST_INTRO           ; marca de tramo sin morir
        sta m1v
        ldx phase
        cpx #2
        bne .r
        ldx #1
        lda #FX_MEOW
        jmp PlayX
.r      rts

        SUBROUTINE              ; lo hace el banco 1 al empezar el cuadro
ReqIni  lda #1
        sta req
        rts

; ============ logica de un cuadro ============
        SUBROUTINE
Logic
        lda SWCHB
        lsr
        bcs .norst
        jmp NewGame
.norst  lsr
        bcs .nos
        lda #ST_TITLE
        sta state
        lda #20
        sta stmr
        rts
.nos    lda flash
        beq .f0
        dec flash
.f0     lda inv
        beq .f1
        dec inv
.f1     lda dying
        beq .alive
        cmp #1
        bne .dd
        lda lives
        beq .over
        dec lives
        beq .over
        lda #2
        sta req
        lsr
        lsr
        sta dying
        rts
.dd     dec dying
.alive  lda SWCHA
        eor #$FF
        sta t4                  ; mando: 1 = pulsado
        ldx #0
        lda dying
        beq .ctl
        lda #H_X
        sta hg
        stx t4
        inx
.ctl    lda INPT4               ; t3 = 1 si el boton se acaba de pulsar
        asl
        lda #0
        rol
        eor #1
        tay                     ; Y = 1 pulsado
        eor hold
        sty hold
        and hold
        cpx #0
        beq .bk
        lda #0
        sta hold
.bk     sta t3
        ldx phase
        beq .j1
        dex
        beq .j2
        dex
        beq .j3
        jmp Phase4
.j1     jmp Phase1
.j2     jmp Phase2
.j3     jmp Phase3
.over   lda #ST_OVER
        sta state
        lda #0
        sta m1v
        lda #60                 ; un segundo sin hacer caso al boton
        sta stmr
        sta hold
.ov     rts

; ============ FASE 1: carretera ============
        SUBROUTINE
Phase1
; heroe
.hero   lda dying
        beq .al
        rts
.al     bit CXPPMM
        bpl .ok
        lda inv
        bne .ok
        lda hx                  ; atropello: charco persistente
        clc
        adc #4
        sta m0x
        lda hy
        sta m0y
        lda #$FC
        sta m0m
        lda #0
        sta m1v                 ; adios al bonus sin morir
        jmp Die
.ok     lda spr                 ; sprint: 20 cuadros, luego descanso
        beq .can
        dec spr
        bne .sp
.can    lda t3
        beq .sp
        lda #70
        sta spr
        ldx #0
        lda #FX_RUN
        jsr PlayX
.sp     ldx #1
        lda spr
        cmp #50
        bcc .s1
        inx
.s1     stx t2                  ; pixeles por cuadro
        jsr MoveX
        lda frame               ; en vertical, media fila
        lsr
        bcs .goal
        lda t4
        and #$10
        beq .nu
        lda hy
        adc t2
        sta hy
.nu     lda t4
        and #$20
        beq .goal
        lda hy
        sec
        sbc t2
        beq .low
        bcs .sd
.low    lda #1
.sd     sta hy
.goal   jsr Walk
        lda hy
        cmp #68
        bcc .r
        ldy sub                 ; tramo superado
        iny
        cpy #3
        bne .t3
        ldy #6
.t3     sty pts
        lda #FX_GOOD
        ldx #0
        jsr PlayX
        inc sub
        lda sub
        cmp #3
        beq .end
        jmp ReqIni
.end    lda m1v                 ; sin morir: +500 (500 + 500 = fila de 1.000)
        beq .nb
        lda #10
        sta pts
.nb     lda #1
        jmp ToPhase
.r      rts

; ============ FASE 2: edificio ============
        SUBROUTINE
Phase2  ldx #4                  ; llamas
.fl     lda zt,x
        and #$FE
        cmp #T_FUEGO
        bne .nf
        txa
        lsr                     ; las plantas pares, mas deprisa
        lda loopn
        rol
        tay
        lda FlSpd,y
        jsr Step
        lda zt,x
        lsr
        lda zx,x
        bcs .rt
        sbc t2                  ; C=0: resta uno mas, compensa la vuelta
        clc
        adc #1
        cmp #16
        bcs .fs
        bcc .turn
.rt     clc
        adc t2
        cmp #137
        bcc .fs
.turn   lda zt,x
        eor #1
        sta zt,x
        jmp .nf
.fs     sta zx,x
.nf     dex
        bpl .fl
; ascensor: M0. tm1 cuenta la espera; colgado tiembla y luego cae
        lda #80
        sta m0x
        lda #$F8
        sta m0m
        lda tm1
        beq .fall
        dec tm1
        cmp #46
        bcs .spark
        lda #71
        sta m0y
        lda tm1
        and #2
        lsr
        adc #79
        sta m0x
        lda tm1
        cmp #44
        bne .spark
        ldx #1
        lda #FX_RUMB
        jsr PlayX
        jmp .spark
.fall   dec m0y
        lda loopn
        beq .f1
        lda frame
        lsr
        bcc .f1
        dec m0y
.f1     lda m0y
        cmp #3
        bcs .spark
        lda #OFF
        sta m0y
        jsr Rand
        ora #128
        sta tm1
        ldx #0
        lda #FX_BOOM
        jsr PlayX
; chispas de los cables: bola
.spark  lda tm2
        beq .drop
        dec tm2
        cmp #54
        bcs .fire
        cmp #53
        bne .bl
        lda hz                  ; planta y sitio: cerca del heroe, nunca en una escalera
        sta m1v
        jsr Rand
        and #63
        sbc #32
        clc
        adc hx
        cmp #52
        bcs .x1
        lda #52
.x1     cmp #104
        bcc .x2
        lda #104
.x2     sta m1x
        lda #FX_ZAP
        jsr PlayX
.bl     ldy #OFF                ; casi un segundo chisporroteando en el techo
        lda tm2
        and #4
        bne .st                 ; termina encendida, y desde ahi cae
        ldx m1v
        lda Floor,x
        adc #9
        tay
        bne .st
.drop   ldy m1y                 ; cae a media fila por cuadro
        lda frame
        lsr
        bcc .fire
        dey
        tya
        ldx m1v
        cmp Floor,x
        bne .st
        ldy loopn
        lda SpkT,y
        sta tm2
        ldy #OFF
.st     sty m1y
; el incendio avanza
.fire   lda dying
        beq .al
        rts
.al     lda loopn
        cmp #2
        bcs .fst
        lda frame
        lsr
        bcs .nt
.fst    dec tm3
        bne .nt
        dec bar
        bne .nt
        jmp Die
.nt
; golpes
        lda inv
        bne .safe
        bit CXM0P
        bvs .die                ; ascensor
        lda tm2                 ; chispa: solo mata al caer
        bne .noz
        bit CXM1P
        bmi .die
.noz
        ldx hz                  ; llama: solo la de esta planta y con caja menor que el dibujo
        lda zt,x
        and #$FE
        cmp #T_FUEGO
        bne .safe
        jsr Near                ; A = distancia + 10
        sbc #4                  ; C=0 si esta cerca: resta 5
        cmp #11
        bcs .safe
        lda hy
        sec
        sbc Floor,x
        cmp #5
        bcs .safe
.die    jmp Die
.safe
; Michi en la azotea
        lda sub
        beq .nomi
        lda hz
        bne .nomi
        ldx #0
        jsr Near
        bcs .nomi
        lda #10
        sta pts
        lda #2
        jmp ToPhase
.nomi   lda t3                  ; el boton se recuerda 8 cuadros
        beq .nbu
        lda #8
        sta spr
.nbu    lda spr
        beq .nsp
        dec spr
.nsp    ldx hst
        beq .ground
        dex
        beq .air
        jmp .climb
.ground jsr Hole
        bcc .hole
        lda #5                  ; cuadros de gracia para saltar pasado el borde
        sta hvy
        bne .walk
.hole   dec hvy
        bne .walk
        inc hz
        lda #1
        sta hst
        lda #0
        sta hf
        lda #-6
        sta hvy
        rts
.walk   jsr MoveX1
        jsr Walk
        lda spr
        beq .nj
        lda #17                 ; salto
        sta hvy
        lda #1
        sta hst
        lda #0
        sta hf
        sta spr
        ldx #0
        lda #FX_JUMP
        jmp PlayX
.nj     lda t4
        and #$10
        beq .nup
        ldx hz
        jsr OnLad
        bcs .nup
        lda #2
        sta hst
        lda t1
        sta hx
        rts
.nup    lda t4
        and #$20
        beq .r
        ldx hz
        cpx #4
        beq .r
        inx
        jsr OnLad
        bcs .r
        inc hz
        lda #2
        sta hst
        lda t1
        sta hx
.r      rts
.air    jsr MoveX1
        lda #H_J
        sta hg
        jsr Fall
        lda hvy
        bpl .r
        ldx hz
        lda hy
        cmp Floor,x
        beq .land
        bcs .r
.land   lda Floor,x
        sta hy
        lda #0
        sta hst
        lda #2
        sta hvy
        rts
.climb  lda #H_C
        sta hg
        lda hy
        and #4
        asl
        sta hface
        lda frame
        and #1
        bne .r2
        lda t4
        and #$10
        beq .cd
        inc hy
        ldx hz
        beq .top
        lda hy
        cmp Floor-1,x
        bcc .r2
        dec hz
        jmp .gr
.top    lda hy                  ; sale por arriba: pantalla siguiente
        cmp #70
        bcc .r2
        inc sub
        jmp ReqIni
.cd     lda t4
        and #$20
        beq .r2
        dec hy
        ldx hz
        lda hy
        cmp Floor,x
        beq .gr
        bcs .r2
.gr     ldx hz
        lda Floor,x
        sta hy
        lda #0
        sta hst
        lda #2
        sta hvy
.r2     rts

; ============ FASE 3: gruas ============
        SUBROUTINE
Phase3  ldx loopn
        lda ScrS,x
        jsr Step                ; t2 = avance de este cuadro
        lda t2
        pha
        clc
        adc tm3                 ; fase de la celosia, 4 px por paso
        sta tm3
        lsr
        lsr
        eor #3                  ; al reves: la viga corre hacia la izquierda
        and #3
        sta m1v
        lda #$C0
        sta m0m
; distancia: 8 tramos
        inc hp
        lda hp
        cmp #230
        bcc .nd
        lda #0
        sta hp
        lda bar
        cmp #8
        bcs .nd
        inc bar
.nd
; hueco
        lda zx+1
        beq .newg
        sec
        sbc t2
        beq .gout
        bcs .gst
.gout   lda dying
        bne .g0
        lda #14                  ; hueco superado
        sta pts
.g0     jsr Rand
        and #31
        adc #8
        sta tm1
        lda #0
.gst    sta zx+1
        jmp .hook
.newg   lda tm1
        beq .gg
        dec tm1
        jmp .hook
.gg     lda bar
        cmp #8
        bcs .hook
        lda zt
        beq .gok
        lda zx                  ; lejos del gancho
        cmp #92
        bcs .hook
.gok    lda #192
        sta zx+1
; gancho, o el helicoptero al final
.hook   lda zt
        bne .hmove
        lda bar
        beq .hend               ; primer tramo sin ganchos
        cmp #8
        beq .heli
        lda zx+1
        beq .hsp
        cmp #124
        bcs .hend
.hsp    lda frame
        and #127
        bne .hend
        lda #T_GANCHO
        sta zt
        lda #146
        sta zx
        sta zx+2
        jsr Rand
        and #1
        tax
        lda HkY,x
        sta zf
        jmp .hend
.heli   lda zx+1
        bne .hend
        lda #T_HELI
        sta zt
        lda #140
        sta zx
        lda #4
        sta zf
        bne .hend
.hmove  cmp #T_HELI
        bne .hk
        lda zx                  ; el helicoptero espera sobre la viga
        cmp #92
        beq .hend
        dec zx
        jmp .hend
.hk     lda zx+2                ; posicion sin balanceo: avanza con la viga
        sec
        sbc t2
        cmp #8
        bcs .hon
        lda #0
        sta zt
        beq .hs
.hon    sta zx+2
        lda frame               ; balanceo suave: 6 px a cada lado en 2 segundos
        lsr
        lsr
        tay
        and #15
        tax
        tya
        and #16
        beq .hr
        lda zx+2
        sec
        sbc Swing,x
        bcs .hs
.hr     lda zx+2
        clc
        adc Swing,x
.hs     sta zx
.hend   lda #OFF                ; cable = bola, del gancho hacia arriba
        ldx zt
        cpx #T_GANCHO
        bne .cb
        lda zx
        adc #7
        sta blx
        lda zf
        adc #32
.cb     sta bly
; rayos
        lda tm2
        bne .tc
        ldx loopn
        lda RayT,x
        sta tm2
.tc     dec tm2
        ldy #OFF
        lda tm2
        cmp #44
        bne .t1
        lda #30                 ; aviso: destellos
        sta flash
        lda rnd
        and #31
        clc
        adc hx
        sec
        sbc #2
        sta m0x
        ldx #1
        lda #FX_THUN
        jsr PlayX
        ldy #OFF
.t1     lda tm2
        cmp #44
        bcs .t9
        cmp #12
        bcc .strike
        and #4                  ; chispazo en la nube: aqui va a caer
        beq .t9
        lda #$FC
        sta m0m
        ldy #72
        bne .t9
.strike lda frame
        and #1
        asl
        adc m0x
        sbc #0
        sta m0x
        ldy #21
.t9     sty m0y
        pla
        sta t2
        lda dying
        beq .al
        lda #OFF
        sta m1y
        rts
.al     lda inv
        bne .nohit
        bit CXM0P
        bvc .nr
        lda tm2
        cmp #12
        bcc .die
.nr     bit CXPPMM
        bpl .nohit
        lda zt
        cmp #T_HELI
        beq .board
.die    jmp Die
.board  lda #10
        sta pts
        ldx #0
        lda #FX_GOOD
        jsr PlayX
        lda #3
        jmp ToPhase
.nohit  bit CXPPMM              ; al helicoptero se sube tambien parpadeando
        bpl .nb
        lda zt
        cmp #T_HELI
        beq .board
.nb     jsr MoveX1
        lda #0
        sta hface
        lda hx
        cmp #100
        bcc .xl
        lda #100
        sta hx
.xl     lda hst
        bne .air
        jsr OverGap
        bcs .solid
        lda #1                  ; se cae
        sta hst
        lda #-6
        sta hvy
        lda #0
        sta hf
        beq .michi
.solid  ldx #M_A
        lda frame
        and #4
        beq .wa
        ldx #M_B
.wa     lda t4
        and #$20
        beq .st
        ldx #M_D
.st     stx hg
        lda t3
        beq .michi
        lda #18
        sta hvy
        lda #1
        sta hst
        ldx #0
        stx hf
        lda #FX_JUMP
        jsr PlayX
        jmp .michi
.air    ldx #M_J
        stx hg
        jsr Fall
        lda hvy
        bpl .michi
        lda hy
        cmp #22
        bcs .michi
        cmp #17
        bcc .deep
        jsr OverGap
        bcc .michi
        lda #21
        sta hy
        lda #0
        sta hst
        beq .michi
.deep   cmp #4
        bcs .michi
        lda #1
        sta hy
        jmp Die
.michi  lda hx                  ; Michi asoma de la mochila: M1 plateado
        clc
        adc #4                  ; los misiles salen 4 pixeles antes que P0
        sta m1x
        lda hy
        clc
        adc #4
        ldx hg
        cpx #M_D
        bne .mi
        sbc #3
.mi     sta m1y
        rts
; C=0 si los pies estan sobre el hueco
OverGap lda hx                  ; centro del heroe + 32
        clc
        adc #34                 ; 3 pixeles de perdon en cada borde
        sec
        sbc zx+1
        cmp #26
        rts

; ============ FASE 4: cielos en llamas ============
        SUBROUTINE
Phase4  lda #$FE
        sta m0m
        lda dying
        bne .world
.al     ldx #E_A
        lda frame
        and #2
        beq .g
        ldx #E_B
.g      stx hg
        jsr MoveX1
        lda #0
        sta hface
        lda hx
        cmp #84
        bcc .hxk
        lda #84
        sta hx
.hxk    lda frame
        and #3
        beq .vy                 ; 3/4 de fila por cuadro
        lda t4
        and #$10
        beq .nu
        lda hy
        cmp #68
        bcs .nu
        inc hy
.nu     lda t4
        and #$20
        beq .vy
        lda hy
        cmp #2
        bcc .vy
        dec hy
.vy     lda hold                ; ametralladora
        beq .world
        lda m0y
        cmp #OFF
        bne .world
        lda hx
        clc
        adc #12
        sta m0x
        lda hy
        adc #3
        sta m0y
        ldx #0
        lda #FX_GUN
        jsr PlayX
.world  lda m0y
        cmp #OFF
        beq .nob
        lda m0x
        clc
        adc #7
        cmp #150
        bcs .boff
        sta m0x
        bcc .nob
.boff   lda #OFF
        sta m0y
.nob
; fuego enemigo: M1 y bola
        lda m1y
        cmp #OFF
        beq .nm1
        lda m1x
        ldx loopn
        sec
        sbc ShS,x
        cmp #4
        bcc .m1o
        sta m1x
        lda frame
        lsr
        bcc .nm1
        lda m1y
        clc
        adc m1v
        beq .m1o
        cmp #78
        bcs .m1o
        sta m1y
        bcc .nm1
.m1o    lda #OFF
        sta m1y
.nm1    lda bly
        cmp #OFF
        beq .nbl
        dec blx
        lda frame
        lsr
        bcc .bl1
        dec blx
        dec bly
        beq .blo
.bl1    lda blx
        cmp #6
        bcs .nbl
.blo    lda #OFF
        sta bly
.nbl
; golpes al helicoptero
        lda dying
        ora inv
        bne .safe
        bit CXPPMM
        bpl .c1
        lda sub
        bne .cr
        jsr GetZ
        lda zt,x
        cmp #T_BOOM
        beq .c1
.cr     jmp Die
.c1     bit CXM1P
        bpl .c2
        lda m1y
        cmp #OFF
        bne .cr
.c2     bit CXP0FB
        bvs .cr
.safe   lda sub
        beq .waves
        jmp Boss
; ---- oleadas de Pterodactylus
.waves  lda m0y
        cmp #OFF
        beq .nk
        bit CXM0P
        bpl .nk
        clc                     ; zona de la bala
        adc #1
        jsr GetZ2
        lda zt,x
        cmp #T_PTERO
        bne .nk
        ldy #18
        lda zf,x
        cmp #14
        bne .low
        iny                     ; antes de picar: el doble
.low    sty pts
        lda #T_BOOM
        sta zt,x
        lda #OFF
        sta m0y
        ldx #0
        lda #FX_BOOM
        jsr PlayX
.nk     ldx #2
.en     lda zt,x
        beq .wait
        cmp #T_BOOM
        bne .fly
        lda frame
        and #15
        bne .nxt
.gone   lda #0
        sta zt,x
        jsr Rand
        and #31
        ldy loopn
        adc PtT,y
        sta zf,x
        bne .nxt
.wait   dec zf,x
        bne .nxt
        lda #1                  ; no aparecen mas si la barra esta llena
        sta zf,x
        lda bar
        cmp #8
        bcs .nxt
        lda #T_PTERO
        sta zt,x
        lda #142
        sta zx,x
        lda #14
        sta zf,x
        bne .nxt
.fly    ldy loopn
        lda PtS,y
        jsr Step
        lda zx,x
        sec
        sbc t2
        cmp #5
        bcc .gone
        sta zx,x
        sbc hx                  ; pica al acercarse
        cmp #58
        bcs .nxt
        lda frame
        and #1
        bne .nxt
        lda zf,x
        beq .nxt
        dec zf,x
        cmp #8
        bne .nxt
        lda m1y                 ; y escupe a mitad del picado
        cmp #OFF
        bne .nxt
        lda zx,x
        sta m1x
        lda ZB4,x
        clc
        adc #11
        sta m1y
        lda #0
        sta m1v
.nxt    dex
        bpl .en
        inc tm3
        bne .r
        lda bar
        cmp #8
        beq .tob
        inc bar
        rts
.tob    inc sub                 ; aparece el Gran Dragon
        lda #60
        sta flash
        jmp ReqIni
.r      rts

; ---- jefe
        SUBROUTINE
Boss    lda hp
        bne .alive
        ldx loopn               ; 3.000 puntos, 1, 2, 4 u 8 veces
        lda tm1
        cmp BoPt,x
        bcc .np
        lda #23
        sta pts
.np
        lda frame               ; agonia
        and #15
        bne .n1
        ldx #0
        lda #FX_BOOM
        jsr PlayX
.n1     lda frame
        and #8
        bne .bm
        lda #T_BOOM
        .byte $2C
.bm     lda #T_DRAGON
        sta zt
        lda frame
        and #7
        bne .n2
        lda zf
        beq .n2
        dec zf
.n2     dec tm1
        bne .r
        lda #ST_DAWN
        sta state
        lda #150
        sta stmr
        sta hold
        ldx #1
        lda #FX_MEOW
        jmp PlayX
.r      rts
.alive  lda hst                 ; tras un impacto, 3/4 de segundo sin efecto
        beq .imp
        dec hst
        bne .nh
.imp    lda m0y                 ; impactos en cabeza o pecho
        cmp #OFF
        beq .nh
        bit CXM0P
        bmi .hit
        bit CXM0FB
        bpl .nh
.hit    lda #OFF
        sta m0y
        lda #45
        sta hst
        dec hp
        ldx #0
        lda #FX_HIT
        jsr PlayX
        lda hp
        bne .nh
        lda #OFF
        sta m1y
        sta bly
        lda #150
        sta tm1
        sta inv
        ldx #1
        lda #FX_ROAR
        jsr PlayX
        rts
.nh
; persigue al helicoptero (la cabeza esta 28 filas sobre zf)
        lda frame
        and #3
        bne .nm
        lda hy
        sec
        sbc #32
        bcs .p
        lda #0
.p      cmp #32
        bcc .p2
        lda #32
.p2     cmp zf
        beq .nm
        bcc .dn
        inc zf
        inc zf
.dn     dec zf
; rafagas de fuego
.nm     dec tm1
        bne .nt
        ldx loopn
        lda DrF,x
        sta tm1
.nt     lda #T_DRAGON
        ldx hst
        cpx #38                 ; fogonazo del impacto
        bcc .fg
        lda #T_BOOM
.fg     sta zt
        ldx tm1
        cpx #10
        bne .met
        lda m1y
        cmp #OFF
        bne .met
        lda #92
        sta m1x
        lda zf
        clc
        adc #33
        sta m1y
        ldx #0                  ; apunta: arriba, recto o abajo
        lda hy
        adc #4
        sec
        sbc m1y
        bcs .up
        cmp #$FA
        bcs .sv
        dex
        bne .sv
.up     cmp #6
        bcc .sv
        inx
.sv     stx m1v
        ldx #1
        lda #FX_THUN
        jsr PlayX
; meteoritos
.met    lda tm2
        beq .dr
        dec tm2
        rts
.dr     lda bly
        cmp #OFF
        bne .r2
        ldx loopn
        lda DrM,x
        sta tm2
        jsr Rand
        and #31
        adc #104
        sta blx
        lda #74
        sta bly
.r2     rts

; ============ utilidades ============
; zona de la fase 4 que ocupa el heroe (X)
        SUBROUTINE
GetZ    lda hy
        clc
        adc #5
GetZ2   ldx #0
        cmp #52
        bcs .r
        inx
        cmp #25
        bcs .r
        inx
.r      rts
; velocidad en 1/8 de pixel -> t2 = pixeles de este cuadro (respeta X)
        SUBROUTINE
Step    sta t1
        lsr
        lsr
        lsr
        sta t2
        lda t1
        and #7
        sta t1
        lda frame               ; reparto regular
        and #7
        tay
        lda Dith,y
        cmp t1
        bcs .n
        inc t2
.n      rts
; mueve hx t2 pixeles
        SUBROUTINE
MoveX1  lda #1
        sta t2
MoveX   lda t4
        bpl .nr
        lda #0
        sta hface
        lda hx
        clc
        adc t2
        cmp #148
        bcc .s1
        lda #148
.s1     sta hx
.nr     bit t4
        bvc .nl
        lda #8
        sta hface
        lda hx
        sec
        sbc t2
        cmp #8
        bcs .s2
        lda #8
.s2     sta hx
.nl     rts
; anda: anima si hay direccion pulsada
        SUBROUTINE
Walk    ldx #H_A
        lda t4
        and #$F0
        beq .w
        lda frame
        and #8
        beq .w
        ldx #H_B
.w      stx hg
        rts
; gravedad: 1/16 de fila
        SUBROUTINE
Fall    lda hvy
        cmp #-24
        beq .m
        dec hvy
.m      lda hf
        clc
        adc hvy
        pha
        and #15
        sta hf
        pla
        ldx #4
.s      cmp #$80
        ror
        dex
        bne .s
        clc
        adc hy
        sta hy
        rts
; C=0 si el heroe esta a menos de 11 px del objeto X
        SUBROUTINE
Near    lda hx
        sec
        sbc zx,x
        clc
        adc #10
        cmp #21
        rts
; escalera de la planta X: t1 = su x, C=0 si el heroe la tiene delante
        SUBROUTINE
LadX    lda sub
        beq .s0
        txa
        clc
        adc #5
        tax
.s0     lda LadT,x
        sta t1
        rts
; C=0 si el heroe tiene un hueco debajo: su centro, plegado por la simetria del suelo
        SUBROUTINE
Hole    ldx hz
        jsr LadX
        lda hx
        clc
        adc #4
        cmp #80
        bcc .a
        eor #$FF
        adc #159
.a      sec
        sbc HolT,x
        cmp #14
        rts
        SUBROUTINE
OnLad   jsr LadX
        lda hx
        sec
        sbc t1
        clc
        adc #5
        cmp #11
        rts
        SUBROUTINE
Die     lda inv
        ora dying
        bne .r
        lda #70
        sta dying
        lda #0
        sta hst
        lda #OFF
        sta m1y
        ldx #0
        lda #FX_DEAD
        jmp PlayX
.r      rts
; ============ sonido ============
        SUBROUTINE              ; A = efecto (11 o mas: canal 1); manda el numero mayor; respeta X
PlayX   cmp #11
        bcs .c1
        cmp sfx
        bcc .r
        sta sfx
        lda #0
        sta sfxt
.r      rts
.c1     cmp sfx+1
        bcc .r
        sta sfx+1
        lda #0
        sta sfxt+1
        rts

; ============ datos ============
Dith    .byte 0,4,2,6,1,5,3,7
Floor   .byte 65,49,33,17,1
LadT    .byte 22,118,22,118,22, 0,130,34,130,22
HolT    .byte 53,73,49,53,200, 200,49,53,73,200
FlSpd   .byte 3,4,4,6,6,8,7,10
SpkT    .byte 240,160,120,90
ScrS    .byte 11,16,20,24
Swing   .byte 0,1,2,3,4,5,6,6,6,6,6,5,4,3,2,1
HkY     .byte 3,14
RayT    .byte 230,170,130,105
PtS     .byte 9,12,16,20
PtT     .byte 40,28,16,8
ShS     .byte 2,2,3,3
ZB4     .byte 54,27,1
BoPt    .byte 150,149,147,143
DrF     .byte 80,62,48,40
DrM     .byte 90,62,42,28
ScrTab  .byte LTit-List,LInt-List,0,LOve-List,LDaw-List
IntT    .byte TXF1,TXF2,TXF3,TXF4, TXN1,TXN2,TXN3,TXN4, TXESP,TXESP,TXMIA,TXMIA
IntB    .byte $50,$40,$82,$42
; lineas, texto, color, fondo ... 0, fondo final
List
LTit    .byte 6,$F8,$00,$54
        .byte 3,$FE,0,$42
        .byte 3,$FA,$1E,$42
        .byte 3,$FE,0,$36
        .byte 3,TXELC,$0E,$36
        .byte 3,$FE,0,$28
        .byte 3,$FE,0,$1C
        .byte 3,$F4,$0E,$00
        .byte 0,$00
LInt    .byte 4,$F0,$1E,$00
        .byte 2,$F1,$0E,$00
        .byte 1,$FE,0,1
        .byte 2,$F9,$0C,1
        .byte 2,$F2,$1C,1
        .byte 0,$00
LOve    .byte 20,$F5,$1C,$00
        .byte 8,TXGO,$46,$00
        .byte 4,$F9,$0C,$00
        .byte 2,$F2,$1C,$00
        .byte 0,$00
LDaw    .byte 10,$FE,0,$60
        .byte 4,TXAMA,$1E,$52
        .byte 7,$FE,0,$44
        .byte 7,$FE,0,$36
        .byte 5,$FE,0,$28
        .byte 2,$F9,$20,$1A
        .byte 2,TXTU,$0E,$22
        .byte 0,$00
        include "text.asm"
