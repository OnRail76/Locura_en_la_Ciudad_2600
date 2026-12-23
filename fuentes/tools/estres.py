#!/usr/bin/env python3
"""262 lineas con mandos al azar, saltando de fase y bucle.  uso: STELLA=... estres.py semilla cuadros"""
import sys,os,random,collections; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu
seed,n=int(sys.argv[1]),int(sys.argv[2]); random.seed(seed); e=Emu(); k=''; bad=collections.Counter(); ex={}
SUB=[3,2,1,2]
for i in range(60): e.step()
for i in range(n):
    if i%1500==0:
        p=random.randrange(4); e['phase']=p; e['sub']=random.randrange(SUB[p]); e['loopn']=random.randrange(4); e['state']=2; e['req']=1; e['lives']=5; e['dying']=0
        if e['bar']>8: e['bar']=8
        e.step(); e.step(); continue
    if i%1500==700 and e['state']==2 and p==2: e['bar']=8          # llega el helicoptero
    if random.random()<.08: k=random.choice(['','U','D','L','R','UR','DL','UL','DR'])+random.choice(['','F','F'])
    x=k+('b' if (i//3000)%2 else 'c')
    if random.random()<.0002: x+='T'
    if random.random()<.0002: x+='S'
    if e['state']==2 and e['lives']<2: e['lives']=5
    pre=(e['phase'],e['sub'],e['state'],'mur' if e['dying'] else 'viv','req' if e['req'] else '')
    l=e.step(x)
    if l!=262: bad[pre+(l,)]+=1; ex.setdefault(pre,(i,{v:e[v] for v in 'hx hy zx zt m0y bly inv flash bar'.split()}))
print(f'semilla {seed}: {n} cuadros, fuera de 262: {sum(bad.values())}'); [print(a,c,ex.get(a[:-1])) for a,c in bad.most_common(5)]
sys.exit(3 if bad else 0)
