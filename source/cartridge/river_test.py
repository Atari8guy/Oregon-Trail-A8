"""Observe crossing frame buffers in the assembled CPU test, not ANTIC video."""
from test import CPU,L
class RiverCPU(CPU):
    def __init__(self):
        super().__init__();self.force=None;self.frames={}
    def rd(self,ad):
        if ad==0xd20a and self.word(0x100+((self.sp+1)&255))==L['randomevent']+2:
            super().rd(ad);return 15
        if ad==0xd20a and self.force is not None:return self.force
        if ad==0x14 and self.pc==L['crosswaitloop']+3:
            f=self.read('crossframe');t=self.read('animtick');key=(f,t)
            if t!=1 and key not in self.frames:
                base=self.word(0x58)
                self.frames[key]=(bytes(self.mem[base:base+920]),bytes(self.mem[0x8c00:0x9000]),self.word(0x230),self.mem[0x8812],self.mem[0x8804],self.mem[0x2f4],self.mem[0xd40e],self.mem[0x2c6],self.mem[0x2c7])
        return super().rd(ad)

def game():
    c=RiverCPU();c.mem[0xe008:0xe010]=b"!"*8;c.mem[0xe060:0xe068]=b","*8;c.mem[0xe070:0xe078]=b"."*8;c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y');c.press('1n');assert c.read('loc')==1 and c.read('place')==1;c.press('1 ');assert 'RIVER CROSSING' in c.out;return c

def panel(buf):return ''.join(chr((v&127)+32) for v in buf[640:920])
def panel_header(buf):return ''.join(chr((v&127)+32) for v in buf[:80])
def position(frame):return (21,20,20,19,18,17,17,16,15,14,14,13,12,11,11,10)[frame]
def sprite(buf,frame):
    x=position(frame)
    return b''.join(buf[y*40+x:y*40+x+9] for y in range(7,10))
def sprite_bounds(buf):
    xs=[x for y in range(7,10) for x in range(9,31) if 192<=buf[y*40+x]<=248]
    assert xs
    return min(xs),max(xs)
# For each tile compare the CPU-rendered glyph to pixel-level reference composition.
import build
base=build.low[L['crossbaseart']-0x2000:L['crossbaseart']-0x2000+112]
sprites=build.low[L['crossspriteart']-0x2000:L['crossspriteart']-0x2000+456]
def expected_bg(f,y,x):
    near=max(0,16-(15-f)*2);far=66-(15-f)*2
    d=near-(2*(y-2)+(x-8))
    if d>0: code=7 if d==1 else 8 if d==2 else 2
    else:
        d=far-(2*(y-2)+(x-8))
        code=2 if d<=0 else 9 if d==1 else 10 if d==2 else 1
    return code,base[(code-1)*8:code*8]
def verify_composite(frame,buf,font,method,fail):
    pose=4 if fail and frame>=8 else (frame&1) if method==0 else method+1
    m=build.low[L['crossart'+str(pose)]-0x2000:L['crossart'+str(pose)]-0x2000+27]
    n=0
    for i,v in enumerate(m):
        y=7+i//9;x=position(frame)+i%9
        code,bg=expected_bg(frame,y,x)
        actual=buf[y*40+x]; glyph=font[(actual&127)*8:(actual&127)*8+8]
        if v==0: assert glyph==bg;continue
        assert actual&128
        fg=sprites[(v-64)*8:(v-63)*8]
        expected=bytes(sum((((b>>k)&3) if ((a>>k)&3)==1 else ((a>>k)&3))<<k for k in (0,2,4,6)) for a,b in zip(fg,bg))
        assert glyph==expected,(frame,i,glyph,expected)
        n+=1
    assert n>0

poses={}
for key,force,method,fail in [('1',7,0,0),('2',7,1,0),('3',7,2,0),('1',0,0,1),('2',0,1,1)]:
    c=game();c.force=force;c.press(key+(" " if fail else ""))
    assert c.read('crossmethod')==method and c.read('crossfailed')==fail and c.read('loc')==0 and not c.read('sceneactive')
    assert c.mem[0x2f4]==0x80 and c.mem[0xd40e]==0x40
    assert len(c.frames)==(10 if fail else 16),list(c.frames)
    first=c.frames[(0,12)][0];last,tiles,dl,irq,former,font,nmi,pf2,pf3=c.frames[(9 if fail else 15,48 if fail else 90)]
    assert (dl,irq,former,font,nmi,pf2,pf3)==(0x8800,4,2,0x8c,0x40,0,0x36)
    assert first[2*40+8:2*40+32]==bytes([11]+[5]*22+[122])
    assert first[15*40+8:15*40+32]==bytes([13]+[6]*22+[123])
    assert first[3*40+9]==121
    assert last[3*40+9]==(135 if fail else 130)
    assert first[14*40+30]==130
    assert 'KANSAS RIVER CROSSING' in panel_header(first)
    assert 'APRIL' in panel_header(first) or 'MARCH' in panel_header(first)
    assert tiles[121*8:122*8]==bytes([0x55]*8)
    assert tiles[8:16]==b"!"*8 and tiles[96:104]==b","*8 and tiles[112:120]==b"."*8
    if not fail:
        assert last[14*40+30]==121
        assert 'YOU CROSSED THE RIVER SAFELY.' in panel(last)
    else:
        # Failure report layout and actual losses checked in refinement081_test.py.
        assert sprite(last,9)!=sprite(c.frames[(7,12)][0],7)
    if method==0 and not fail:
        assert c.frames[(0,12)][1][512:728]!=c.frames[(1,12)][1][512:728]
    lastframe=9 if fail else 15
    assert set(c.frames)=={(f,12) for f in range(lastframe)}|{(lastframe,48 if fail else 90)}
    for (frame,tick),(buf,font,*_) in c.frames.items():
        verify_composite(frame,buf,font,method,fail)
        left,right=sprite_bounds(buf)
        assert position(frame)<=left<=right<position(frame)+9
    assert sprite_bounds(last)[0]<sprite_bounds(first)[0]
    poses[(method,fail)]=sprite(last,lastframe)
    print('Crossing',method,'failure' if fail else 'success','right-to-left sprite positions, reversed banks, 12-tick delay, artwork, outcome and restoration OK')
assert len(set(poses.values()))>=4
c=game();c.press('5');assert not c.frames and c.read('loc')==1
print('Returning to the menu does not start a crossing.')
# Actual XL/XE screen location, after loading Kansas landmark art over font RAM.
c=RiverCPU();c.mem[0x58:0x5a]=bytes([0x40,0xbc]);c.mem[0x22f]=0x22
for off,ch in [(8,b'!'),(96,b','),(112,b'.')]:c.mem[0xe000+off:0xe008+off]=ch*8
c.run();c.press('11'+'\x1b'*5+'1'+' '+'2\r1200\r5\r4\r2\r2\r2\r6y');before=len(c.sio_reads);c.press('1y')
assert c.read('landwhich')==1 and c.read('sceneactive') and len(c.sio_reads)-before==41
c.press('  ');assert not c.read('sceneactive');c.press('1 ');c.force=7;c.press('3')
assert len(c.frames)==16 and not c.read('sceneactive') and c.mem[0x22f]==0x22
last,tiles,dl,irq,former,font,nmi,pf2,pf3=c.frames[15,90]
assert (dl,irq,former,font,nmi,pf2,pf3)==(0x8800,4,2,0x8c,0x40,0,0x36)
assert 'YOU CROSSED THE RIVER SAFELY.' in panel(last)
assert tiles[121*8:122*8]==b'\x55'*8 and tiles[8:16]==b'!'*8
print('Kansas artwork -> exit -> ferry crossing on actual $BC40 screen: font, solid water, no DLI, footer, DMA restoration verified.')
