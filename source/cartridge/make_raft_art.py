from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np
# ANTIC 4: black, blue, white, green; inverse tiles substitute brown for green.
font=np.zeros((128,8,4),dtype=np.uint8)
letters={'A':'010 101 111 101 101','B':'110 101 110 101 110','C':'011 100 100 100 011','D':'110 101 101 101 110','E':'111 100 110 100 111','F':'111 100 110 100 100','G':'011 100 101 101 011','H':'101 101 111 101 101','I':'111 010 010 010 111','J':'001 001 001 101 010','K':'101 101 110 101 101','L':'100 100 100 100 111','M':'101 111 111 101 101','N':'101 111 111 111 101','O':'010 101 101 101 010','P':'110 101 110 100 100','Q':'010 101 101 110 011','R':'110 101 110 101 101','S':'011 100 010 001 110','T':'111 010 010 010 010','U':'101 101 101 101 111','V':'101 101 101 101 010','W':'101 101 111 111 101','X':'101 101 010 101 101','Y':'101 101 010 010 010','Z':'111 001 010 100 111','0':'111 101 101 101 111','1':'010 110 010 010 111','2':'110 001 010 100 111','3':'110 001 010 001 110','4':'101 101 111 001 001','5':'111 100 110 001 110','6':'011 100 110 101 010','7':'111 001 010 010 010','8':'010 101 010 101 010','9':'010 101 011 001 110',':':'000 010 000 010 000','.':'000 000 000 000 010','-':'000 000 111 000 000','/':'001 001 010 100 100','!':'010 010 010 000 010','(':'001 010 010 010 001',')':'100 010 010 010 100','?':'110 001 010 000 010',"'":'010 010 000 000 000'}
for c,p in letters.items():
 font[ord(c)-32,1:6,:3]=np.array([[int(x)*2 for x in row] for row in p.split()])
# Allocate graphics glyphs and preserve text glyphs.
lookup={}; nextcode=64
def tile(a,inv=False):
 global nextcode
 a=np.array(a,dtype=np.uint8);key=a.tobytes()
 if key not in lookup:
  assert nextcode<128,nextcode
  lookup[key]=nextcode;font[nextcode]=a;nextcode+=1
 return lookup[key]+128*inv
# Background has smooth 45-degree edges (one tile per char row).
# row left = 16-row; water width 30 tiles. Offset within row slopes left.
bg=np.zeros((24,40),dtype=np.uint8)
for r in range(22):
 for c in range(40):
  a=np.zeros((8,4),dtype=np.uint8)
  for y in range(8):
   l=4*(16-r)-y//2; rr=l+120
   for x in range(4):
    v=c*4+x
    a[y,x]=1 if l<=v<rr else (0 if l-16<=v<l or rr<=v<rr+16 else 3)
  bg[r,c]=tile(a)
# Sprite tiles use water as background, except bank signs and path use black.
def sprite(rows,inv=False):
 a=np.array([[int(x) for x in row] for row in rows],dtype=np.uint8)
 assert a.shape[0]%8==0 and a.shape[1]%4==0,a.shape
 return [tile(a[y:y+8,x:x+4],inv) for y in range(0,len(a),8) for x in range(0,a.shape[1],4)]
# More defined wagon on angled timber raft, 16x24 color pixels.
a=Image.new('L',(16,24),1);d=ImageDraw.Draw(a)
d.polygon([(0,17),(9,12),(15,15),(15,19),(6,23),(0,20)],fill=0)
d.polygon([(1,17),(9,13),(14,15),(14,18),(6,21),(1,19)],fill=3)
for x,y in [(2,16),(5,15),(8,14)]:d.line((x,y,x+5,y+3),fill=0)
d.line((2,19,6,21,13,17),fill=3)
# wagon bed and wheels
d.polygon([(3,12),(11,9),(14,12),(14,15),(6,18),(3,16)],fill=0)
d.line((4,15,12,12),fill=3);d.point((6,16),fill=2);d.point((12,14),fill=2)
# canvas and visible dark opening
d.polygon([(3,7),(5,4),(10,2),(13,3),(15,7),(14,12),(7,15),(3,13)],fill=0)
d.polygon([(4,7),(6,5),(10,3),(13,4),(14,7),(13,11),(7,14),(4,12)],fill=2)
d.ellipse((4,8,7,12),fill=0);d.point((5,12),fill=3)
d.line((10,4,11,5,12,8,12,11),fill=3);d.point((9,11),fill=3)
raft=sprite([''.join(map(str,row)) for row in np.asarray(a)],True)
rock=sprite(['111111111111','111000011111','110222200111','102222222011','022222222201','000220000001','110000000111','111111111111'])
rock+=sprite(['111111111111','111101111111','111020011111','110222020111','102222222001','022022222201','000000000011','111111111111'])
# Match the diagonal bank beneath each sprite. Sign x=47-row; path x=45-row.
def bankbase(offset,w,h):
 a=Image.new('L',(w,h));p=a.load()
 for y in range(h):
  edge=4*(46-offset)-y//2
  for x in range(w):p[x,y]=1 if x<edge else (0 if x<edge+16 else 3)
 return a
# White arrow with broad head and brown post. Use green from normal palette
# for the surrounding bank; use a black post outlined in white.
a=bankbase(47,12,24);d=ImageDraw.Draw(a)
d.polygon([(0,12),(1,3),(4,6),(10,0),(12,3),(6,9),(9,12)],fill=2)
d.line((5,11,5,19),fill=0,width=2);d.line((5,11,5,18),fill=2);d.line((3,19,7,19),fill=2)
sign=sprite([''.join(map(str,row)) for row in np.asarray(a)])
# Original black bank with just two bright winding wheel tracks.
# No white landing strip or stipple; stay within bank pixels.
a=bankbase(45,16,24);d=ImageDraw.Draw(a)
base=np.asarray(a).copy()
for shift in (0,5):
 pts=[(9+shift,0),(7+shift,5),(8+shift,9),(5+shift,14),(4+shift,18),(1+shift,23)]
 d.line(pts,fill=2,width=1)
arr=np.asarray(a).copy();arr[base!=0]=base[base!=0]
path=sprite([''.join(map(str,row)) for row in arr])
# Whitewater: decorative broken streaks, independent of hazard placement.
foam=sprite(['11111111','11111111','12211111','11122211','11111111','11111221','11111111','11111111'])
foam+=sprite(['11111111','11122111','12221111','11111111','11112221','11111111','11221111','11111111'])
foam+=sprite(['11111111','11111111','11221111','12112211','11111121','11122111','11111111','11111111'])
foam+=sprite(['11111111','11111221','11122111','12211111','11111111','11111211','11222111','11111111'])
# Rounded corner glyphs for the ANTIC 4 top/bottom of the popup.
border=[]
for mask in [1,2,4,8,5,9,6,10]:
 a=np.zeros((8,4),np.uint8)
 if mask&1:a[0:2,:]=2
 if mask&2:a[-2:,:]=2
 if mask&4:a[:,0]=2
 if mask&8:a[:,-1]=2
 if mask==5:a[0,0:2]=0;a[1,0]=0
 if mask==9:a[0,2:4]=0;a[1,3]=0
 if mask==6:a[7,0:2]=0;a[6,0]=0
 if mask==10:a[7,2:4]=0;a[6,3]=0
 border.append(tile(a))
# output font and river map as direct-load data.
packed=((font[:,:,0]<<6)|(font[:,:,1]<<4)|(font[:,:,2]<<2)|font[:,:,3]).tobytes()
Path('raft_font.bin').write_bytes(packed);Path('raft_bg.bin').write_bytes(bg.tobytes()+bytes(64))
def data(n,v):return n+':\n.byte '+','.join(map(str,v))+'\n'
Path('raft_art.inc').write_text(data('rraftart',raft)+data('rrockart',rock)+data('rsignart',sign)+data('rpathart',path)+data('rborder',border)+data('rfoamart',foam))
print('graphics glyphs',nextcode-64)
