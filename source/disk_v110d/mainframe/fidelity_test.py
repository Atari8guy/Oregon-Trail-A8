from test import CPU,L

def put16(c,k,v):
    a=L[k];c.mem[a:a+2]=v.to_bytes(2,'little')
def run_at(label,stop,values,roll=99):
    c=CPU()
    for k,v in values.items():put16(c,k,v)
    if 'shot' in values:put16(c,'shotunits',300*values['shot'])
    c.mem[L['shoot']]=0x60
    c.mem[L[stop]]=0x60
    c.mem[0x3a2]=7
    c.mem[0xd014]=14
    orig=c.rd
    c.rd=lambda a:roll if a==0xd20a else orig(a)
    c.pc=L[label];c.push(0xe4);c.push(0x55);c.run()
    return c
# BASIC 2610,2630: 48-2*t food, 10+3*t ammo.
c=run_at('huntnormal','eatcommon',{'shot':3,'food':100,'bullets':100})
assert (c.read16('food'),c.read16('bullets'))==(142,81)
# BASIC 3130,3170,3300: distinct tactics and knife injury only >4.
for tactic in (2,4):
 for shot in (1,2,4,5,9):
    c=run_at('ridertruth','events',{'friendly':0,'tactic':tactic,'shot':shot,'miles':500,'bullets':1000})
    assert c.read16('bullets')==1000-80-shot*(40 if tactic==2 else 30)
    assert c.read16('miles')==(500 if tactic==2 else 475)
    assert c.read16('doctor')==int(shot>4)
# BASIC 4450-4470: food/clothes losses regardless of message.
for shot in (0,1,2,5,9):
 c=run_at('event12','mountains',{'shot':shot,'food':150,'bullets':500,'clothes':100})
 assert (c.read16('bullets'),c.read16('clothes'),c.read16('food'))==(500-20*shot,100-4*shot,150-8*shot)
# BASIC 6310: 97.5% threshold for well-fed, after mild branch fails.
for roll in (194,195):
 c=run_at('illness','mountains',{'ration':3,'misc':30,'miles':1000},roll)
 assert c.read16('misc')==(25 if roll==194 else 20)
 assert c.read16('doctor')==int(roll==195)
# BASIC 5030: cold at a blizzard causes illness; adequate medicine prevents immediate death.
c=run_at('blizzard','nextturn',{'ration':2,'clothes':0,'misc':40,'food':100,'bullets':1000,'miles':1200},0)
assert c.read16('misc')==28 and c.read16('blizzardflag')==1
assert c.read16('food')==75 and 'MILD ILLNESS' in c.out
print('19 targeted fidelity checks passed')
