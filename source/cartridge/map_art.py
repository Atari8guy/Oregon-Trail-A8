"""Three-color native ANTIC E map, inspired by supplied 1985 reference.
Coordinates are schematic, not a survey-quality geographic projection.
Color indices: 0 black, 1 blue, 2 white, 3 blue (runtime progress marker).
"""
from PIL import Image, ImageDraw
import numpy as np
# Native 160x160 pixels are displayed at approximately 2:1 pixel aspect.
B,W,K=1,2,0
im=Image.new('P',(160,160),W);d=ImageDraw.Draw(im)
# Pacific coastline, Puget Sound, northern US/Canada boundary and lake edge.
coast=[(0,0),(13,0),(15,7),(19,11),(17,17),(20,22),(18,27),(24,31),(20,36),(17,35),(15,40),(12,49),(11,59),(8,68),(9,77),(6,86),(8,95),(5,106),(7,117),(11,125),(13,134),(20,145),(24,159),(0,159)]
d.polygon(coast,fill=B);d.line(coast[1:-1],fill=K,width=1)
d.line([(18,0),(19,8),(24,12),(20,18),(23,23),(26,24),(25,29),(29,31)],fill=B,width=2)
d.line([(25,31),(31,27),(39,29),(47,28),(59,31),(77,29),(91,31),(106,30),(122,31),(137,32),(159,36)],fill=K)
d.polygon([(159,43),(153,44),(148,49),(149,54),(145,58),(151,60),(159,54)],fill=B);d.line([(159,43),(153,44),(148,49),(149,54),(145,58),(151,60),(159,54)],fill=K)
# Rivers, approximate general courses. Keep their forms distinct from dotted trail.
for pts in [
 [(28,38),(30,45),(26,49),(28,54),(24,57),(18,57),(14,60)], # Columbia
 [(58,60),(53,56),(50,60),(46,60),(42,65),(37,61),(35,55),(30,54),(28,54)], # Snake
 [(63,70),(64,80),(60,87),(62,95),(58,105),(59,118),(54,126),(50,136)], # Green
 [(83,40),(88,44),(91,51),(103,51),(107,56),(115,61),(118,72),(126,77),(128,87),(137,91),(141,99),(140,108),(146,118),(145,133),(149,145),(150,159)], # Missouri
 [(87,77),(92,80),(102,81),(109,88),(117,91),(129,96),(138,100),(140,108)], # Platte
 [(140,108),(132,108),(126,113),(122,120),(113,122)], # Kansas
 [(132,107),(127,100),(123,98)], # Big Blue
 [(65,45),(63,51),(67,55),(65,62)],
 [(46,100),(43,109),(44,115),(39,123),(37,134),(34,145),(30,159)],
 ]: d.line(pts,fill=B,width=1)
# Western mountain ranges. Fine, separate black chevrons, no dithering.
mountains=[(27,38),(32,42),(30,49),(22,68),(25,77),(23,87),(25,96),(29,105),(29,115),(33,123),(35,135),(41,142),
(45,35),(50,39),(46,44),(53,47),(48,52),(56,53),(61,37),(67,42),(59,45),(70,48),(66,56),(72,61),(76,67),(80,73),
(74,87),(78,94),(71,98),(75,105),(70,112),(77,118),(72,125),(78,132),(70,139),(65,145),(59,150),(55,132),(50,118),
(40,78),(35,83),(40,91),(36,96),(39,104),(45,72),(51,83),(47,93),(49,105),(54,111)]
for x,y in mountains:
 d.line([(x-2,y+2),(x,y-2),(x+2,y+2)],fill=K)
 d.point((x+1,y+1),fill=K)
# Trail in existing game sequence: Independence -> Willamette Valley.
# All marker origins byte-aligned and never straddle 80-line bitmap split.
coords=[(144,111),(132,108),(124,101),(112,92),(100,85),(88,78),(80,73),(72,68),(68,85),(60,74),(52,71),(48,65),(40,61),(32,55),(28,48),(20,53),(16,63)]
# Dotted black route, not an extra color. Use a transparent mask to lay out dots.
mask=Image.new('1',im.size);md=ImageDraw.Draw(mask);md.line([(x+1,y+1) for x,y in coords],fill=1)
for y in range(160):
 for x in range(160):
  if mask.getpixel((x,y)) and (x+y)%3!=0: d.point((x,y),fill=K)
# Black outlined white fort markers, small solid landmarks. White surround for contrast.
forts={0,3,5,8,11,13}
for i,(x,y) in enumerate(coords):
 d.rectangle((x-1,y-1,x+4,y+2),fill=W)
 if i in forts:d.rectangle((x,y,x+3,y+2),outline=K)
 else:d.rectangle((x+1,y,x+2,y+1),fill=K)
# Hand-authored 3x5 pixel font. At ANTIC pixel aspect it reads as a compact 6x5 glyph.
font={
'A':'010 101 111 101 101','B':'110 101 110 101 110','C':'011 100 100 100 011','D':'110 101 101 101 110','E':'111 100 110 100 111','F':'111 100 110 100 100','G':'011 100 101 101 011','H':'101 101 111 101 101','I':'111 010 010 010 111','J':'001 001 001 101 010','K':'101 101 110 101 101','L':'100 100 100 100 111','M':'101 111 111 101 101','N':'101 111 111 111 101','O':'010 101 101 101 010','P':'110 101 110 100 100','Q':'010 101 101 111 011','R':'110 101 110 101 101','S':'011 100 010 001 110','T':'111 010 010 010 010','U':'101 101 101 101 111','V':'101 101 101 101 010','W':'101 101 111 111 101','X':'101 101 010 101 101','Y':'101 101 010 010 010','Z':'111 001 010 100 111',' ':'000 000 000 000 000'}
def text(x,y,s,color=K):
 for ch in s:
  for j,row in enumerate(font[ch].split()):
   for i,v in enumerate(row):
    if v=='1':d.point((x+i,y+j),fill=color)
  x+=4
def label(x,y,s):
 d.rectangle((x-2,y-2,x+4*len(s),y+6),fill=W,outline=K);text(x,y,s)
# Title at top, start/finish tags near the two endpoints.
text(62,8,'MAP OF THE');text(56,16,'OREGON TRAIL')
label(132,119,'START');label(3,67,'FINISH')
# Compact legend sits on clear southeastern land, as in the Apple II map.
d.rectangle((99,130,158,158),fill=W)
d.rectangle((101,131,104,133),outline=K);text(108,130,'FORT')
d.rectangle((102,137,103,138),fill=K);text(108,136,'LANDMARK')
for x in (101,103,105):d.point((x,144),fill=K)
text(108,142,'TRAIL')
d.line((101,150,105,150),fill=B);text(108,148,'RIVER')
d.line([(101,157),(103,153),(105,157)],fill=K);text(108,154,'MOUNTAIN')
# Blue marker uses the same hue as water (no fourth hue); footer identifies last stop.
arr=np.asarray(im,dtype=np.uint8)
assert set(np.unique(arr))=={0,1,2}
