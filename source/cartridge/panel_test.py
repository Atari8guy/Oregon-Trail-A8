from test import CPU,L
from pathlib import Path
import build

def text(c):
 base=c.word(0x58)
 return [''.join(chr((v&127)+32) for v in c.mem[base+y*40:base+(y+1)*40]) for y in range(24)]

def begin(c):
 c.mem[0x58:0x5a]=bytes([0x40,0xbc]);c.mem[0x22f]=0x22
 c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')

def verify_panel(c):
 assert c.read('introactive') and c.read('sceneactive') and c.word(0x230)==0xa000 and c.mem[0x2f4]==0xe0
 assert c.mem[0x2c4]==0x9a and c.mem[0x2c5]==0x0e and c.mem[0x2c6]==0
 base=c.word(0x58)
 for sym,offset in [('panelhead',0),('panelbody',80),('panelfoot',760)]:
  ptr=0xa000+L[sym]-L['paneldl'];assert c.word(ptr+1)==base+offset,(sym,c.word(ptr+1),base+offset)
 assert 'PRESS SPACE BAR TO CONTINUE' in text(c)[19],text(c)
 assert c.mem[0x9900:0x9a40]==build.data[L['introborder']-build.origin:L['introborder']-build.origin+320]

def check(c):
 begin(c)
 for i,name in enumerate(['MILES HENDRICKS','SARAH MILLER','MILES HENDRICKS','SARAH MILLER']):
  c.press('0');verify_panel(c);assert name in '\n'.join(text(c)),text(c);c.press(' ');assert not c.read('introactive') and not c.read('sceneactive')
 print('Traveller rotation, decorative frame, footer, and menu return OK.')
 for place,width in [(1,632),(2,300),(9,400),(12,800)]:
  c.mem[L['place']]=place;c.mem[L['loc']]=1;c.press('1');verify_panel(c);screen='\n'.join(text(c));depth=c.read('depth');assert 'CROSSING' in screen and str(width)+' FEET ACROSS' in screen and str(depth)+' FEET DEEP' in screen,screen
  c.press(' ');assert not c.read('introactive') and f'Depth (feet): {depth}' in c.out,c.out
  c.press('5');assert c.read('loc')==1
 print('All four river briefings: width, same simulation depth, date, frame, footer, and return OK.')

if __name__=='__main__':check(CPU())
