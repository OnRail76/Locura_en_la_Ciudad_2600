#!/usr/bin/env python3
"""Capturas de cada pantalla.  uso: STELLA=... capturas.py carpeta"""
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from emu import Emu; from PIL import Image
out=sys.argv[1]; os.makedirs(out,exist_ok=True); e=Emu()
def go(n,k=''):
    for i in range(n): e.step(k)
def sh(n,k=''): e.step(k,shot=True); e.shot(None,(5,3)).save(f'{out}/{n}.png')
def ph(p,s,n=80,**kw):
    e['phase']=p; e['sub']=s; e['state']=2; e['req']=1; e['lives']=4; go(3)
    e['score']=0; e['score',1]=0x12*p; e['score',2]=0x50
    for a,b in kw.items(): e[a]=b
    go(n)
go(90); sh('01_titulo'); e.step('F'); go(120); sh('02_intro1')
ph(0,0,70); go(24,'U'); go(12,'R'); sh('03_carretera1')
ph(0,1,30); sh('04_carretera2')
ph(0,2,40); go(50,'U'); e['inv']=0
for i in range(200):
    e.step('U'); 
    if e['dying']: break
go(20); sh('05_atropello')
ph(1,0,60); e['hy']=1; go(84,'L'); go(14,'U'); sh('06_edificio')
ph(1,1,10); e['hz']=1; e['hy']=49; e['hx']=100; e['inv']=0; go(3,'L'); go(12,'LF'); sh('07_azotea')
e['phase']=2; e['state']=1; e['stmr']=90; go(5); sh('08_intro3')
ph(2,0,5); e['zx',1]=120; e['tm1']=0; go(20,'R'); go(8,'F'); go(10); sh('09_gruas')
ph(2,0,3); e['zt']=14; e['zx']=70; e['zf']=3; e['zx',1]=170; e['inv']=0; go(6,'D'); sh('10_gancho','D')
ph(2,0,60); e['tm2']=46; e['zt']=0; go(4); sh('11_destello'); go(33); sh('12_rayo')
ph(2,0,3); e['bar']=8; e['zx',1]=0; e['zt']=0; go(70); sh('13_helicoptero')
ph(3,0,0,zf=20)
e['zf']=20; e['zf',1]=45; e['zf',2]=70; go(95,'F'); sh('14_pterodactylus','F')
ph(3,1,80); go(60,'F'); sh('15_dragon','F'); go(70,'UF'); sh('16_dragon2','F')
e['hp']=0; e['tm1']=60; go(8); sh('17_agonia')
e['tm1']=2; go(60); sh('18_amanece')
ph(1,0,60); e['lives']=0; e['dying']=1; go(5); sh('19_fin')
f=sorted(os.listdir(out)); f=[x for x in f if x[0]in'01']
im=[Image.open(f'{out}/{x}') for x in f]; w,h=im[0].size; w//=2;h//=2
o=Image.new('RGB',(w*5+40,(h+10)*4),(40,40,40))
for i,m in enumerate(im): o.paste(m.resize((w,h)),((i%5)*(w+10),(i//5)*(h+10)))
o.save(f'{out}/hoja.png'); print(len(e.bad),e.bad[:5])
