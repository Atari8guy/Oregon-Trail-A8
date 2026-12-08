"""Check the assembled screen buffer and display-list transitions, not actual ANTIC emulation."""
from test import CPU,L
from collections import deque
from PIL import Image
from pathlib import Path

c=CPU();c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y')
# mock OS shadows and font selection; directly invoke scene init and update.
c.mem[0x230]=0x12;c.mem[0x231]=0x34;c.mem[0x2f4]=0x80;c.mem[0x2c4]=0x28;c.mem[0x2c7]=0x46;c.mem[0x2c6]=0;c.mem[0x200:0x202]=bytes([0x78,0x56]);c.mem[0xe078:0xe080]=bytes([0x06,0x0c,0x18,0x30,0x60,0xc0,0,0])
c.mem[L['remain']]=66
# test helper invokes assembled routine with sentinel return at mocked keyboard CIO.
def call(label):
    # Return into a small trampoline that requests a mocked blocking keyboard read.
    c.pc=L[label]
    c.push(0x9f);c.push(0xff)
    c.mem[0xa000:0xa008]=bytes([0xa2,0x60,0xa9,7,0x8d,0xa2,3,0x4c]);c.mem[0xa008:0xa00a]=bytes([0x56,0xe4])
    c.run()
call('sceneinit');call('classictravelview')
assert c.mem[0x230:0x232]==bytes([0,0x88]);assert c.mem[0x2f4]==0x84
assert c.mem[0x8800:0x881f]==bytes([0,0,80,68,0,0x90]+[4]*6+[132]+[4]*8+[2]*7+[65,0,136])
assert c.mem[0x2c6]==0x26 and c.mem[0x2c7]==0xcc
assert c.word(0x200)==L['scenedli'] and c.mem[0xd40e]==0xc0
assert c.mem[0x8478:0x8480]==c.mem[0xe078:0xe080] # slash glyph preserved
assert c.mem[0x8400+122*8:0x8400+123*8]==bytes([0,0,0,255,255,0,0,0])
base=0x9000
# Check the actual mode-4 wagon glyphs contain PF2 brown pixels (value 3, no high bit).
assert any(not v&128 and any(((b>>shift)&3)==3 for b in c.mem[0x8400+v*8:0x8400+v*8+8] for shift in (0,2,4,6)) for v in c.mem[base+200:base+320])
assert any(c.mem[base:base+160]) and any(c.mem[base+200:base+320])
def textrow(y):return ''.join(chr((x&127)+32) for x in c.mem[base+y*40:base+(y+1)*40])
for y in range(16,23):print(textrow(y))
assert not textrow(16).strip()
assert 'DATE: MARCH 1, 1848' in textrow(17)
assert 'HEALTH: GOOD' in textrow(19)
assert 'FOOD: 1200 POUNDS' in textrow(20)
assert 'NEXT LANDMARK: 66 MILES' in textrow(21)
assert all(v&128 for v in c.mem[base+640:base+920])
assert len(set(c.mem[base+320:base+640]))==1
before=bytes(c.mem[base+200:base+320]);c.mem[L['animphase']]=1;call('scenewagon');assert bytes(c.mem[base+200:base+320])!=before
# verify landmark moves right when distance falls, and snow switches ground palette
c.mem[L['remain']]=24;c.mem[L['weather']]=3;call('classictravelview');assert c.read("scground")==14 and c.mem[0x2c7]==0xcc
assert 'NEXT LANDMARK: 24 MILES' in textrow(21)
assert any(c.mem[base+240+17:base+240+21]+c.mem[base+280+17:base+280+21])
assert not any(c.mem[base+240:base+240+17]+c.mem[base+280:base+280+17])
call('sceneexit');assert c.mem[0x230:0x232]==bytes([0x12,0x34]);assert c.mem[0x2f4]==0x80;assert c.mem[0x2c4]==0x28 and c.mem[0x2c7]==0x46 and c.read('sceneactive')==0 and c.mem[0x2c6]==0 and c.word(0x200)==0x5678 and c.mem[0xd40e]==0x40
c.mem[L['place']]=7;call('sceneinit');assert c.mem[0x2c7]==0x64;call('sceneexit')
print('Mixed-mode display list, panel text, inverse rows, animated wagon, approaching icon, snow palette and restored OS display shadows verified.')

# Run the real travel loop to the first landmark, then inspect the modal screen.
m=CPU();m.run();m.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y');m.press('1')
assert m.read('sceneactive')==1 and m.read('remain')==0
assert bytes(m.mem[0x880d:0x8812])==bytes([2]*5)
assert all(m.mem[base+320+x]==122 and m.mem[base+480+x]==122 for x in range(4,36))
assert [m.mem[base+320+3],m.mem[base+320+36],m.mem[base+480+3],m.mem[base+480+36]]==[124,125,126,127]
for row in range(9,12):
 assert m.mem[base+row*40+3]==123 and m.mem[base+row*40+36]==123
msg=' '.join(''.join(chr((x&127)+32) for x in m.mem[base+row*40+5:base+row*40+36]).strip() for row in range(9,12))
print(msg)
assert 'KANSAS RIVER CROSSING.' in msg and 'LOOK AROUND? (Y/N)' in msg
# Switch to actual OS upper screen before invoking landmark renderer in separate disk test.
# This test covers the travel arrival graphics; disk_test.py covers the look-around path.
m.press('n');assert m.read('sceneactive')==0
print('Classic arrival modal, border, and text verified.')
