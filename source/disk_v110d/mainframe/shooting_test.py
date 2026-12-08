"""Execute the assembled shooting routine with modeled OS clock and keyboard."""
from test import CPU,L
from fractions import Fraction
from collections import deque

def put(c,k,v):
 a=L[k];c.mem[a:a+2]=int(v).to_bytes(2,'little')

def run_shot(rate,skill,ticks,word,roll,start=0,return_code='\r',row=None,race=False):
 c=CPU(word+return_code);c.mem[0x3a2]=7;c.mem[0xd014]=15 if rate==60 else 1
 put(c,'skill',skill)
 if row is not None:c.mem[L['row']]=row
 orig=c.rd;reads=[]; clock_read_count=0
 def rd(a):
  nonlocal clock_read_count
  if a==0xd20a:return roll
  if 0x12<=a<=0x14:
   # Only instrument the coherent snapshot routine, not video waits.
   if L['clockread']<=c.pc<L['clockstart']:
    end=c.mem[L['timingactive']]!=0
    v=(start+(ticks if end else 0))&0xffffff
    # Force a carry between the first high/middle reads and the low read.
    if race and not end and clock_read_count<2:v=(start-1)&0xffffff
    if not end:clock_read_count+=1
    reads.append((end,a,v))
    return (v>>(8*(0x14-a)))&255
  return orig(a)
 c.rd=rd;c.pc=L['shoot'];c.push(0xe4);c.push(0x55);c.run()
 assert c.mem[L['timingactive']]==0
 assert any(end for end,a,v in reads)
 return c,reads

count=0
for rate in (50,60):
 for skill in range(1,6):
  for roll,word in enumerate(('BANG','BLAM','POW','WHAM')):
   for ticks in (0,1,rate-1,rate,rate+1,2*rate-1,2*rate,2*rate+1,5*rate,14*rate,14*rate+1,65536,200000):
    c,_=run_shot(rate,skill,ticks,word,roll,start=0xfff0)
    u=max(0,min(ticks,14*rate)*(300//rate)-300*(skill-1))
    assert c.read16('shotunits')==u,(rate,skill,ticks,word,c.read16('shotunits'),u)
    assert c.read16('shot')==(u+299)//300
    count+=1
# Wrong, extra, incomplete and blank responses: always 9, regardless of skill or elapsed.
wrong=0
for rate in (50,60):
 for skill in range(1,6):
  for word in ('','B','BLAM','BANGS',' BANG','BANG '):
   c,_=run_shot(rate,skill,0,word,0);assert c.read16('shotunits')==2700 and c.read16('shot')==9;wrong+=1
# Lowercase accepted on Atari; corrected typing; both Return codes, and clock rollover.
for word in ('bang','BANX'+chr(126)+'G'):
 for code in ('\r',chr(155)):
  c,_=run_shot(60,1,91,word,0,start=0xfffff0,return_code=code);assert c.read16('shotunits')==455
c,reads=run_shot(50,1,51,'BANG',0,start=0x10000,race=True);assert c.read16('shotunits')==306 and len([x for x in reads if not x[0]])>5
# Test final Return captured before newline; any later video clock reads are ignored.
c,reads=run_shot(60,1,60,'BANG',0,row=23);assert c.read16('shotunits')==300

def invoke(label,values,stop=None,rolls=None):
 c=CPU();c.mem[0x3a2]=7
 for k,v in values.items():put(c,k,v)
 c.mem[L['shoot']]=0x60
 if stop:c.mem[L[stop]]=0x60
 if rolls is not None:
  it=iter(rolls);orig=c.rd;c.rd=lambda a:next(it) if a==0xd20a else orig(a)
 c.pc=L[label];c.push(0xe4);c.push(0x55);c.run();return c

def stock(c,k):return c.read16(k)*15+c.read16(k+'frac')
def loss15(u,factor):return u*factor//20
# Actual consequence calculations. 1/15-unit fixed-point truncation.
effects=0
for u in (0,1,5,299,300,301,599,600,601,899,1200,1201,2700,4200):
 shot=(u+299)//300
 base={'shot':shot,'shotunits':u,'food':150,'clothes':100,'bullets':1000,'misc':80,'ox':250,'cash':100,'miles':500}
 for tactic in (2,4):
  c=invoke('ridertruth',dict(base,tactic=tactic,friendly=0),'events')
  assert stock(c,'bullets')==15000-1200-loss15(u,40 if tactic==2 else 30)
  assert c.read16('doctor')==int(u>1200);effects+=1
 c=invoke('event7',base,'mountains');assert stock(c,'bullets')==15000-loss15(u,20);assert c.read16('doctor')==int(u>300);effects+=1
 c=invoke('event12',base,'mountains');assert stock(c,'bullets')==15000-loss15(u,20);assert stock(c,'clothes')==1500-loss15(u,4);assert stock(c,'food')==2250-loss15(u,8);assert ('SLOW ON THE DRAW' in c.out)==(u>600);effects+=1
 if 300<u and u*13<99*300:
  c=invoke('huntnormal',base,'eatcommon',rolls=[99]);assert stock(c,'food')==2250+720-loss15(u,2);assert stock(c,'bullets')==15000-150-loss15(u,3);effects+=1
  c=invoke('huntnormal',base,'eatcommon',rolls=[0]);assert stock(c,'food')==2250 and stock(c,'bullets')==15000;effects+=1
# Precisely at an integer chance and fractional boundary.
for u,r,fr,miss in [(600,26,0,False),(605,26,0,True),(605,26,4,False)]:
 c=invoke('huntnormal',{'shotunits':u,'shot':(u+299)//300,'food':100,'bullets':100},'eatcommon',rolls=[r,fr]);assert ('YOU MISSED' in c.out)==miss
print(f'{count} clock/skill/word combinations; {wrong} wrong responses; correction, Return codes, rollover, snapshot retry, scroll capture; {effects} encounter consequences and 3 probability boundaries passed')
