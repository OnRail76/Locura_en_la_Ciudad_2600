#!/usr/bin/env python3
"""Genera gfx.asm (banco 1) y tipos.asm (constantes para los dos bancos).
Sprites en ASCII, de arriba abajo; cada fila = 2 lineas de pantalla y UN color (regla del TIA)."""
W,SK,HA,BL,JE,OR,MI=0x0E,0x3E,0x24,0x86,0x82,0x28,0x0C      # MI: Michi es plateado; ojos azules en OJ
OJ=0x9C
RD,DR,CY,YE,GR,SI,DK,GN,PU=0x42,0x44,0x9A,0x1E,0x06,0x0A,0x04,0xC6,0x66
def S(txt,h):
    o=[]
    for l in txt.strip('\n').split('\n'):
        a,c=l.rsplit(None,1); a=a.strip(); assert len(a)==8,(l,)
        o.append((int(''.join('0' if x=='.' else '1' for x in a),2),eval(c)))
    assert len(o)==h,(txt,len(o)); return o
# ---------------------------------------------------------------- P0 (10 filas)
P0=[('H_A',"""
..####.. HA
..#####. SK
...###.. SK
..####.. BL
.######. BL
#.####.# BL
..####.. BL
..##.##. JE
.##...## JE
.#....#. W"""),('H_B',"""
..####.. HA
..#####. SK
...###.. SK
..####.. BL
.######. BL
.######. BL
..####.. BL
...##... JE
...###.. JE
...##... W"""),('H_J',"""
..####.. HA
..#####. SK
#..###.# SK
########  BL
..####.. BL
..####.. BL
..#####. BL
.##..##. JE
##....## JE
#....... W"""),('H_C',"""
#.####.. HA
#.####.. HA
#..##..# SK
########  BL
..####.# BL
..####.. BL
..####.. BL
..#..##. JE
.##...#. JE
.#...... W"""),('H_X',"""#...#..# DR
.#..#.#. RD
..####.. DR
#.####.# RD
.######. RD
.######. DR
#.####.. RD
..####.# RD
.#.#..#. DR
#...#..# RD"""),('M_A',"""
...####. HA
#..#.### SK
....###. SK
..#####. BL
..###### BL
..####.# BL
...####. BL
..##.##. JE
.##...## JE
.#....#. W"""),('M_B',"""
...####. HA
#..#.### SK
....###. SK
..#####. BL
..#####. BL
..#####. BL
...####. BL
....##.. JE
....###. JE
....##.. W"""),('M_J',"""
...####. HA
#..#.### SK
....###. SK
..###### BL
..####.# BL
..####.. BL
...####. BL
..##.### JE
.##....# JE
.#...... W"""),('M_D',"""
........ HA
........ HA
........ HA
........ HA
...####. HA
#..#.### SK
....###. SK
..###### BL
.####### JE
.##..##. W"""),('E_A',"""
........ W
........ W
######## W
...##... SI
#.#####. GN
##.#..#. MI
######## GN
#.#####. GN
...#.#.. GR
..#####. GR"""),('E_B',"""
........ W
........ W
..####.. SI
...##... SI
..#####. GN
##.#..#. MI
######## GN
..#####. GN
...#.#.. GR
..#####. GR""")]
# ---------------------------------------------------------------- P1 (8 filas; cabeza del dragon 16)
CAR="""
..####.. RD
.#..#.#. W
.#..#.#. W
########  RD
########  RD
########  DR
.##..##. SI
.##..##. SI"""
TAXI="""
...##... W
..####.. YE
.#..#.#. SI
#######. OR
########  OR
#.#.#.## YE
.##..##. SI
.##..##. SI"""
BUS="""
########  CY
#.#.#.## W
#.#.#.## W
########  CY
########  CY
########  CY
.##..##. SI
.##..##. SI"""
FIRE_A="""
........ W
........ W
...#.... 0x3A
.#.##... 0x3A
.####.#. 0x2A
..#####. 0x2C
.######. YE
..####.. W"""
FIRE_B="""
........ W
........ W
....#... 0x3A
...##.#. 0x3A
.#.####. 0x2A
.#####.. 0x2C
.######. YE
..####.. W"""
CAT_A="""
#...#... 0x0A
#####... MI
.#.#.... OJ
#####..# W
.####..# 0x0A
.######. MI
.######. 0x0A
.#.##.#. W"""
CAT_B="""
#...#... 0x0A
#####... MI
.#.#.... OJ
#####.#. W
.#####.. 0x0A
.######. MI
.######. 0x0A
.#.##.#. W"""
HOOK="""
..####.. GR
..####.. DR
...##... SI
...##... SI
...##..# SI
##.....# SI
.##...## SI
..#####. SI"""
HELI="""
######## W
...##... SI
.#####.# GN
.#..#.## GN
######## GN
.#####.# GN
..#.#... GR
.#####.. GR"""
PT_A="""
.....##. PU
....###. PU
#..####. PU
.######. PU
##.##### PU
....###. PU
.....##. PU
........ PU"""
PT_B="""
........ PU
........ PU
#....... PU
.####### PU
##.##### PU
....###. PU
...###.. PU
..##.... PU"""
BOOM="""
#..#..#. RD
.#.##.#. OR
..####.. YE
###..### W
.##..##. W
..####.. YE
.#.##.#. OR
#..#..#. RD"""
HEAD_A="""
.....#.# DR
....#.#. DR
...####. RD
..###### RD
.####### RD
##..#### YE
##..#### YE
######## RD
######## RD
######## RD
#.#.#### W
.####### RD
..###### RD
....#### RD
.....### RD
......## RD"""
HEAD_B="""
.....#.# DR
....#.#. DR
...####. RD
..###### RD
.####### RD
##..#### W
##..#### W
######## RD
######## RD
#.#.#### W
.....### OR
....#### YE
#.#..### OR
.####### W
..###### RD
....#### RD"""
def mir(s): return '\n'.join(l.split()[0][::-1]+' '+l.split()[1] for l in s.strip('\n').split('\n'))
P1=[('CARL',CAR,8),('CARR',mir(CAR),8),('TAXL',TAXI,8),('TAXR',mir(TAXI),8),('BUSL',BUS,8),('BUSR',mir(BUS),8),
 ('FIR',FIRE_A,8),('FI2',FIRE_B,8),('CAT',CAT_A,8),('CA2',CAT_B,8),('HOOK',HOOK,8),('HELI',HELI,8),
 ('PTE',PT_A,8),('PT2',PT_B,8),('BOOM',BOOM,8),('HEA',HEAD_A,16),('HE2',HEAD_B,16)]
# tipos de objeto de P1: (nombre, grafico izq, grafico der, animacion, NUSIZ1)
TY=[('NADA','NUL','NUL',0,0x20),('COCHE','CARL','CARR',0,0x25),('TAXI','TAXL','TAXR',0,0x22),('BUS','BUSL','BUSR',0,0x27),('PAR','CARL','CARR',0,0x24),
 ('FUEGO','FIR','FIR',8,0x20),('MICHI','CAT','CAT',8,0x20),('GANCHO','HOOK','HOOK',0,0x20),('HELI','HELI','HELI',0,0x25),
 ('PTERO','PTE','PTE',8,0x35),('BOOM','BOOM','BOOM',0,0x35),('DRAGON','HEA','HEA',16,0x35),('HUECO','NUL','NUL',0,0x27)]
# ---------------------------------------------------------------- cuerpo del dragon: 8 x 48 pixeles de playfield (x 112..143)
DRAG="""
......#.
.....##.
.....###
....####
#...####
##..####
##.#####
########
########
###.####
###..###
####..##
####..##
#####..#
#####..#
######..
######..
.#####..
.######.
.##.###.
.######.
..######
..##.###
..######
..######
.##..###
.#######
.#######
.##..###
.#######
.######.
###..##.
#######.
#######.
####.##.
#######.
###.###.
###.####
##...###
##...###
##...##.
##...###
.##...##
.##...##
.##...##
###...##
#.#..#.#
........
""".strip().split('\n')
assert len(DRAG)==48,len(DRAG)
pf1r=lambda s:sum(1<<i for i,c in enumerate(s) if c=='#')          # PF1 derecho reflejado: bit 0 a la izquierda
LADa=[0x50,0x50,0x70,0x50]*4; LADb=[0x0A,0x0A,0x0E,0x0A]*4        # x=20 / 128   y   x=32.. / 116
PFC=[0]*80+[pf1r(r) for r in DRAG[::-1]]+[0]*32+LADa+LADb
Z,DRG,LA,LB=0,80,160,176
# ---------------------------------------------------------------- escenarios (zonas)
F1=(0xF0,0xFF,0xFF); DA=(0x30,0xCC,0x33); NO=(0,0,0)
ASF,MED,SID,GOAL=0x00,0xC2,0x04,0x06
lay=[]   # cada uno: fondo inicial, color entre zonas, color en zona, lista (zend, suelo, fondo sig, pfl, pfr)
def road(kinds):
    ze=[66,55,44,33,22,11,0]; c={'G':GOAL,'c':ASF,'M':MED,'S':SID}; o=[]
    for i,k in enumerate(kinds):
        n=kinds[i+1] if i<6 else 'S'
        o.append((ze[i],DA if k=='c' and n=='c' else F1 if i<6 else F1,c[n],Z,Z))
    return (c['G'],0x1A,0x1A,o)
lay+=[road('GcMcMcS'),road('GccMccS'),road('GcccccS')]
def bld(z,bk):   # z: escalera de cada zona ('a','b' izq; 'A','B' der; '-'), suelos
    o=[]
    for i,(l,f) in enumerate(z):
        nx=z[i+1][0] if i<4 else '-'; bot=64-16*(i+1)
        q=lambda s:LA-bot if nx==s[0] else LB-bot if nx==s[1] else 0
        o.append((64-16*i,f,bk[min(i+1,4)],q('ab'),q('AB')))
    return (bk[0],0x08,0x1C,o)
H1=(0xF0,0xFF,0x3F); H2=(0xF0,0xFF,0xF0); H3=(0xF0,0xFF,0xE1); H0=(0xF0,0xFF,0xFF)
bs=[0x80,0x80,0x50,0x40,0x40]
B1=[('a',H3),('B',H1),('a',H2),('B',H3),('a',H0)]
B2=[('-',H0),('A',H2),('b',H3),('A',H1),('a',H0)]
lay+=[bld(B1,bs),bld(B2,[0x00,0x80,0x50,0x40,0x40])]
lay+=[(0x80,0x08,0x08,[(24,NO,0x80,Z,Z)])]
lay+=[(0x50,0,0x28,[(53,NO,0x40,Z,Z),(26,NO,0x42,Z,Z),(0,F1,0,Z,Z)]),(0x50,0x28,0x42,[(0,F1,0,Z,Z)])]
# ---------------------------------------------------------------- salida
o=["; Generado por tools/gen_gfx.py: no editar a mano"]
hx=lambda b:",".join(f"${v&255:02X}" for v in b)
def db(n,b): 
    b=list(b); o.append(n)
    for i in range(0,len(b),16): o.append("        .byte "+hx(b[i:i+16]))
ZE,F0,FA,FB,BK,PL,PR=[],[],[],[],[],[],[]; LO=[]
for b0,cf,cz,zs in lay:
    ZE.append(82);F0.append(0);FA.append(0);FB.append(0);BK.append(b0);PL.append(Z);PR.append(Z)   # entrada -1: centinela + estado inicial
    LO.append(len(ZE))
    if len(zs)==5: PL[-1]=LA-64 if B1 and zs is lay[3][3] else 0
    for z,f,b,l,r in zs: ZE.append(z);F0.append(f[0]);FA.append(f[1]);FB.append(f[2]);BK.append(b);PL.append(l);PR.append(r)
PR[LO[7]-1]=DRG
n=len(ZE); print("entradas de zona",n)
s0=[(a,S(t,10)) for a,t in P0]; s1=[(a,S(t,h)) for a,t,h in P1]
o0={};d0=[];a=72
for nm,s in s0: o0[nm]=a; d0+=[x for x,c in s[::-1]]; a+=10
cl=[]; o0c={}
for nm,s in s0:
    c=[c for x,c in s[::-1]]
    if c not in cl: cl.append(c)
    o0c[nm]=a+0; o0c[nm]=cl.index(c)
base=a; cdat=[x for c in cl for x in c]; assert base+len(cdat)<=256,(base,len(cdat))
o1={};d1=[];a=72
for nm,s in s1: o1[nm]=a; d1+=s[::-1]; a+=len(s)
o1['NUL']=o1['HOOK']; assert a<=256
print("P0",base+len(cdat),"P1",a,"PF",len(PFC))
T={}
def tb(n,v): T[n]=list(v)
tb("ZEND",ZE);tb("FP0",F0);tb("FP1",FA);tb("FP2",FB);tb("ZBK",BK);tb("ZPL",PL);tb("ZPR",PR)
tb("LAYO",LO);tb("LCF",[l[1] for l in lay]);tb("LCZ",[l[2] for l in lay]);tb("LNZ",[len(l[3]) for l in lay])
tb("TYG",[v for t in TY for v in(o1[t[1]],o1[t[2]])]);tb("TYN",[v for t in TY for v in(t[4],t[4])]);tb("TYA",[v for t in TY for v in(t[3],t[3])])
L0=[0x10<<k for k in range(4)]+[0xF0,0,0x40,0xE0,0xF0]; L1=[(0x88>>k) for k in range(4)]+[0xFF,0,0x21,0x73,0xFB]; L2=[(0x11<<k) for k in range(4)]+[0xFF,0,0x42,0xE7,0xF7]
tb("LP0",L0);tb("LP1",L1);tb("LP2",L2);tb("BCO",[0x26]*4+[0x2A,0x80,0x50,0x50,0x50])
tb("BRW",[8,8,7,7,6,6,5,5,5,5,5,5,4,0,1,2,3,0,1,4,5,5])
tb("GAPM",[0]*12+[255]*8+[0]*2)
F=["###|# #|# #|# #|###"," # |## | # | # |###","###|  #|###|#  |###","###|  #| ##|  #|###","# #|# #|###|  #|  #","###|#  |###|  #|###","###|#  |###|# #|###","###|  #|  #| # | # ","###|# #|###|# #|###","###|# #|###|  #|###"]
tb("DIGITS",[int(r.replace('#','1').replace(' ','0'),2)<<3 for q in F for r in q.split('|')[::-1]])
tb("ICOH",[0xFF,0x7E,0x18,0x3C,0x7E,0x7E,0x7E,0x3C]);tb("ICOM",[0x3C,0x7E,0xE7,0xFF,0xDB,0xFF,0xE7,0xC3])
tb("BARM",[0]+[(0xFF<<(8-k))&255 for k in range(1,9)])
tb("P0GT",list(o0.values()));tb("P0CT",[base+10*o0c[n] for n in o0])      # grafico y color de cada pose
# se rellenan los huecos de las paginas de sprites con tablas (nunca cruzan pagina)
def fill(room):
    for n in sorted(T,key=lambda n:-len(T[n])):
        if len(T[n])<=room: db(n,T.pop(n)); room-=len(o_last[0])
    return room
o_last=[None]
_db=db
def db(n,b): o_last[0]=list(b); _db(n,b)
def page(name,data,n):
    o.append("        ALIGN 256"); o.append(name); r=fill(72); o.append(f"        ds {name}+72-*"); _db(name+"D",data); return fill(256-72-len(data)),r
print(page("P0S_G",d0+cdat,0),page("P1S_G",[g for g,c in d1],0),page("P1S_C",[c for g,c in d1],0))
o.append("        ALIGN 256"); _db("PFCOL",PFC); print(fill(256-len(PFC)))
o.append("        ALIGN 256"); print("cola",fill(150))
rest=["; Generado por tools/gen_gfx.py: tablas sueltas"]; o,pag=rest,o
for n in sorted(T,key=lambda n:-len(T[n])):
    v=T.pop(n); o.append(f'        IF ((. & $FF) + {len(v)}) > 256\n        ALIGN 256\n        ENDIF'); _db(n,v)
open('tablas.asm','w').write("\n".join(o)+"\n"); o=pag
open('gfx.asm','w').write("\n".join(o)+"\n")
c=["; Generado por tools/gen_gfx.py"]
c+=[f"{k} = {i}" for i,k in enumerate(o0)]+[f"T_{t[0]} = {2*i}" for i,t in enumerate(TY)]
open('tipos.asm','w').write("\n".join(c)+"\n")
