"""Check new opening screens and both storage backends with mocked Atari OS."""
from pathlib import Path
from test import CPU,L,DISK
import build
from collections import deque

def text(c):
 return '\n'.join(''.join(chr((v&127)+32) for v in c.mem[0xbc40+y*40:0xbc40+(y+1)*40]) for y in range(20))
class IntroCPU(CPU):
 def __init__(self):
  super().__init__();self.mem[0x58:0x5a]=bytes([0x40,0xbc]);self.mem[0x22f]=0x22;self.frames=[]
 def rd(self,ad):
  if ad==0x14 and self.pc==L['loadingloop']+3 and not self.frames:
   self.frames.append((self.read('landwhich'),self.read('landismap'),self.word(0x230),text(self),bytes(self.mem[0x8000:0x8c80]),bytes(self.mem[0x9000:0x9c80])))
  return super().rd(ad)
def check(c):
 c.run();c.press('1');assert c.read('introactive') and 'BANKER FROM BOSTON' in text(c);assert c.word(0x230)==0xa000 and c.mem[0xd40e]==0x40;assert c.mem[0x9900:0x9a40]==build.data[L['introborder']-build.origin:L['introborder']-build.origin+320]
 c.press('4');assert 'SCORE MULTIPLIER' in text(c);c.press(' ');assert 'BANKER FROM BOSTON' in text(c)
 c.press('52');assert not c.read('introactive') and 'future release' in c.out;c.press(' 1');assert c.read('introactive')
 c.press('1');assert c.read('introkind')==1 and c.read('introactive');assert c.mem[0x9000:0x9900]==Path('party_art.bin').read_bytes();assert 'NAME YOUR PARTY' in text(c)
 c.press('Alice\x1bBob\x1b'+'\x1b'*3);assert c.mem[L['name0']:L['name0']+6]==b'Alice\0';assert c.mem[L['name1']:L['name1']+4]==b'Bob\0';assert 'ASK FOR ADVICE' in text(c)
 c.press('6');assert 'APRIL OR MAY' in text(c);c.press(' ');assert 'ASK FOR ADVICE' in text(c)
 c.press('2');assert c.read('month')==4 and not c.read('introactive') and c.read('mattvisual') and c.read('mattsummarymode')
 c.press(' '+'2\r1200\r5\r4\r2\r2\r2\r6y');assert c.read('loadedwagon') and not c.read('sceneactive') and c.read16('food')==1200 and 'What is your choice?' in c.out
 if hasattr(c,'frames'):
  assert len(c.frames)==1,c.frames; i,mode,dl,txt,b1,b2=c.frames[0];raw=Path('asset0.bin').read_bytes();assert (i,mode,dl)==(0,2,0xa000) and 'NOW LOADING THE WAGON' in txt and b1+b2==raw[128:]
 # Suppress random interruptions for this scripted opening/river test.
 oldrd=c.rd
 def stable(ad):
  if ad==0xd20a and c.word(0x100+((c.sp+1)&255))==L['randomevent']+2:
   oldrd(ad);return 15
  return oldrd(ad)
 c.rd=stable
 c.press('1n');assert c.read('place')==1 and not c.read('sceneactive');c.press('1 3y');assert not c.read('loc')
 print('Classic intro: profession/help, edition return, party artwork and names, departure advice, store checkout, wagon loading and first river verified.')
if __name__=='__main__':check(IntroCPU())
