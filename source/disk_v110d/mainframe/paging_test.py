from test import CPU,L
from video_test import check
from collections import deque

c=CPU();c.run()
assert c.out.endswith('PRESS RETURN TO BEGIN')
assert c.read('top')==0
bmp=check(c);old=c.out
c.press('ABC ');assert c.out==old and check(c)==bmp
c.press(chr(155));assert c.out.endswith('DO YOU NEED INSTRUCTIONS (YES/NO)? ')
c.press('Y\r')
markers=['THIS PROGRAM SIMULATES','AMMUNITION - $1','YOU CAN SPEND ALL YOUR MONEY']
for i,marker in enumerate(markers,1):
    assert f'INSTRUCTIONS {i}/3' in c.out
    assert marker in c.out
    assert c.read('top')==0 and c.read('row')<24
    if i<3:assert markers[i] not in c.out
    old=c.out;bmp=check(c)
    c.press('ABC ');assert c.out==old and check(c)==bmp
    c.press('\r')
assert 'HOW GOOD A SHOT ARE YOU' in c.out
assert 'GOOD LUCK!!!' in c.out
assert c.read('top')==0
c.press('1\r250\r200\r40\r80\r50\r')
assert c.read16('cash')==80 and c.read16('bullets')==2000
c=CPU();c.run();c.press('\rN\r');assert 'INSTRUCTIONS 1/3' not in c.out and 'HOW GOOD A SHOT ARE YOU' in c.out
print('Return-only title, three full static pages, ignored non-Return keys, both Return codes, no-instructions path, and subsequent purchases passed')
