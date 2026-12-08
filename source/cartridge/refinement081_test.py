"""Check the new purchase prices and failed-crossing report on assembled 6502 code."""
import sys
sys.argv.append('--intro-only')
from test import CPU,L
from panel_test import begin,text
from store_test import screen
from pathlib import Path
from cart_test import CartCPU

def check(c):
    begin(c)
    # Fort Laramie 50% markup. Unit price, selected qty, and line total all visible.
    c.mem[L['place']]=5;c.mem[L['loc']]=1;c.press('7')
    st=screen(c);print(st,flush=True)
    for val in ('60.00','0.30','15.00','3.00','PARTS EACH $15.00'):
        assert val in st,val
    c.press('2'+'100\r');assert '100 @0.30 / 30.00' in screen(c),screen(c)
    c.press('6y')
    c.mem[L['place']]=1;c.mem[L['loc']]=1;c.press('1 ')
    assert 'RIVER CROSSING' in c.out,c.out
    food=c.read16('food');ox=c.read('oxen');days=c.read16('days')
    orig=c.rd; observed=[]
    def rd(ad):
        if ad==0xd20a:return 0
        if ad==0x14 and c.pc==L['crosswaitloop']+3 and c.read('animtick')==48 and not observed:
            base=c.word(0x58);observed.append(bytes(c.mem[base+7*40:base+10*40]))
        return orig(ad)
    c.rd=rd;c.press('2')
    assert observed and c.read('crossframe')==9 and c.read('sceneactive')==1
    assert c.read('crossfoodlost')==min(food,40) and c.read16('food')==food-min(food,40)
    assert c.read('oxen')==ox and c.read('crossoxlost')==0
    assert c.read16('days')==days
    base=c.word(0x58);rows=text(c);print('\n'.join(rows),flush=True)
    assert 'WAGON TIPPED OVER WHILE AFLOAT.' in rows[7]
    assert 'YOU LOSE:' in rows[8] and '40 POUNDS OF FOOD' in rows[9]
    assert 'PARTY HEALTH SUFFERED.' in rows[10]
    assert 'PRESS SPACE BAR TO CONTINUE' in rows[21]
    for y in range(6,13):
        assert c.mem[0x8809+y-6]==2
        assert c.mem[base+y*40+3]==(127 if y==6 else 124 if y==12 else 125)
        assert c.mem[base+y*40+36]==(127 if y==6 else 124 if y==12 else 126)
    assert c.mem[base+3*40+10]==121 and c.mem[base+14*40+10]==121
    c.press(' ');assert c.read('sceneactive')==0 and c.read('loc')==0 and c.read16('days')==days+1
    print('PASS: real fort price, wreck pause, exact losses, white frame, acknowledgement and display restore',flush=True)
if __name__=='__main__':
    check(CPU())
    for bank in (0,127):check(CartCPU(bank=bank))
