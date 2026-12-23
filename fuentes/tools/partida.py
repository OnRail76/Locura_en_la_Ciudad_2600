#!/usr/bin/env python3
"""Partida entera con jugador automatico que ensaya: si el bot va a morir, prueba otras jugadas desde el mismo punto
(estado guardado) y sigue la que sobrevive. Demuestra que cada fase se puede pasar.
uso: STELLA=... partida.py [bucle_inicial 0-3] [bucles] [semilla]"""
import sys,os,random; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; import bot
lp,loops,seed=[int(v) for v in (sys.argv[1:]+['0','1','1'][len(sys.argv)-1:])]; random.seed(seed)
e=Emu(); 
for i in range(60): e.step()
e.step('F'); e.step(); e['loopn']=lp
ALT=['','L','R','U','D','LF','RF','F','UF','UL','UR','DL','DR','DF']
def prog():
    p,s=e['phase'],e['sub']; v=(p*4+s)*1000+(e['state']!=2)*400
    if p==0: v+=e['hy']*3
    if p==1:
        L=bot.LAD[s][min(e['hz'],4)] if not(s and e['hz']==0) else e['zx']; v+=e['hy']*8-abs(L-e['hx'])*.5
    if p==2: v+=e['bar']*20-abs(e['hx']-40)*.2
    if p==3: v+=e['bar']*10 if s==0 else 200-e['hp']*10; v-=abs(e['hx']-24)*.1
    return v
def ens(plan,n,i):
    """ejecuta el plan y sigue con el bot; devuelve cuadros vivos y progreso"""
    k=0
    for ks,m in plan:
        for _ in range(m):
            if e['state']!=2: return n,prog()
            e.step(ks); k+=1
            if e['dying']: return k,0
    while k<n and e['state']==2:
        e.step(bot.keys(e,i+k)); k+=1
        if e['dying']: return k,0
    return n,prog()
last=None; dead=0; dawn=0; i=0; H=80; bad=0; cnt=0; resto=[]
def real(ks):
    global last,dead,dawn,i,bad,cnt
    d0=e['dying']; pv=dict(M0=(e['m0x'],e['m0y']),BL=(e['blx'],e['bly'],e['tm2']),M1=(e['m1x'],e['m1y']),P1=[e['zx',j] for j in range(5)],gap=e['zf'],hz=e['hz'],vy=e['hvy'],xy=(e['hx'],e['hy'],e['hst'])); n=e.step(ks); i+=1; cnt+=1; bad+=n!=262
    if e['dying'] and not d0: dead+=1; print('   %5.1fs muerte F%d.%d hx %d hy %d'%(i/60,e['phase']+1,e['sub'],e['hx'],e['hy']),'st',e['hst'],pv,flush=True)
    st=(e['state'],e['phase'],e['sub'])
    if st!=last: print('%5.1fs pantalla %d fase %d.%d bucle %d vidas %d puntos %02X%02X%02X barra %d'%(i/60,*st[:1],st[1]+1,st[2],e['loopn']+1,e['lives'],e['score'],e['score',1],e['score',2],e['bar']),flush=True); last=st; dawn+=st[0]==4
REP=os.environ.get('REPONER')          # REPONER=1: no baja de 3 vidas, para llegar siempre al final
while dawn<loops and i<60*60*10:
    if REP and e['state']==2 and e['lives']<3: e['lives']=3
    if e['state']!=2 or e['dying']:
        if e['state']==2 and e['lives']==0: break
        real('F' if e['state']==4 and i%20<3 else ''); continue
    s0=e.save(); l0=getattr(e,'last','')
    def prueba(pl):
        e.last=l0; r=ens(pl,H,i); e.load(s0); return r
    a,p=prueba([]); best=(a,p,[])
    if a<H:
        if resto:
            a,p=prueba(resto)
            if (a,p)>best[:2]: best=(a,p,resto)
        for t in range(120):
            pl=[(random.choice(ALT),random.choice([2,4,8,14,20,30])) for _ in range(random.choice([1,2,2,3,4]))]
            a,p=prueba(pl)
            if (a,p)>best[:2]: best=(a,p,pl)
            if best[0]>=H and t>14: break
    e.last=l0; todo=[k for k,m in best[2] for _ in range(m)]
    for k in (todo[:8] or [None]*8):
        if e['state']==2: real(bot.keys(e,i) if k is None else k)
    resto=[(k,1) for k in todo[8:]]
print('cuadros',cnt,'muertes',dead,'fuera de 262:',bad,'vidas',e['lives'])
