from test import CPU
# Exercise the actual machine code, with keyboard and POKEY random emulated.
def play(seed):
 c=CPU();c.random.seed(seed);c.run();c.press('X\rN\r1\r300\r150\r50\r80\r70\r')
 for i in range(150):
  tail=c.out[-450:]
  if 'PLAY AGAIN (YES/NO)? ' in tail:return ('win' if 'YOU FINALLY ARRIVED' in c.out else 'death',c)
  if tail.endswith('WOULD YOU LIKE A MINISTER? ') or tail.endswith('WOULD YOU LIKE A FANCY FUNERAL? ') or tail.endswith('WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? '):key='N'
  elif tail.endswith('OR (3) CONTINUE? '):key='2' if c.read16('food')<85 and c.read16('bullets')>=40 else '3'
  elif tail.endswith('OR (2) CONTINUE? '):key='1' if c.read16('food')<85 and c.read16('bullets')>=40 else '2'
  elif tail.endswith('OR (3) WELL? '):key='2' if c.read16('food')>=18 else '1'
  elif 'TACTICS:' in tail and tail.endswith('? '):key='2'
  elif tail.endswith(' ? ') and 'TYPE ' in tail:key=tail.rsplit('TYPE ',1)[1].split()[0]
  else:raise AssertionError(tail)
  c.press(key+'\r')
 raise AssertionError('no ending')
if __name__=='__main__':
 for seed in [1,2,3,4,5,6,7,8]:
  status,c=play(seed);print(seed,status,c.read16('miles'),c.read16('turn'))
  if status=='win':break
 assert status=='win'
 c=CPU();c.run();c.press('X\rN\r5\r200\r0\r0\r0\r0\r2\r');assert 'STARVED TO DEATH' in c.out;c.press('N\rN\rY\r');assert 'TELEGRAPH' in c.out
 c.press('Y\r');assert c.out.endswith('PRESS RETURN TO BEGIN');c.press('X\r');assert c.out.endswith('DO YOU NEED INSTRUCTIONS (YES/NO)? ')
 print('death and replay tests passed')
