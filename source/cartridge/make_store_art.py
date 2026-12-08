"""Generate native ANTIC 4 store tiles. 5 colors, no dithering. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
import re
R=Path(__file__).parent
# 0 black, 1 warm tan, 2 ivory, 3 dark wood, 4 denim blue.
PAL=[(0,0,0),(220,156,89),(244,244,244),(143,76,30),(51,150,222)]
# Read the original store portrait supplied by the player. Crop at native source scale.
ref=Image.open(R/'store_reference.png').convert('RGB').crop((0,48,49,184)).resize((24,128),Image.Resampling.NEAREST)
portrait=Image.new('L',(24,128));
for y in range(128):
 for x in range(24):
  r,g,b=ref.getpixel((x,y)); v=0
  if max(r,g,b)>60:
   if b>r*1.25 and b>g*1.05: v=4
   elif r>g*1.12 and r>b*1.3: v=3
   else: v=2
   # Warm face and hands, keeping cap, shirt and apron ivory.
   if v==2 and ((8<=y<=24 and 4<=x<=10) or (17<=y<=31 and 18<=x<=23) or (45<=y<=56 and 13<=x<=21)):
    v=1
   if v==2 and 28<=y<=47 and 6<=x<=12 and (x<8 or y>39):v=3
  portrait.putpixel((x,y),v)
# Add shoe highlights and avoid relying on accidental artifact hues in portrait.
# Draw merchandise at native 48x40 pixels, with deliberate outlines and highlights.
def canvas():
 im=Image.new('L',(48,40));return im,ImageDraw.Draw(im)
def poly(d,points,c):d.polygon(points,fill=c)
def line(d,points,c,w=1):d.line(points,fill=c,width=w)
def ox(d,x,y,back=False):
 # Draw a compact but identifiable animal, with individually separated legs.
 # Black silhouette separates the two members of the yoke.
 silhouette=[(x,y+4),(x+3,y+5),(x+5,y+2),(x+7,y+2),(x+8,y+6),(x+13,y+5),(x+20,y+5),(x+26,y+7),(x+28,y+10),(x+31,y+9),(x+32,y+5),(x+33,y+5),(x+33,y+11),(x+29,y+15),(x+28,y+21),(x+28,y+29),(x+25,y+29),(x+24,y+22),(x+21,y+20),(x+17,y+20),(x+16,y+28),(x+13,y+29),(x+12,y+21),(x+9,y+20),(x+8,y+27),(x+5,y+28),(x+5,y+18),(x+2,y+16),(x,y+14)]
 poly(d,silhouette,0)
 poly(d,[(x+9,y+8),(x+14,y+6),(x+21,y+6),(x+26,y+8),(x+28,y+12),(x+26,y+18),(x+22,y+20),(x+13,y+19),(x+9,y+16)],2 if not back else 1)
 poly(d,[(x+10,y+10),(x+12,y+11),(x+14,y+17),(x+17,y+19),(x+13,y+19),(x+10,y+16)],1 if not back else 3)
 poly(d,[(x+22,y+7),(x+26,y+9),(x+27,y+13),(x+25,y+16),(x+23,y+15)],1 if not back else 3)
 for xx,dy in ((7,0),(14,1),(25,1)):
  line(d,[(x+xx,y+18),(x+xx,y+22),(x+xx-1,y+27+dy)],2 if not back else 1,2)
  line(d,[(x+xx-2,y+27+dy),(x+xx,y+27+dy)],3)
 poly(d,[(x+3,y+6),(x+7,y+6),(x+10,y+10),(x+9,y+15),(x+5,y+17),(x+1,y+14),(x+1,y+10)],2 if not back else 1)
 line(d,[(x+2,y+8),(x,y+4),(x,y+2)],1);line(d,[(x+6,y+7),(x+7,y+3),(x+9,y+2)],1)
 d.point((x+3,y+10),fill=0);line(d,[(x+1,y+13),(x+4,y+14)],3)
 line(d,[(x+27,y+11),(x+31,y+9),(x+32,y+6)],3)
 line(d,[(x+9,y+8),(x+12,y+8),(x+13,y+11)],3,2)
im,d=canvas();ox(d,12,1,True);ox(d,2,9);line(d,[(11,17),(17,9)],1,2);oxen=im
im,d=canvas();# food: flour sack, barrel, bacon and provisions
poly(d,[(5,11),(14,11),(16,15),(19,28),(17,34),(5,34),(2,29),(4,17)],2);line(d,[(6,12),(14,12)],3,2);line(d,[(5,19),(6,28),(8,32)],1);line(d,[(10,9),(12,6),(14,9)],1)
d.ellipse((21,11,36,17),fill=1);d.rectangle((21,14,36,32),fill=3);d.ellipse((21,28,36,35),fill=3);line(d,[(23,16),(23,30)],1);line(d,[(33,16),(33,30)],1);line(d,[(21,19),(36,19)],1);line(d,[(21,28),(36,28)],1)
poly(d,[(34,28),(44,25),(47,30),(44,35),(33,35),(30,32)],2);line(d,[(34,30),(43,28)],3,2);line(d,[(34,33),(44,31)],1);food=im
im,d=canvas();# leather boots, folded blue and ivory clothing
for x in (3,12):
 poly(d,[(x,9),(x+6,9),(x+5,23),(x+10,26),(x+10,32),(x-1,32),(x-1,27),(x+1,23)],3);line(d,[(x+1,11),(x+1,22),(x-1,27),(x+7,27)],1)
poly(d,[(22,17),(36,14),(45,18),(44,29),(24,32),(19,28)],4);line(d,[(22,19),(35,17),(43,20)],2);line(d,[(24,28),(43,25)],2)
poly(d,[(22,9),(32,7),(43,12),(40,20),(29,18),(21,17)],2);line(d,[(24,11),(31,12),(36,10)],1);line(d,[(30,14),(38,16)],1);clothes=im
im,d=canvas();# open cartridge box and rows of rounds
poly(d,[(6,17),(21,10),(40,13),(44,20),(41,32),(12,34),(5,28)],3);poly(d,[(6,17),(21,10),(40,13),(38,24),(12,26)],1)
poly(d,[(8,14),(12,6),(36,4),(42,11),(40,14),(21,10)],2);line(d,[(13,8),(34,6)],3)
for i in range(7):
 x=10+i*4; y=19-(i//4)*2
 line(d,[(x,y-5),(x,y+3)],3,2);line(d,[(x,y-4),(x,y+1)],2);d.point((x,y-5),fill=1)
line(d,[(11,28),(40,26)],1);ammo=im
im,d=canvas();# wheel with iron rim, wooden spokes and hub
# physical width is twice native pixel width: ellipse 17x32
for cx,cy in ((23,20),):
 d.ellipse((cx-9,cy-17,cx+9,cy+17),fill=2);d.ellipse((cx-8,cy-15,cx+8,cy+15),fill=3);d.ellipse((cx-6,cy-12,cx+6,cy+12),fill=0)
 for p in [(cx-6,cy),(cx+6,cy),(cx,cy-13),(cx,cy+13),(cx-5,cy-9),(cx+5,cy-9),(cx-5,cy+9),(cx+5,cy+9)]:line(d,[(cx,cy),p],1,2)
 d.ellipse((cx-2,cy-4,cx+2,cy+4),fill=3);d.point((cx,cy),fill=2)
wheel=im
im,d=canvas();# axle with steel collars
poly(d,[(6,28),(36,7),(40,10),(40,14),(10,35),(6,33)],3);line(d,[(8,28),(37,9)],1,2);poly(d,[(5,27),(9,24),(13,28),(13,33),(9,36),(5,33)],2);poly(d,[(34,8),(39,5),(43,9),(43,14),(39,17),(35,13)],2);line(d,[(7,29),(10,32)],3);line(d,[(37,10),(40,13)],3);axle=im
im,d=canvas();# tapered wooden wagon tongue with metal hitch
poly(d,[(6,31),(34,7),(39,7),(43,12),(11,35),(6,35)],3);line(d,[(8,31),(35,9),(39,9)],1,2);poly(d,[(37,7),(42,5),(45,9),(45,12),(41,15),(38,12)],2);d.point((42,9),fill=0);line(d,[(7,30),(11,34)],2);tongue=im
items=[oxen,food,clothes,ammo,wheel,axle,tongue]
# 3x5 font stretched to 3x7; mode 4 text has 3 color clocks + one blank.
fontspec={
'A':'0110/1001/1111/1001/1001','B':'1110/1001/1110/1001/1110','C':'0111/1000/1000/1000/0111','D':'1110/1001/1001/1001/1110','E':'1111/1000/1110/1000/1111','F':'1111/1000/1110/1000/1000','G':'0111/1000/1011/1001/0111','H':'1001/1001/1111/1001/1001','I':'1111/0010/0010/0010/1111','J':'0011/0001/0001/1001/0110','K':'1001/1010/1100/1010/1001','L':'1000/1000/1000/1000/1111','M':'1001/1111/1111/1001/1001','N':'1001/1101/1111/1011/1001','O':'0110/1001/1001/1001/0110','P':'1110/1001/1110/1000/1000','Q':'0110/1001/1001/1011/0111','R':'1110/1001/1110/1010/1001','S':'0111/1000/0110/0001/1110','T':'1111/0010/0010/0010/0010','U':'1001/1001/1001/1001/0110','V':'1001/1001/1001/0110/0110','W':'1001/1001/1111/1111/1001','X':'1001/0110/0110/0110/1001','Y':'1001/1001/0110/0010/0010','Z':'1111/0010/0100/1000/1111',
'0':'0110/1001/1001/1001/0110','1':'0010/0110/0010/0010/0111','2':'1110/0001/0110/1000/1111','3':'1110/0001/0110/0001/1110','4':'1001/1001/1111/0001/0001','5':'1111/1000/1110/0001/1110','6':'0111/1000/1110/1001/0110','7':'1111/0001/0010/0100/0100','8':'0110/1001/0110/1001/0110','9':'0110/1001/0111/0001/1110',
'.':'0000/0000/0000/0000/0010',',':'0000/0000/0000/0010/0100',':':'0000/0010/0000/0010/0000',';':'0000/0010/0000/0010/0100','?':'1110/0001/0010/0000/0010','!':'0010/0010/0010/0000/0010','-':'0000/0000/1111/0000/0000','/':'0001/0010/0010/0100/1000','(':'0010/0100/0100/0100/0010',')':'0100/0010/0010/0010/0100','$':'0111/1010/0110/0101/1110',"'":'0010/0010/0000/0000/0000','>':'1000/0100/0010/0100/1000','<':'0001/0010/0100/0010/0001','&':'0110/1000/0110/1010/0101','=':'0000/1111/0000/1111/0000','+':'0000/0010/1111/0010/0000','%':'1001/0001/0010/0100/1001','*':'0000/0101/0010/0101/0000','"':'0101/0101/0000/0000/0000'}
font=[]
for k in range(32,96):
 p=fontspec.get(chr(k),'0000/0000/0000/0000/0000').split('/');p=[p[0],p[1],p[1],p[2],p[3],p[3],p[4],'0000'];font.extend(sum((2 if v=='1' else 0)<<(6-2*x) for x,v in enumerate(row[:4])) for row in p)
# Encode each 4x8 tile, using PF3 (blue) instead of PF2 (brown) per high-bit tile.
def tiles(im,base,dedupe=False):
 m=[];g=[];seen={}
 for ty in range(im.height//8):
  for tx in range(im.width//4):
   pix=[im.getpixel((tx*4+x,ty*8+y)) for y in range(8) for x in range(4)]
   blue=pix.count(4)>pix.count(3); data=bytes(sum((3 if pix[y*4+x]==4 else (1 if blue and pix[y*4+x]==3 else pix[y*4+x]))<<(6-2*x) for x in range(4)) for y in range(8)) if blue else bytes(sum((1 if pix[y*4+x]==4 else pix[y*4+x])<<(6-2*x) for x in range(4)) for y in range(8))
   if not any(data):m.append(0);continue
   key=data
   if dedupe and key in seen:idx=seen[key]
   else:idx=base+len(g);g.append(data);seen[key]=idx
   m.append(idx+(128 if blue else 0))
 assert base+len(g)<=128
 return bytes(m),b''.join(g)
# upper and lower portrait maps use indices 64+; item maps use indices 1+.
upmap,up=tiles(portrait.crop((0,0,24,72)),64);lomap,lo=tiles(portrait.crop((0,72,24,128)),64)
# Pad font data for simple fixed copies; dedup blank tiles keeps maps compact.
up=up.ljust(432,b'\0');lo=lo.ljust(336,b'\0')
art=[tiles(i,1,True) for i in items]
assert all(len(d)<=63*8 for _,d in art)
def asm(label,b):return label+':\n'+''.join('.byte '+','.join(map(str,b[i:i+24]))+'\n' for i in range(0,len(b),24))
text=asm('mattbodyfont',bytes(font))+asm('mattuppermap',upmap)+asm('mattupper',up)+asm('mattlowmap',lomap)+asm('mattlower',lo)
for i,(m,d) in enumerate(art):text+=asm('mattitemmap'+str(i),m)+asm('mattitemdata'+str(i),d)
for label,prefix,op in [('mattitemmaplo','mattitemmap','<'),('mattitemmaphi','mattitemmap','>'),('mattitemdatalo','mattitemdata','<'),('mattitemdatahi','mattitemdata','>')]:text+=label+':\n.byte '+','.join(op+prefix+str(i) for i in range(7))+'\n'
text+=asm('mattitemlenlo',bytes(len(d)&255 for _,d in art))+asm('mattitemlenhi',bytes(len(d)>>8 for _,d in art))
(R/'store_art.inc').write_text(text)
# preview using exact tile encodings (approximate hardware colors)
def decode(m,g,base,w,h):
 im=Image.new('RGB',(w,h));
 for j,v in enumerate(m):
  if not v:continue
  tile=g[((v&127)-base)*8:((v&127)-base+1)*8]
  for y,b in enumerate(tile):
   for x in range(4):
    q=(b>>(6-2*x))&3;im.putpixel((j%(w//4)*4+x,j//(w//4)*8+y),PAL[4 if q==3 and v&128 else q])
 return im
p=Image.new('RGB',(160,160));p.paste(decode(upmap,up,64,24,72),(0,0));p.paste(decode(lomap,lo,64,24,56),(0,72))
for i,(m,d) in enumerate(art):p.paste(decode(m,d,1,48,40),(28+(i%2)*60,(i//2)*40))
p.resize((960,480),Image.Resampling.NEAREST).save(R.parent/'Oregon_Trail_A8_v066_store_art.png')
print('new native art bytes',len(up)+len(lo)+sum(len(d) for _,d in art),'item tile counts',[len(d)//8 for _,d in art])
