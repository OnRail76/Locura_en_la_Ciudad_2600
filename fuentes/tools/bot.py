"""Jugador automatico: lee la RAM y devuelve los mandos de cada cuadro."""
LAD=[[22,118,22,118,22],[0,130,34,130,22]]; FLOOR=[65,49,33,17,1]
HOLES=[[(52,67),(92,107)],[(72,87)],[(48,63),(96,111)],[(52,67),(92,107)],[]],[[],[(48,63),(96,111)],[(52,67),(92,107)],[(72,87)],[]]
W={2:16,4:40,6:32,8:80}
def near(a,b): d=abs(a-b); return min(d,160-d)
def f1(e,i):
    hx,hy=e['hx'],e['hy']; z=lambda y:max(0,6-(y+1)//11) if y<66 else 0
    def danger(row,ahead):                       # algun coche del carril llega a hx en 'ahead' cuadros?
        for ln in range(1,6):
            bot=66-11*ln+1
            t=e['zt',ln]&0xFE
            if not t or row+9<bot or row>bot+8: continue
            w={2:[(0,16)],4:[(0,8),(32,40)],6:[(0,32)],8:[(0,8),(64,72)]}[t]; d=1 if e['zt',ln]&1 else -1
            sp=[1.8,1.8,1.8,2.2][e['loopn']]
            for a,b in w:
                for tt in range(0,ahead+1,2):
                    for x in ((e['zx',ln]+a+d*sp*tt*.5)%160,(e['zx',ln]+a+d*sp*tt)%160):
                        if (x-hx-9)%160>160-(b-a)-20: return True
        return False
    if e['spr']==0 and danger(hy,6): return 'UF'
    if not danger(hy+3,14): return 'U'
    if not danger(hy,14): return ''
    if not danger(hy-3,10): return 'D'
    return 'U'
def f2(e,i):
    s=e['sub']; hz=e['hz']; hx=e['hx']; st=e['hst']
    if st==2: return '' if hz and e['hy']>FLOOR[hz]+4 and e['hy']<FLOOR[hz]+7 and abs(e['zx',hz-1]-hx)<26 and e['zt',hz-1]&0xFE==10 else 'U'
    goal=e['zx'] if s and hz==0 else LAD[s][hz]
    up=hz>0 and e['zt',hz-1]&0xFE==10 and abs(e['zx',hz-1]-goal)<26
    fl=e['zt',hz]&0xFE==10 and abs(e['zx',hz]-hx)<14
    if st==0 and abs(goal-hx)<=2 and not(s and hz==0): return ('' if up and not fl else 'U')
    k='R' if goal>hx else 'L'; d=1 if k=='R' else -1
    if st==1: return e.last if hasattr(e,'last') else k
    if e['m0y']<150 and FLOOR[hz]-2<e['m0y']<72 and abs(hx+4-80)<26 and abs(hx+d*2-76)<=abs(hx-76)+2 and abs(hx-76)>11: return ''
    if e['m1y']<150 and 2<(e['m1x']-4-hx)*d<18: return ''
    if e['zt',hz]&0xFE==10:
        g=(e['zx',hz]-hx)*d; v=[3,4,4,6,6,8,7,10][e['loopn']*2+(hz&1^1 if 0 else hz&1)]/8*(1 if e['zt',hz]&1 else -1)*d
        n=17*(1-v)
        if n-3<g<n+3 or -8<g<9: e.last=k; return k+'F'
        if -40<g<0 and v>1 and -g<17*(v-1)+3: e.last='' ; return 'F'
    for a,b in HOLES[s][hz]:
        edge=(a-hx-6) if d>0 else (hx+2-b)
        if 0<=edge<=3: e.last=k; return k+'F'
    e.last=k; return k
def f3(e,i):
    hx=e['hx']; k=''
    gx=e['zx',1]-32 if e['zx',1] else 999
    if e['zt']==16: return ('R' if e['zx']>hx-2 else 'L')+('F' if e['zx']-hx<20 and i%8<4 else '')
    hook=e['zx'] if e['zt']==14 else 999
    if e['zf']<8 and -10<hook-hx<16: k+='D'
    sp=[1.5,2,2.6,3.2][e['loopn']]
    if -4<gx-(hx+4)<5*sp and 'D' not in k: k+='F'
    if e['tm2']<44:
        d=e['m0x']-4-hx
        if -8<d<14: k+='L' if hx>28 and d>1 else 'R'
    elif hx>44: k+='L'
    elif hx<36: k+='R'
    return k
def f4(e,i):
    hx,hy=e['hx'],e['hy']; want=None; av=None
    for x,y,vy in((e['m1x'],e['m1y'],e['m1v']-256*(e['m1v']>127)),(e['blx'],e['bly'],-.5)):
        if y<150 and hx-8<x<hx+50:
            t=max(0,(x-hx)/2); yy=y+(vy*t/2 if vy!=-.5 else -(x-hx)/3)
            if hy-5<yy<hy+11: av=yy
    if e['sub']==0:
        c=[]
        for z,b in enumerate((54,27,1)):
            if e['zt',z]==18 and e['zx',z]>hx-14:
                yy=b+e['zf',z]; c.append((e['zx',z],yy))
                if e['zx',z]<hx+34 and hy-11<yy<hy+11 and e['zx',z]>hx-16: av=yy+4 if e['zx',z]<hx+20 else av
        if c: want=min(c)[1]+1
    else: want=e['zf']+32
    if av is not None: 
        up=av<hy+4
        if hy<10: up=True
        if hy>58: up=False
        return ('U' if up else 'D')+'F'
    k='F' if e['hp'] or not e['sub'] else ''
    if want is not None and abs(want-hy)>2: k+='U' if want>hy else 'D'
    if hx>22: k+='L'
    return k
F=[f1,f2,f3,f4]
def keys(e,i): return '' if e['dying'] else F[e['phase']](e,i)
