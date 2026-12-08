"""Verify changed bitmap payloads, map marker palette, ground selector and DLI instructions."""
import sys, ast, re, hashlib, json
from pathlib import Path
sys.argv.append('--intro-only')
from test import CPU,L
from intro_test import IntroCPU
from cart_test import CartCPU
import build
root=Path(__file__).parent
baseline=json.loads((root/'baseline0822.json').read_text())
def sha(b):return hashlib.sha256(b).hexdigest()
def strings(p):return {m.group(1):ast.literal_eval(m.group(2)) for m in re.finditer(r'(?m)^([a-zA-Z_][a-zA-Z_0-9]*):\n\.text (.+)$',p.read_text())}
for n in ['trail.asm','hunt.asm']:assert strings(root/n)==baseline['text'][n]
for n,h in baseline['protected_bins'].items():assert sha((root/n).read_bytes())==h,n
r=(root/'asset6.bin').read_bytes();assert sha(r[:128+112*40])==baseline['rock_before'] and sha(r[128+136*40:])==baseline['rock_after']
m=(root/'asset17.bin').read_bytes();assert sha(m[128:])==baseline['map_pixels'];assert all(m[i]==(0x48 if i<80 and i%4==3 else baseline['map_palette'][i]) for i in range(128))
print('PASS all prior text unchanged; unrelated artwork identical; rock foreground only, map palette only',flush=True)
# Invoke isolated selector with a blocking keyboard return sentinel.
c=CPU()
for p in range(17):
 for rem in [0,1,50]:
  for weather in [0,3]:
   c.mem[L['place']]=p;c.mem[L['remain']]=rem;c.mem[L['weather']]=weather;c.sp=255;c.keys.clear();ret=L['key']-1;c.push(ret>>8);c.push(ret&255);c.pc=L['scselectground'];c.run()
   expected=14 if weather==3 else (0x2a if p>=7 or (p==6 and rem==0) else 0xcc)
   assert c.read('scground')==expected,(p,rem,weather,c.read('scground'))
# Run DLI handler up to RTI (mock CPU lacks RTI); check the real writes.
# use assembler bytes to check real sequence and then run as subroutine
start=L['scenedli'];end=L['scselectground'];b=bytes(c.mem[start:end]);assert b[-1]==0x40 and b[-2]==0x68
for ground in [0xcc,0x2a,14]:
 c.mem[L['scground']]=ground;c.mem[0x2c7]=0x64;c.mem[end-1]=0x60;c.sp=255;ret=L['key']-1;c.push(ret>>8);c.push(ret&255);c.pc=start;c.run();assert c.mem[0xd019]==ground and c.mem[0xd018]==0 and c.mem[0x2c7]==0x64
print('PASS selector all places/arrival/snow and interrupt writes; purple horizon shadow retained',flush=True)
for c in [IntroCPU(),CartCPU(bank=0),CartCPU(bank=127)]:
 c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 c.mem[L['place']]=6;c.mem[L['loc']]=1;c.pc=L['landmark'];c.run();assert c.read('landwhich')==6 and c.read('sceneactive');assert bytes(c.mem[0x8000:0x8c80]+c.mem[0x9000:0x9c80])==r[128:];assert bytes(c.mem[0xa100:0xa180])==r[:128];c.press(' ')
 for p,a in enumerate(int(v,16) for v in (root/'map_addresses.txt').read_text().split(',')):
  c.mem[L['place']]=p;c.pc=L['map'];c.run();assert c.read('landwhich')==17 and c.read('sceneactive');assert c.mem[a]==c.mem[a+40]==255;assert bytes(c.mem[0xa100:0xa180])==m[:128]
  e=bytearray(m[128:]);off=a-0x8000 if a<0x9000 else 3200+a-0x9000;e[off]=e[off+40]=255
  assert bytes(c.mem[0x8000:0x8c80]+c.mem[0x9000:0x9c80])==e;c.press(' ');assert not c.read('sceneactive')
 print(type(c).__name__,'PASS Independence Rock, all 17 red map markers and display restoration',flush=True)
