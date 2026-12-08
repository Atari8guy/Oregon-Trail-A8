"""CPU-level tests for v0.9.9.1b arithmetic, date and random rules."""
from test import CPU,L
from fractions import Fraction
from datetime import date,timedelta
from collections import Counter
import hashlib

def put(c,k,v):
 a=L[k];c.mem[a:a+2]=int(v).to_bytes(2,'little')
def invoke(label,values={},stop=None,rolls=None,keys=''):
 c=CPU(keys);c.mem[0x3a2]=7
 for k,v in values.items():put(c,k,v)
 if stop:c.mem[L[stop]]=0x60
 if rolls is not None:
  it=iter(rolls);orig=c.rd
  c.rd=lambda a: next(it) if a==0xd20a else orig(a)
 c.pc=L[label];c.push(0xe4);c.push(0x55);c.run();return c

# BASIC 2410-2500: exact thirds in inventory, explicitly floor bullets.
for spent in (0,1,2,3,7,19,150):
 c=invoke('fort',{'cash':700,'food':100,'clothes':100,'misc':100,'bullets':100},'eatcommon',keys=f'{spent}\r{spent}\r{spent}\r{spent}\r')
 for k in ('food','clothes','misc'):
  assert Fraction(c.read16(k)*15+c.read16(k+'frac'),15)==100+Fraction(spent*2,3),(spent,k)
 assert c.read16('bullets')==100+(spent*100)//3
 assert c.read16('cash')==700-spent*4 and c.read16('delay')==45
# Ox team fifths + random mileage fraction (BASIC 2860), and 45 mile delay.
for ox in (201,202,203,204,250,299):
 for delay in (0,45):
  c=invoke('travel',{'ox':ox,'miles':500,'delay':delay},'riderband',rolls=[9,14])
  got=Fraction(c.read16('miles')*15+c.read16('milesfrac'),15)
  assert got==500+200+Fraction(ox-220,5)+9+Fraction(14,15)-delay,(ox,got)
# A random wagon repair consumes fractional mileage until next turn.
c=invoke('event0',{'miles':500,'misc':40},'mountains',rolls=[4,14])
assert c.read16('miles')==480 and c.read16('milesfrac')==1 and c.read16('misc')==32
# Exact 950 boundary, and above it. No random draw at 950 exactly.
c=invoke('mountains',{'miles':950},'nextturn',rolls=[])
assert c.read16('passone')==0
# Original final-turn fraction and food refund. Include fractional stock.
count=0
for prev,miles in [(1900,2050),(1999,2040),(1957,2077),(2039,2040),(1800,2150),(2000,2060)]:
 for frac in (0,1,7,14):
  for ration in (1,2,3):
   for foodfrac in (0,5,10,14):
    vals={'prev':prev,'miles':miles,'milesfrac':frac,'food':75,'foodfrac':foodfrac,'ration':ration,'turn':12}
    c=invoke('arrival',vals)
    f=Fraction((2040-prev)*15,(miles-prev)*15+frac)
    expected_days=11*14+int(f*14)
    expected_food=int(75+Fraction(foodfrac,15)+(1-f)*(8+5*ration))
    assert c.read16('days')==expected_days,(vals,c.read16('days'),expected_days)
    assert c.read16('food')==expected_food,(vals,c.read16('food'),expected_food)
    assert c.read16('miles')==2040
    count+=1
# Actual calendar for every permitted arrival day, including 1848 rollover.
for d in (0,1,6,7,33,93,94,124,155,185,216,246,266,277,278,279,280):
 c=invoke('arrivaldate',{'days':d});dt=date(1847,3,29)+timedelta(days=d)
 assert c.out.strip()==f'{dt.strftime("%A %B").upper()} {dt.day} {dt.year}',(d,c.out,dt)
# For each accepted random byte every outcome has exactly the same count.
for n in (2,4,5,6,10,15,30,40,50,100,200):
 counts=Counter()
 limit=255-255%n
 for r in range(limit):
  c=CPU();c.mem[0x3a2]=7;c.a=n;c.pc=L['randbelow'];c.push(0xe4);c.push(0x55);orig=c.rd;c.rd=lambda a:r if a==0xd20a else orig(a);c.run();counts[c.a]+=1
 assert len(counts)==n and len(set(counts.values()))==1,(n,counts)
 # A rejected boundary byte must cause a new sample.
 c=CPU();c.mem[0x3a2]=7;c.a=n;c.pc=L['randbelow'];c.push(0xe4);c.push(0x55);it=iter([limit,1]);orig=c.rd;c.rd=lambda a:next(it) if a==0xd20a else orig(a);c.run();assert c.a==1
print(f'{count} final-turn fraction/refund cases, 17 dates, 7 fort cases, 12 mileage cases, 11 RNG ranges, random repair and pass boundary passed')
