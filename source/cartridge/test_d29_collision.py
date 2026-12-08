from test_d29_cart import *
for place in (4,8):
 c=boot(place);c.mem[0x9400:0x9800]=bytes(1024);c.mem[H['hax']:H['hax']+3]=bytes([255]*3)
 tree=pose(c,192,False,place);assert set(tree.flatten())==({0,1,2,3} if place==4 else {0,1,3});assert np.count_nonzero(tree[26:]==3)>0;assert np.any(tree[:2]);print('PASS tree 32 scanlines and green/brown',place)
 # Test every horizontal four-pixel trajectory against every native animal pose and stride.
 hits=misses=0
 for right,left,weight in [(212,212,20),(220,248,60),(228,252,200)]:
  for direction,code in [(1,right),(255,left)]:
   for ax in (10,11):
    c.mem[H['hax']]=ax;c.mem[H['hay']]=5;c.mem[H['hacodes']]=right;c.mem[H['hleftcodes']]=left;c.mem[H['hadir']]=direction;c.mem[H['hweights']]=weight
    a=pose(c,code,ax&1,place)
    for y in range(32):
     for x in range(-4,16,4):
      hit=any(a[y,i]!=0 for i in range(max(0,x+1),min(16,x+5)))
      alive,meat=shot(c,ax*4+x,40+y,1,0)
      assert (meat==weight)==hit,(place,code,ax,x,y,meat,hit)
      assert alive==int(not hit),(place,code,x,y,alive)
      hits+=hit;misses+=not hit
 print('PASS sprite pixel shots',place,hits,misses)
 # Check tree or rock glyphs stop only shots that intersect visible pixels.
 c.mem[H['hax']:H['hax']+3]=bytes([255]*3)
 for code in (192,196):
  a=pose(c,code,False,place);setv(c,'hpage',0x94);setv(c,'hx',10);setv(c,'hy',5);setv(c,'hcode',code);call(c,'hdraw')
  for y in range(32):
   for x in range(-4,16,4):
    hit=any(a[y,i]!=0 for i in range(max(0,x+1),min(16,x+5)))
    alive,meat=shot(c,40+x,40+y,1,0)
    assert alive==int(not hit) and meat==0,(place,code,x,y,alive,hit)
  c.mem[0x9400:0x9800]=bytes(1024)
 print('PASS terrain silhouette shots',place)
 # Actual render glyph at shot location; test both screen buffers and unchanged underlying pixel values.
 for page in (0x98,0x9c):
  setv(c,'hpage',page);c.mem[page*256:page*256+1024]=bytes(1024);setv(c,'hbx',49);setv(c,'hby',83);call(c,'hdrawbullet');code=c.mem[page*256+10*40+12];a=glyph(c,code);assert a[3,1]==2 and a.sum()==2,(page,code,a)
 print('PASS exact bullet rendering on both hidden pages',place)
 # Test horizontal muzzle coordinates via actual trigger path and bullet stepping.
 setv(c,'hpx',18);setv(c,'hpy',12);setv(c,'hdircode',7);setv(c,'hdirx',1);setv(c,'hdiry',0);setv(c,'hheld',0);setv(c,'hbullet',0);setv(c,'hfire',1)
 c.pc=H['htrigger'];until(c,H['hshoot']);assert (get(c,'hbx'),get(c,'hby'))==(18*4+9,12*8+21)
 until(c,H['hafterbullet']);assert (get(c,'hbx'),get(c,'hby'))==(18*4+13,12*8+21)
 print('PASS horizontal firing at barrel height',place)
 # Vertical/diagonal point checks using actual assembled animal tiles.
 c.mem[H['hax']]=10;c.mem[H['hay']]=5;c.mem[H['hacodes']]=220;c.mem[H['hleftcodes']]=248;c.mem[H['hadir']]=1;c.mem[H['hweights']]=60
 a=pose(c,220,False,place);checks=0
 for dx,dy in [(0,1),(0,-1),(1,1),(-1,1),(1,-1),(-1,-1),(-1,0)]:
  for sx in range(-3,20,3):
   for sy in range(-5,38,4):
    pts=[(sx+dx*((i+1)//2),sy+dy*i) for i in range(1,9)]
    hit=any(0<=x<16 and 0<=y<32 and a[y,x]!=0 for x,y in pts)
    alive,meat=shot(c,40+sx,40+sy,dx,dy)
    assert (meat==60)==hit,(place,dx,dy,sx,sy,hit,meat)
    checks+=1
 print('PASS additional directional trajectories',place,checks)
 # Move the hunter next to actual terrain tiles. Compare rendered pixel masks.
 c.mem[H['hax']:H['hax']+3]=bytes([255]*3)
 c.mem[0x9400:0x9800]=bytes(1024)
 setv(c,'hpage',0x94);setv(c,'hx',12);setv(c,'hy',8);setv(c,'hcode',192);call(c,'hdraw')
 ta=pose(c,192,False,place);ha=pose(c,208,False,place);moves=0
 for x in range(8,17):
  for y in range(4,13):
   ox=x*4-48;oy=y*8-64
   hit=any(0<=ix+ox<16 and 0<=iy+oy<32 and ta[iy+oy,ix+ox]!=0 for iy,ix in zip(*np.nonzero(ha)))
   for k,v in [('hpx',x-1),('hpy',y),('hmx',1),('hmy',0),('hdircode',7)]:setv(c,k,v)
   call(c,'hmove');assert get(c,'hpx')==(x-1 if hit else x),(place,x,y,hit,get(c,'hpx'))
   moves+=1
 print('PASS hunter movement pixel overlap',place,moves)
print('All collision tests passed')
