"""Compare all barter offers and accept/reject outcomes with approved 0992 ROM.
CPU and CIO are modeled, not cycle-accurate Atari hardware.
Usage: python test_0992a_barter.py (requires approved 0992 CAR in parent directory).
"""
from pathlib import Path
import sys, struct, re, copy
sys.argv.append('--intro-only')
exec(Path('cart_test.py').read_text().split('# CPU mock')[0])
new_rom=ROM
old_rom=(ROOT.parent/'Oregon_Trail_A8_v0992.car').read_bytes()[16:]
changed=[i for i,(a,b) in enumerate(zip(old_rom,new_rom)) if a!=b]
# Only the explicitly edited text slots and menu version may change.
labels=['str56','str57','tradeintro']+[f'trade{i}' for i in range(1,14)]
allowed={0x48fd}
for k in labels:
 start=L[k]+0x200
 end=old_rom.index(0,start)+1
 allowed.update(range(start,end))
assert set(changed)<=allowed,(len(changed),set(changed)-allowed)
assert old_rom[0x40000:0x56800]==new_rom[0x40000:0x56800]

def put(c,k,v):c.mem[L[k]]=v

def put16(c,k,v):c.mem[L[k]:L[k]+2]=v.to_bytes(2,'little')

def state(c):
 for k,v in dict(alive=5,month=6,day=1,place=0,pace=1,ration=3,clothes=25,oxen=6,hardship=0,exposure=0,snowpack=0,rainpack=0,riverplace=255,edition=0,wheels=2,axles=2,tongues=2).items():put(c,k,v)
 for k,v in dict(food=1500,ammo=500,money=100,days=0).items():put16(c,k,v)
 c.mem[L['health']:L['health']+5]=bytes([100]*5);c.mem[L['illness']:L['illness']+5]=bytes(5);c.mem[L['deathpending']:L['deathpending']+5]=bytes(5)

booted={}
def trial(rom,bank,choice,answer):
 global ROM
 ROM=rom
 k=(id(rom),bank)
 if k not in booted:
  c=CartCPU(bank=bank);c.run();assert 'SELECT GAME MODE' in c.out
  booted[k]=c
 base=booted[k];c=copy.copy(base);c.mem=BankMemory(base.mem,base.mem.bank);c.keys=copy.copy(base.keys);c.random=copy.copy(base.random);c.sio_reads=[]
 state(c)
 c.mem[L["sceneactive"]]=0;c.mem[L["mattvisual"]]=0;c.out=""
 orig=c.rd
 # Only force the trade selector's RNG; weather and other random calls remain identical.
 # Force choice at the trade RNG call itself (shared rng routine checks caller).
 def rd(a):
  if a==0xd20a and c.pc==L['rng']+3:
   stackret=c.mem[0x100+((c.sp+1)&255)]+256*c.mem[0x100+((c.sp+2)&255)]
   if L['trade']<=stackret<L['tradeaccept']:return choice
  return orig(a)
 c.rd=rd
 c.mem[L['main']]=0x60
 c.pc=L['trade'];c.sp=255;c.push(6);c.push(255)
 c.mem[0x700:0x705]=bytes([0xa2,0x60,0x4c,0x56,0xe4]);c.mem[0x3a2]=7
 c.run(); prompt=c.out
 assert c.read('tradechoice')==choice,(choice,c.read('tradechoice'))
 if choice<14:c.press(answer)
 vals=tuple(c.read16(k) for k in ['food','ammo','money','days','eventptr'])+tuple(c.read(k) for k in ['oxen','clothes','wheels','axles','tongues','alive','hardship'])
 return prompt,vals

for bank in (0,127):
 for choice in range(16):
  for answer in ('y','n') if choice<14 else ('n',):
   a,old=trial(old_rom,bank,choice,answer);b,new=trial(new_rom,bank,choice,answer)
   assert old==new,(bank,choice,answer,old,new)
   if choice<14:
    m=re.fullmatch(r'A fellow traveller offers\.\.\.\n\nGive (.+)\nGet (.+)\? Y/N',a)
    assert m,(choice,repr(a))
    give,get=m.groups()
    assert b==f'A fellow traveller offers\n{get} for {give}...\nY/N',(choice,repr(b))
    assert all(len(line)<=40 for line in b.splitlines())
   else:assert a==b
 print(f'PASS boot bank {bank}: all 14 offer texts, 28 accept/decline outcomes, 2 no-offer outcomes identical inventory outcomes, correct sentence direction',flush=True)
print(f'PASS exact ROM comparison: {len(changed)} changed bytes, journal and Mainframe unchanged')
