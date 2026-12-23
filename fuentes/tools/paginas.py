#!/usr/bin/env python3
"""Desensambla el kernel y avisa de saltos que cruzan pagina y de tablas partidas. uso: paginas.py"""
import re
sym={m[1]:int(m[2],16) for m in (re.match(r'(\S+)\s+([0-9a-f]{4})',l) for l in open('locura.sym')) if m}
rom=open('LOCURA.bin','rb').read()[4096:]
def ln(op):
    if op in(0x20,): return 3
    if op in(0x40,0x60): return 1
    lo=op&31
    if lo in(9,11): return 2
    if lo in(8,10,0x18,0x1a): return 1
    if lo>=0x0c and lo<0x10 or lo>=0x19: return 3
    return 2
p=sym['KRow']; end=sym['KEnd']; n=0
while p<end:
    op=rom[p&0xFFF]
    if op&31==16:
        d=rom[(p+1)&0xFFF]; d-=256*(d>127); t=p+2+d
        if (p+2)>>8!=t>>8: print(f'salto en {p:04X} (KRow+{p-sym["KRow"]}) -> {t:04X}'); n+=1
    p+=ln(op)
for k,z in dict(ZEND=44,FP0=44,FP1=44,FP2=44,ZBK=44,ZPL=44,ZPR=44,TYN=26,LP0=9,LP1=9,LP2=9,BCO=9,BRW=22,GAPM=22).items():
    s=sym[k]
    if s>>8!=(s+z-1)>>8: print('tabla partida',k,f'{s:04X}'); n+=1
print('KRow',hex(sym['KRow']),'KGap',hex(sym['KGap']),'BRow',hex(sym['BRow']),'KEnd',hex(end),'avisos',n)
