#!/usr/bin/env python3
"""Small two-pass assembler for this project's 6502 source. No dependencies."""
import re, ast, struct, pathlib, sys
ROOT=pathlib.Path(__file__).resolve().parent
OPS={}
for row in '''LDA imm:A9 zp:A5 abs:AD absx:BD absy:B9 indy:B1
LDX imm:A2 zp:A6 abs:AE absy:BE
LDY imm:A0 zp:A4 abs:AC absx:BC
STA zp:85 abs:8D absx:9D absy:99 indy:91
STX zp:86 abs:8E
STY zp:84 abs:8C
ADC imm:69 zp:65 abs:6D absx:7D
SBC imm:E9 zp:E5 abs:ED absx:FD
CMP imm:C9 zp:C5 abs:CD absx:DD absy:D9
CPX imm:E0 abs:EC
CPY imm:C0 abs:CC
AND imm:29 abs:2D absx:3D
ORA imm:09 abs:0D absx:1D
EOR imm:49 abs:4D absx:5D
INC zp:E6 abs:EE absx:FE
DEC zp:C6 abs:CE absx:DE
ASL acc:0A abs:0E
LSR acc:4A abs:4E
ROL acc:2A abs:2E
ROR acc:6A abs:6E
JMP abs:4C
JSR abs:20
RTS imp:60
RTI imp:40
CLC imp:18
SEC imp:38
CLD imp:D8
SEI imp:78
CLI imp:58
PHA imp:48
PLA imp:68
TXA imp:8A
TYA imp:98
TAX imp:AA
TXS imp:9A
TAY imp:A8
INX imp:E8
INY imp:C8
DEX imp:CA
DEY imp:88
NOP imp:EA
BEQ rel:F0
BNE rel:D0
BCC rel:90
BCS rel:B0
BMI rel:30
BPL rel:10'''.splitlines():
 p=row.split(); OPS[p[0]]={k:int(v,16) for k,v in (x.split(':') for x in p[1:])}
INV={'BEQ':'BNE','BNE':'BEQ','BCC':'BCS','BCS':'BCC','BMI':'BPL','BPL':'BMI'}
labels={}; origin=0x0B00
lines=(ROOT/'trail.asm').read_text().splitlines()
def val(s,pass2):
 s=s.strip(); mode=s[:1]
 if mode in '<>':
  n=val(s[1:],pass2); return n&255 if mode=='<' else n>>8&255
 s=re.sub(r'\$([0-9a-fA-F]+)',r'0x\1',s)
 try: return int(eval(s,{'__builtins__':{}},labels))
 except NameError:
  if pass2: raise
  return 0

def run(pass2):
 pc=origin; out=bytearray()
 def emit(*b):
  nonlocal pc
  out.extend(x&255 for x in b); pc+=len(b)
 for lineno,line in enumerate(lines,1):
  line=line.strip()
  if not line or line.startswith(';'):continue
  try:
   if line.endswith(':'):
    if not pass2: labels[line[:-1]]=pc
    continue
   if '=' in line and re.match(r'^\w+\s*=',line):
    k,v=line.split('=',1); labels[k.strip()]=val(v,pass2); continue
   op,*rest=line.split(None,1); arg=rest[0] if rest else ''
   if op=='.org':
    target=val(arg,pass2); assert target>=pc; emit(*([0]*(target-pc)));continue
   if op=='.text': emit(*ast.literal_eval(arg).encode('ascii'),0);continue
   if op=='.byte': emit(*(val(a,pass2) for a in arg.split(',')));continue
   if op=='.word':
    for a in arg.split(','):
     n=val(a,pass2);emit(n,n>>8)
    continue
   if op=='.fill': emit(*([0]*val(arg,pass2)));continue
   if op.endswith('.S') and op[:-2] in INV:
    n=val(arg,pass2)-(pc+2)
    if pass2: assert -128<=n<=127, (arg,n)
    emit(OPS[op[:-2]]['rel'],n);continue
   if op in INV: # long conditional branch, always fixed size
    n=val(arg,pass2);emit(OPS[INV[op]]['rel'],3,0x4c,n,n>>8);continue
   if not arg: mode='imp';n=0
   elif arg=='A':mode='acc';n=0
   elif arg.startswith('#'):mode='imm';n=val(arg[1:],pass2)
   elif arg.endswith('),Y'):mode='indy';n=val(arg[1:-3],pass2)
   elif arg.endswith(',X'):mode='absx';n=val(arg[:-2],pass2)
   elif arg.endswith(',Y'):mode='absy';n=val(arg[:-2],pass2)
   elif arg.startswith('@'):mode='zp';n=val(arg[1:],pass2)
   else:mode='abs';n=val(arg,pass2)
   emit(OPS[op][mode]);
   if mode in ('imm','zp','indy'):emit(n)
   elif mode not in ('imp','acc'):emit(n,n>>8)
  except Exception as e: raise RuntimeError(f'{lineno}: {line}: {e}') from e
 return out
run(False); data=run(True)
assert labels["mainend"]<=0x8000 and origin+len(data)<0xBC00, (hex(labels["mainend"]),hex(origin+len(data)))
assert labels["landmap"]==0xA200
assert labels["auxend"]<=0x1800,hex(labels["auxend"])
assert labels["extraend"]<=0x1C00,hex(labels["extraend"])
assert labels["routecodeend"]<=0x1B00,hex(labels["routecodeend"])
assert labels["endingend"]<=0x8E00 and labels["engraveend"]<=0x9000
ending=data[0x8900-origin:labels["endingend"]-origin]
engrave=data[0x8E00-origin:labels["engraveend"]-origin]
extra=data[0x1800-origin:labels["extraend"]-origin]
aux=data[:labels["auxend"]-origin]; low=data[0x2000-origin:labels["mainend"]-origin]; high=data[0xA200-origin:]
(ROOT/'symbols.txt').write_text('\n'.join(f'{k} = ${v:04X}' for k,v in sorted(labels.items(),key=lambda p:p[1])))
if __name__=='__main__': print(f'{len(aux)+len(low)+len(high)} bytes in three segments; aux $0B00-${0x0B00+len(aux)-1:04X}, low $2000-${0x2000+len(low)-1:04X}, high $A200-${0xA200+len(high)-1:04X}')
