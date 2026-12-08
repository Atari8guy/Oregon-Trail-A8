"""Full game route tests, CPU mock (not video/audio emulation)."""
import sys
sys.argv.append('--intro-only')
from diagonal_test import MiniCPU,R,L

def begin(bank):
 c=MiniCPU(bank=bank);c.keyboard=None;c.stick=15;c.run()
 assert 'SELECT GAME MODE' in c.out
 c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
 assert 'What is your choice?' in c.out
 c.mem[L['place']]=15;c.mem[L['loc']]=1;c.mem[L['remain']]=0
 c.mem[L['miles']:L['miles']+2]=(1849).to_bytes(2,'little')
 c.pc=L['main'];c.run();c.press('1');assert 'Raft down the Columbia River' in c.out
 assert c.mem[0x2f4]==0xe0
 return c

def run_mode(bank,land):
 c=begin(bank); before=c.read16('food'); days=c.read16('days');money=c.read16('money'); ammo=c.read16('ammo'); names=bytes(c.mem[L['name0']:L['name0']+40]);
 c.press('3');assert c.read('place')==15 and c.read16('food')==before and c.mem[0x2f4]==0x80
 c.press('1');c.press('1');assert 'RAFTING THE COLUMBIA' in c.out
 c.press('\x1b');assert c.read('place')==15 and c.read16('days')==days and c.mem[0x2f4]==0x80
 c.press('1');c.press('1');assert c.read16('food')==before and c.read16('ammo')==ammo
 c.stick=lambda z: (7 if z.rv('rlane')< (25 if land and z.rv('rprogress')>=175 else 24) else 15) if land else 15
 c.press(' ');assert c.mem[0x2f4]==0x90
 for i in range(50):
  if c.rv('rlanded')!=0:break
  c.press(' ')
 else:raise AssertionError('no finish')
 if c.rv('rlanded')==2:c.press(' ')
 assert c.rv('rlanded')==(1 if land else 2),(c.rv('rlanded'),c.rv('rprogress'),c.read('alive'))
 assert c.rv('rsigncount')==3
 loss=c.word(R['rloss']);assert c.read16('food')==before-loss
 assert c.read16('money')==money and bytes(c.mem[L['name0']:L['name0']+40])==names
 alive=c.read('alive');food=c.read16('food');ration=c.read('ration')
 c.press(' ')
 assert c.read('place')==(16 if land else 15)
 assert c.read16('miles')==(2029 if land else 1849)
 assert c.read16('days')==days+2
 assert c.read16('food')==max(0,food-2*alive*ration)
 if land:
  assert c.read('sceneactive') and c.read('landwhich')==19
  c.press(' ')
 assert c.mem[0x2f4]==0x80 and not c.read('sceneactive') and c.mem[0x22f]==0x22
 assert c.mem.bank is None and not c.mem.romwrites
 assert ('JOURNEY COMPLETE' in c.out) if land else ('What is your choice?' in c.out)
 print('PASS',bank,'landing' if land else 'miss', 'loss',loss,'survivors',alive,flush=True)
 return c
if __name__=='__main__':
 run_mode(0,True);run_mode(127,False)
 c=begin(127);c.pause_at=1861;c.press('2');assert c.read('place')==15 and not c.read('loc') and c.read16('miles')>1849;assert c.mem[0x2f4]==0x80
 print('PASS overland choice and font restoration',flush=True)
