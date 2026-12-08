"""Regression checks for the first v0.9.9a fidelity correction build."""
import sys
sys.argv.append('--intro-only')
from pathlib import Path
exec(Path("cart_test.py").read_text().split("# CPU mock")[0])
from pathlib import Path

def put(c,k,v): c.mem[L[k]]=v
def put16(c,k,v): c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
def call(c,k):
 c.pc=L[k];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7;c.run()
for bank in (0,127):
 c=CartCPU(bank=bank);c.run()
 for region,rates in [(0,(20,30,40)),(4,(20,30,40)),(5,(12,18,24)),(15,(12,18,24))]:
  put(c,'place',region)
  for pace,base in enumerate(rates,1):
   put(c,'pace',pace)
   for ox in range(0,7):
    put(c,'oxen',ox)
    for weather in (0,3):
     put(c,'weather',weather);call(c,'calcstep')
     expected=base*min(ox,4)//4
     if weather==3:expected//=2
     if ox:expected=max(1,expected)
     assert c.read('step')==expected,(region,pace,ox,weather,c.read('step'),expected)
 assert list(c.mem[L['distance']:L['distance']+17])==[102,83,119,250,86,190,102,125,162,144,57,182,114,160,125,100,0]
 # Stop the next routine at entry so the branch choice is verified without UI travel.
 addr=L['travelstart'];old=c.mem[addr];c.mem[addr]=0x60
 for place,route,dest,dist in [(7,0,8,125),(8,1,10,162),(9,0,10,144)]:
  put(c,'place',place);put(c,'routejump',0);call(c,'leave');assert c.read('routejump')==route and c.read('remain')==dist
  call(c,'reachplace');assert c.read('place')==dest and c.read('routejump')==0
 put(c,'place',7);put(c,'routejump',0);call(c,'forkdirect');assert c.read('remain')==57;call(c,'reachplace');assert c.read('place')==9
 c.mem[addr]=old
 assert list(c.mem[L['mattlimitlo']:L['mattlimitlo']+7])==[9,208,99,99,3,3,3]
 # Test cart total at maximum quantities: no 16-bit price wrap at Fort Boise.
 put(c,'mattfactor',9);put(c,'mattidx',2)
 c.mem[L['cart']:L['cart']+14]=b''.join(v.to_bytes(2,'little') for v in (10,2000,99,99,3,3,3))
 call(c,'matttotal');assert c.read16('matttotalval')==65535 and c.read('mattidx')==2
 c.mem[L['cart']:L['cart']+14]=b''.join(v.to_bytes(2,'little') for v in (1,100,2,1,1,0,0))
 call(c,'matttotal');assert c.read16('matttotalval')==4140 and c.read('mattidx')==2
 # Score at successful arrival: 5 good survivors, wagon and exact inventory.
 put(c,'place',16);put(c,'alive',5);c.mem[L['health']:L['health']+5]=bytes([100]*5)
 for k,v in [('oxen',6),('wheels',2),('axles',2),('tongues',1),('clothes',6)]:put(c,k,v)
 for k,v in [('food',500),('ammo',100),('money',100)]:put16(c,k,v)
 for job in (1,2,3):
  put(c,'profession',job);call(c,'scorecalc');assert c.read16('pointshealth')==2500 and c.read16('pointssupply')==118 and c.read16('pointscash')==20 and c.read16('score')==2638*job,(job,c.read16('score'),c.read16('pointssupply'))
 print('PASS',bank,'168 pace/ox/weather cases, distance table, both South Pass routes, store limits, wagon scoring and three occupation multipliers',flush=True)
