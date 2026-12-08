"""Drive the disk-loaded graphical game via modeled keyboard and joystick."""
from test_disk import DiskCPU,L,Stop
from test_single import Single
from pathlib import Path
import sys
R={k:int(v[1:],16) for k,v in (l.split(' = ') for l in Path('raft_symbols.txt').read_text().splitlines())}
base=Single if sys.argv[1]=='single' else DiskCPU
rate=int(sys.argv[2]);seed=int(sys.argv[3]) if len(sys.argv)>3 else 1
alternate="--alternate" in sys.argv
class Graph(base):
 def __init__(self):
  super().__init__();self.auto=False;self.raf=False;self.stores=set();self.visited=[];self.actions=0;self.random.seed(seed)
 def rd(self,a):
  if a==0xd014:return 14 if rate==60 else 0
  if a==0xd20f:return 4
  if a==0xd209:return 255
  if a==0x278:
   if self.raf and R['rloop']<=self.pc<R['rscroll']:
    p=self.mem[R['rprogress']];lane=self.mem[R['rlane']]
    target=26 if p>=176 else 23
    return 7 if lane<target else 11 if lane>target else 15
   return 15
  if a==0x14 and self.raf and R['rloop']<=self.pc<R['rscroll']:
   return (self.count//100)&255
  return super().rd(a)
 def trace(self):
  if self.auto and self.pc==L['key'] and not self.keys:
   ret=self.mem[0x100+((self.sp+1)&255)]+256*self.mem[0x100+((self.sp+2)&255)]-2
   self.actions+=1
   if self.actions>2000:raise AssertionError('too many inputs')
   if ret==L['classicreadkey']:
    p=self.read('place');loc=self.read('loc')
    if loc and p not in self.visited:
     self.visited.append(p);print('landmark',p,'miles',self.read16('miles'),'food',self.read16('food'),'cash',self.read16('money'),'alive',self.read('alive'),flush=True)
    if loc and self.mem[L['types']+p]==1 and p not in self.stores and self.read16('money')>=30:
     self.stores.add(p);qty=min(1800-self.read16('food'),max(0,(self.read16('money')-20)*8))
     key='9'+'2'+str(qty)+'\r6y' if qty>0 else '1'
    else:key='1'
   elif ret==L['breakkey']:key='y'
   elif ret==L['forkkey'] or ret==L['bluekey']:key='2' if alternate else '1'
   elif L['riveroptions']<=ret<L['ford']:key='1' if self.read('depth')<=2 else '2'
   elif L['classicarrival']<=ret<L['sceneframe']:key='n'
   elif ret==R['rchoice'] and self.raf:key='2' if alternate else '1'
   elif L['barlowpay']<=ret<L['tollafford']:key='y'
   elif ret==L['panelkey']:key=' '
   elif ret==R['rstartkey'] and self.raf:key=' '
   elif ret==R['rreportkey'] and self.raf:key=' '
   elif ret==R['rfinishkey'] and self.raf:
    print('raft result',self.mem[R['rlanded']], 'progress',self.mem[R['rprogress']], 'hits',self.mem[R['rhits']],flush=True);assert self.mem[R['rlanded']]==1;key=' '
   elif L['endsummary']<=ret<L['fontinit']:
    assert self.read('place')==16 and self.read('alive')>0
    raise Stop()
   elif L['eventackkey']<=ret<L['eventackkey']+12 or ret==L['crossmodalkey'] or ret==L['crossreportkey'] or ret==L['landwaitkey']:key=' '
   else:
    nearest=max((v,k) for k,v in L.items() if v<=ret)
    raise AssertionError(('unmapped key',hex(ret),nearest,self.read('place'),self.out[-170:]))
   self.keys.extend(map(ord,key))
  if self.auto and self.pc==0x8000 and self.read('place')==15:self.raf=True
  super().trace()
c=Graph();c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1800\r5\r4\r2\r2\r2\r6y');print('start',c.read16('food'),c.read16('money'),c.out[-300:],flush=True)
c.auto=True;c.keys.append(49)
try:c.run(120000000)
except Stop:
 assert c.read('place')==16
 if alternate:assert 8 in c.visited and 17 in c.visited
 if base==Single:assert c.swaps==[2],c.swaps
 print('PASS graphical journey, '+('alternate forts and Barlow Road' if alternate else 'Columbia rafting')+', final miles',c.read16('miles'),'survivors',c.read('alive'), 'visited',c.visited,flush=True)
else:raise AssertionError("journey returned without victory")
