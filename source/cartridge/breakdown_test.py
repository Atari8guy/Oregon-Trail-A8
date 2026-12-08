"""Deterministic breakdown modal tests with mocked CPU/OS, no raster rendering."""
from test import CPU,L
from panel_test import begin,text
from pathlib import Path
import build
class BreakdownCPU(CPU):
    def __init__(self,part,repair):
        super().__init__();self.part=part;self.repair=repair
    def rd(self,ad):
        if ad==0xd20a:
            caller=self.mem[0x100+((self.sp+1)&255)]+256*self.mem[0x100+((self.sp+2)&255)]
            if caller==L['randomevent']+2:return 1
            if caller==L['mattbreak']+2:return self.part
            if L['mattbreakpick']<=caller<L['breakreplace']:return self.repair
            return 0
        return super().rd(ad)
def run_case(part,repair,choice,stock,result,used,delay,factory=BreakdownCPU):
    c=factory(part,repair);begin(c)
    c.mem[L['place']]=4;c.mem[L['loc']]=0;c.mem[L['remain']]=150
    for i in range(3):c.mem[L['wheels']+i]=stock
    c.mem[L['spares']]=stock*3
    c.press('1');screen='\n'.join(text(c));name=['WHEEL','AXLE','TONGUE'][part]
    assert 'BROKEN WAGON '+name in screen and 'REPAIR IT? (Y/N)' in screen,screen
    assert c.read('sceneactive') and c.word(0x230)==0x8800
    assert c.mem[0x880d:0x8812]==bytes([2]*5)
    assert c.mem[L['wheels']+part]==stock
    base=c.word(0x58)
    pose=build.data[L['brokenpose']-build.origin:L['brokenpose']-build.origin+30]
    assert b''.join(c.mem[base+r*40+28:base+r*40+38] for r in (5,6,7))==pose
    c.press('x');assert c.read('sceneactive') and c.mem[L['wheels']+part]==stock
    day=c.read16('days');c.press(choice);screen='\n'.join(text(c));assert result in screen,screen
    assert c.read16('days')==day+delay
    assert c.mem[L['wheels']+part]==stock-used and c.read('spares')==stock*3-used
    for i in range(3):
        if i!=part:assert c.mem[L['wheels']+i]==stock
    assert c.read('sceneactive');c.press(' ');assert not c.read('sceneactive') and 'What is your choice?' in c.out,c.out
    print(name,choice,result,'inventory, art, delay and return OK')
if __name__=='__main__':
    run_case(0,0,'y',2,'YOU REPAIRED THE WAGON',0,0)
    run_case(1,1,'y',2,'A SPARE PART WAS USED',1,0)
    run_case(2,0,'n',2,'A SPARE PART WAS USED',1,0)
    run_case(1,1,'Y',0,'REPAIRS COST TWO DAYS',0,2)
