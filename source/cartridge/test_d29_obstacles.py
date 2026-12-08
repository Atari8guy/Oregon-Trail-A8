from test_d29_cart import *
for place in (4,8):
 c=boot(place);c.mem[H['hax']:H['hax']+3]=bytes([255]*3)
 # Inspect actual placed terrain in the generated background, before clearing it for trajectories.
 for i,lab in [(3,'hmclump' if place==8 else 'hpclump'),(5,'hmspecial' if place==8 else 'hpspecial')]:
  x=c.mem[H['htreex']+i];y=c.mem[H['htreey']+i];a=0x9400+y*40+x
  codes=[c.mem[a+dy*40+dx] for dy in range(4) for dx in range(4)]
  assert codes==list(c.mem[H[lab]:H[lab]+16]),(place,i,codes)
 print('PASS actual placed obstacle maps',place)
 for lab in (('hmclump','hmspecial') if place==8 else ('hpclump','hpspecial')):
  c.mem[0x9400:0x9800]=bytes(1024)
  setv(c,'hpage',0x94);setv(c,'hx',10);setv(c,'hy',5);c.a=H[lab]&255;c.x=H[lab]>>8;call(c,'hdrawcustom')
  codes=list(c.mem[H[lab]:H[lab]+16]);a=np.vstack([np.hstack([glyph(c,x) for x in codes[j:j+4]]) for j in range(0,16,4)])
  hits=misses=0
  for y in range(32):
   for x in range(-4,16,4):
    hit=any(a[y,i]!=0 for i in range(max(0,x+1),min(16,x+5)))
    alive,meat=shot(c,40+x,40+y,1,0)
    assert alive==int(not hit) and meat==0,(place,lab,x,y,alive,hit)
    hits+=hit;misses+=not hit
  print('PASS obstacle trajectories',lab,hits,misses)
