"""Graphical store regression checks, including both fonts and palette boundaries."""
from test import CPU,L
import build
from pathlib import Path

def row(c,y):return ''.join(chr(x+32) if x<64 else '#' for x in c.mem[0x8c00+y*40:0x8c00+(y+1)*40])
def screen(c):return '\n'.join(row(c,y) for y in range(24))
def initial(prof='1',cls=CPU):
 c=cls();c.run();c.press('1'+prof+'\x1b'*5+'1');assert 'GENERAL STORE' in screen(c) and c.read('mattsummarymode')==1;c.press('\r');return c

def check(cls=CPU):
 c=initial(cls=cls);assert '40.00' in screen(c)
 assert c.read('mattvisual')==1 and c.mem[0x2f4]==0x98 and c.word(0x230)==0x8800 and c.word(0x200)==L['mattdlitop']
 assert c.mem[0x2c4]==0xca and c.mem[0x2c7]==0x9a
 assert c.mem[0x8c00+8:0x8c00+40]==bytes([127]*32)
 assert bytes(c.mem[0x8800:0x8820])==bytes([0,0,80,68,0,140,2,2,4,130,2,2,2,130,2,130,2,2,130,4,4,4,4,4,4,132,2,2,2,65,0,136])
 assert any(c.mem[0x8600:0x87b0]) and any(c.mem[0x9600:0x9750])
 assert c.mem[0x8400:0x8600]==c.mem[0xe000:0xe200]
 assert c.mem[0xd01d]==2 and c.mem[0xd000:0xd003]==bytes([48,56,64])
 # Validate that each item uses its own native artwork and all maps refer to valid tiles.
 for i,qty in enumerate(('3','1001','5','50','2','1','3')):
  assert c.read('mattidx')==i
  m=L[f'mattitemmap{i}'];d=L[f'mattitemdata{i}'];end=L[f'mattitemmap{i+1}'] if i<6 else L['mattitemmaplo']
  b=bytes(c.mem[m:m+60]);g=bytes(c.mem[d:end]);assert len(g)%8==0
  assert all((v&127)<=len(g)//8 for v in b)
  assert bytes(c.mem[0x9408:0x9408+len(g)])==g
  assert b==b''.join(bytes(c.mem[0x8c00+621+j*40:0x8c00+633+j*40]) for j in range(5))
  c.press(qty+'\r')
 assert '530.20' in screen(c) and c.read('mattsummarymode') and c.read16('money')==1600 and c.read16('food')==0
 assert c.mem[0x9400:0x9600]==c.mem[0xe000:0xe200]
 assert c.mem[0x8813:0x8819]==bytes([2]*5+[0x82]) and c.mem[0x8819]==0x82
 c.press('2'+'1000\r');assert '530.00' in screen(c)
 c.press('6n');assert c.read16('money')==1600 and c.read('mattsummarymode')
 c.press('6y');assert c.read16('money')==1070 and c.read16('food')==1000 and c.read16('ammo')==1000 and c.read('oxen')==6 and c.read('wheels')==2 and c.read('axles')==1 and c.read('tongues')==3 and c.read('spares')==6
 assert c.mem[0x2f4]==0x80 and not c.read('mattvisual')
 # fort store uses the same art and warning path, but correct name and prices
 c.mem[L['place']]=3;c.mem[L['loc']]=1;c.press('9');assert 'FORT KEARNY' in screen(c) and 'TRAIL SUPPLY STORE' in screen(c);c.press('2');assert '0.25' in screen(c);c.press('1\r6y');assert c.read16('food')==1001 and c.read16('money')==1069 and c.read('cashfrac')==15
 c.press('2');assert '1069.75' in c.out
 print('Seven item screens, welcome, graphical summary, revisions, exact cents, fort pricing, checkout and display restoration verified.')

if __name__=='__main__':
 check()
 f=initial('3');f.press('6\r');f.press('2000\r');assert 'MORE THAN YOU CAN AFFORD' in row(f,21) and f.read('mattvisual')==1;f.press(' 9999\r');assert 'WILL NOT FIT' in row(f,21) and f.read('mattvisual')==1;f.press(' 100\r0\r0\r0\r0\r0\r');assert '260.00' in screen(f) and f.read16('money')==400;f.press('6y');assert f.read16('money')==140
 z=initial();z.press('0\r'*7+'6');assert 'NEED OXEN' in screen(z)
 a=initial();a.press('3\r1000\r5\r');before=bytes(a.mem[0x8c00+14*40:0x8c00+21*40]);bill=row(a,22);a.press('200\r');assert a.read('mattvisual')==1 and a.word(0x230)==0x8800 and a.mem[0x2f4]==0x98
 assert 'THAT QUANTITY WILL NOT FIT.' in row(a,21) and 'PRESS A KEY TO TRY AGAIN.' in row(a,23) and row(a,22)==bill
 assert bytes(a.mem[0x8c00+14*40:0x8c00+21*40])==before and a.word(L['cart']+6)==0
 a.press(' ');assert not row(a,21).strip() and not row(a,23).strip() and row(a,13)[10:14]=='    '
 a.press('2');assert row(a,13)[10]=='2';a.press('\x08');assert row(a,13)[10]==' ';a.press('20\r');assert a.word(L['cart']+6)==20 and a.read('mattidx')==4
 print('Affordability, no-oxen guard, invalid ammunition, warning clearing, backspace and artwork preservation verified.')
