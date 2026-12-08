"""Targeted actual-ROM CPU tests for the combined fidelity build. Hardware mocked."""
import sys
sys.argv.append('--intro-only')
from pathlib import Path
exec(Path("cart_test.py").read_text().split("# CPU mock")[0])

def put(c,k,v): c.mem[L[k]]=v
def put16(c,k,v): c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')
def call(c,k):
 c.pc=L[k];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7;c.run()
def state(c):
 for k,v in dict(alive=5,month=6,day=1,place=0,pace=1,ration=3,clothes=25,oxen=6,hardship=0,exposure=0,snowpack=0,rainpack=0,riverplace=255,edition=0).items():put(c,k,v)
 for k,v in dict(food=1500,ammo=500,money=100,days=0).items():put16(c,k,v)
 c.mem[L['health']:L['health']+5]=bytes([100]*5);c.mem[L['illness']:L['illness']+5]=bytes(5);c.mem[L['deathpending']:L['deathpending']+5]=bytes(5)
for bank in (0,127):
 c=CartCPU(bank=bank);c.run();state(c)
 orig=c.rd;c.rd=lambda a: 200 if a==0xd20a else orig(a)
 for region,rates in [(0,(20,30,40)),(4,(20,30,40)),(5,(12,18,24)),(15,(12,18,24))]:
  put(c,'place',region)
  for pace,base in enumerate(rates,1):
   put(c,'pace',pace)
   for ox in range(7):
    put(c,'oxen',ox)
    for snow in (0,10,20):
     put(c,'snowpack',snow);call(c,'calcstep');v=base*min(ox,4)//4
     if snow==10:v-=v//4
     if snow==20:v//=2
     assert c.read('step')==(max(1,v) if ox else 0),(region,pace,ox,snow,c.read('step'),v)
 state(c);call(c,'daily');assert c.read16('food')==1485 and c.read16('days')==1 and c.read('hardship')==2
 put(c,'hardship',80);call(c,'stoppedday');assert c.read('hardship')==72 and c.read('pace')==1
 put(c,'hardship',0);put(c,'ration',1);put(c,'pace',3);call(c,'daily');assert c.read('hardship')==10
 state(c);put16(c,'food',0);call(c,'daily');assert c.read('hardship')>=10 and c.read('exposure')==1
 state(c);c.rd=lambda a:0 if a==0xd20a else orig(a);call(c,'infect');assert c.mem[L['illness']+1]==10 and c.read('alive')==5
 call(c,'infect');assert c.mem[L['health']+1]==0 and c.read('alive')==4 and c.mem[L['deathpending']+1]==3 and c.mem[L['health']]==100
 state(c);c.mem[L['illness']+1]=1;c.rd=lambda a:200 if a==0xd20a else orig(a);call(c,'daily');assert c.mem[L['illness']+1]==0
 # Climate: cold January in mountain zone, warm July on prairie, forced precipitation.
 state(c);put(c,'place',6);put(c,'month',1);c.rd=lambda a:0 if a==0xd20a else orig(a);call(c,'climate');assert c.read('weather')==3 and c.read('snowpack')==2
 put(c,'place',0);put(c,'month',7);call(c,'climate');assert c.read('weather')==2 and c.read('rainpack')==1
 # River depth and risk. Original game depths in feet with rounded rain contribution.
 state(c);put(c,'place',9);put(c,'rainpack',4);call(c,'riverconditions');assert c.read('depth')==22
 put(c,'place',1);put(c,'rainpack',0);call(c,'riverconditions');assert c.read('depth')==1
 call(c,'fordrisk');assert c.c
 # Barter direct accept; terminate at the main menu entry, so transaction itself is isolated.
 addr=L['main'];old=c.mem[addr];c.mem[addr]=0x60
 state(c);put(c,'tradechoice',8);call(c,'tradeaccept');assert c.read16('ammo')==400 and c.read16('food')==1540
 put(c,'tradechoice',9);put(c,'wheels',0);call(c,'tradeaccept');assert c.read16('food')==1465 and c.read('wheels')==1
 put(c,'wheels',3);call(c,'tradeaccept');assert c.read16('food')==1465 and c.read('wheels')==3
 put16(c,'food',1990);put(c,'tradechoice',8);call(c,'tradeaccept');assert c.read16('food')==1990 and c.read16('ammo')==400
 put16(c,'food',2300);call(c,'capfood');assert c.read16('food')==2000
 # Select three resting days, no mileage, full ration consumption.
 state(c);c.keys.append(ord('3'));call(c,'rest');assert c.read16('days')==3 and c.read16('food')==1455 and c.read('pace')==1
 c.mem[addr]=old
 # Year rollover after December, including food consumption.
 state(c);put(c,'month',12);put(c,'day',31);put16(c,'trailyear',1848);call(c,'daily');assert c.read('month')==1 and c.read('day')==1 and c.read16('trailyear')==1849
 # Crossing option: guide charges two sets, never cash; isolate animation/result.
 state(c);put(c,'place',12);put(c,'depth',6);put(c,'clothes',6);c.rd=lambda a:250 if a==0xd20a else orig(a)
 end=L['crossdone'];oldend=c.mem[end];c.mem[end]=0x60;call(c,'guide');assert c.read('clothes')==4 and c.read16('money')==100 and c.read('crossfailed')==0
 c.mem[end]=oldend
 # Actual loaded hunting machine code: cap applies to wagon AND displayed reward.
 H={k:int(v[1:],16) for k,v in (line.split(' = ') for line in Path('hunt_symbols.txt').read_text().splitlines())}
 c.mem[0x8000:0x8000+3200]=Path('hunt.bin').read_bytes();c.mem[H['hfoodok']]=0x60
 for food0,meat,expect in [(1900,200,100),(1950,200,50),(2000,200,0),(1990,60,10),(200,60,60)]:
  put16(c,'food',food0);c.mem[H['hmeat']:H['hmeat']+2]=meat.to_bytes(2,'little');c.pc=H['hfinish'];c.sp=255;c.push(6);c.push(255);c.run();assert c.read16('food')==food0+expect and c.mem[H['hcarrylb']]==expect
 # Score uses party hardship band, irrespective of separate survivor flags.
 state(c);put(c,'place',16);put(c,'profession',1);put(c,'hardship',70);call(c,'scorecalc');assert c.read16('pointshealth')==1500
 print('PASS bank',bank,'252 speed/snow cases; health and rations; recovery/death; climate; river depth; barter/caps; selectable rest; party health scoring; year rollover; guide; hunting capacity',flush=True)
