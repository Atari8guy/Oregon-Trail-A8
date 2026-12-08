"""Validate the actual assembled display lists and bitmap through ANTIC address rules.
No cycle-accurate video emulation; OS shadow-pointer transfer is modeled.
"""
from test import CPU,L

def antic_rows(c):
    start=c.word(0x230); pc=start; out=[]; address=0
    def fetch():
        nonlocal pc
        b=c.mem[pc];pc=(pc&0xfc00)|((pc+1)&0x3ff);return b
    for _ in range(210):
        op=fetch()
        if op==0x41:
            assert fetch()+256*fetch()==start
            assert len(out)==192
            return out
        if op==0x70:continue
        assert op in (0x4f,0x0f),hex(op)
        if op==0x4f:address=fetch()+256*fetch()
        assert (address&0xfff)+40<=4096
        out.append(address)
        address=(address&0xf000)|((address+40)&0xfff)
    raise AssertionError('missing JVB')

def check(c):
    top=c.read('top');rows=antic_rows(c)
    expected=[]
    for i in range(24):
        r=(top+i)%25;addr=0x8000+(r%12)*320+(r//12)*4096
        expected.extend(addr+j*40 for j in range(8))
    assert rows==expected
    assert c.word(0x230) in (0x7e00,0x7f00)
    assert c.mem[0x22f]==34
    return b''.join(c.mem[a:a+40] for a in rows)

c=CPU();c.run();assert 'ATARI MAINFRAME' in c.out
bitmap=check(c);assert c.read('top')==0 and any(bitmap[15*320:22*320]);c.press('X\r');check(c)
# Model a subroutine call to put; exercise every scrolling phase, more than one wrap.
for i in range(75):
    c.pc=L['put'];c.a=10;c.push(0xe4);c.push(0x55);c.mem[0x3a2]=7
    c.run();check(c)
    c.pc=L['put'];c.a=65;c.push(0xe4);c.push(0x55);c.run();check(c)
assert c.read('top')!=0
# Real input, intro text, and long journey output must keep the list valid.
c=CPU();c.run();c.press('X\rY\r');check(c);c.press('\r');check(c);c.press('\r');check(c);c.press('\r');check(c);c.press('1\r250\r200\r40\r80\r50\r');check(c);c.press('2\r2\r');check(c)
print('ANTIC display-list boundary, 192 scanlines, spare row, 75 newline transitions, input and title checks passed')
