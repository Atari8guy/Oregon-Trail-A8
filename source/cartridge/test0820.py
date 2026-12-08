"""Regression tests for Q, isolated hunter pixels, and actual animation tile writes."""
import sys
from pathlib import Path
from collections import deque
from hunt_test import HuntCPU,H,L,begin
from test import CPU
from cart_test import CartCPU
from inspect_sprites import atlas,maps,decode
import numpy as np
from scipy.ndimage import label

def check_menu(c):
 begin(c)
 for place,loc in [(0,1),(1,1),(5,1),(4,0)]:
  c.mem[L['place']]=place;c.mem[L['loc']]=loc;c.pc=L['main'];c.run()
  assert 'Q. Abandon journey\nWhat is your choice?' in c.out and '9. Abandon journey' not in c.out,c.out
  assert ('9. Buy supplies' in c.out)==bool(loc and c.mem[L['types']+place]==1)
  if not (loc and c.mem[L['types']+place]==1):
   c.press('9'); assert 'Abandon this journey?' not in c.out and 'Q. Abandon journey' in c.out
  for q in 'Qq':
   c.press(q);assert 'Abandon this journey? Y/N' in c.out,c.out
   c.press('n');assert 'Q. Abandon journey' in c.out
 print(type(c).__name__,'Q menu and cancellation PASS',flush=True)
for c in (CPU(),CartCPU(bank=0),CartCPU(bank=127)):check_menu(c)

def render(c):
 # Return to keyboard routine, then stop on empty input (mocked CIO).
 c.keys=deque();c.sp=255;ret=L['key']-1;c.push(ret>>8);c.push(ret);c.pc=H['hrender'];c.run()

def check_sprites(place):
 c=HuntCPU();c.script='move';begin(c);c.mem[L['place']]=place;c.mem[L['loc']]=0;c.press('8 ')
 a=atlas(place>=6);mp=maps(place>=6)
 for i in [2,3,4,6,8,10,11,12]:
  arr=decode(mp[i],a);lab,n=label(arr!=0,np.ones((3,3))); sizes=np.bincount(lab.ravel())[1:];assert 1 not in sizes,(i,sizes)
 for idx,code,dir in [(5,212,1),(7,220,1),(14,220,255),(9,228,1),(15,228,255)]:
  c.mem[H['hax']:H['hax']+3]=bytes([255]*3);c.mem[H['hax']]=10;c.mem[H['hay']]=4;c.mem[H['hacodes']]=code;c.mem[H['hleftcodes']]=[212,248,252][[212,220,228].index(code)];c.mem[H['hadir']]=dir;c.mem[H['hdead']]=0;c.mem[H['hbullet']]=0;c.mem[H['hpx']]=30;c.mem[H['hpy']]=12;c.mem[H['hpage']]=0x98
  frames=[]
  for x in [10,11]:
   c.mem[H['hax']]=x;render(c);frames.append(bytes(c.mem[0x9800+(4+r)*40+x+j] for r in range(4) for j in range(4)))
  assert frames[0]==bytes(mp[idx].tolist());assert frames[0][:12]==frames[1][:12];assert frames[0][12:]!=frames[1][12:]
  tag='huntgaitmount' if place>=6 else 'huntgaitplains';assert frames[1][12:]==bytes(c.mem[L[tag]+idx*4:L[tag]+idx*4+4])
 print('PASS: no isolated hunter dots and all five live facing maps alternate only the leg tiles, place',place,flush=True)
for place in [2,8]:check_sprites(place)
