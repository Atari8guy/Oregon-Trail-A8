from pathlib import Path
from PIL import Image
import numpy as np
R=Path(__file__).parent
# 4 records, 32 bytes each: X position, color, size, scanline, count, 27 bytes.
# Each bit is one color clock, or two in double-width mode.
records={i:[] for i in range(19)}
def image(i):
 b=(R/f'asset{i}.bin').read_bytes();p=np.frombuffer(b[128:],np.uint8)
 return np.stack([p>>6,(p>>4)&3,(p>>2)&3,p&3],-1).reshape(160,160)
def add(i,x,y,mask,color,size=0,base=16):
 mask=np.asarray(mask,bool);assert mask.shape[1]==8 and 0<len(mask)<=27
 bits=np.packbits(mask,axis=1).ravel().tobytes(); assert len(records[i])<4
 records[i].append(bytes([48+x,color,size,y+base,len(mask)])+bits+bytes(27-len(bits)))
# Select alternating stripe pixels inside the existing flags, preserving outlines.
# Two normal-width players cover each flag's width; one per 8 color clocks.
for i,x,y,h,canton in [(3,91,30,12,5),(5,87,38,16,5)]:
 q=image(i);m=np.zeros((h,16),bool)
 for j in range(h):
  for k in range(16):
   v=q[y+j,x+k]
   if i==3: # gray stripes; don't overwrite blue sky or outline
    m[j,k]=(v==3 and not(k<canton and j<5))
   else: # brown stripes, not the white stripes or sky
    m[j,k]=(v==3 and not(k<canton and j<5))
 for k in (0,8):add(i,x+k,y,m[:,k:k+8],0x44)
# Recolor the visible gray/pink portion of the Independence foreground trunk.
q=image(0);add(0,8,72,q[72:99,8:16]==2,0x36)
# Selected gray trunk/branch areas in other landscapes (not gray rocks).
for i,x,y,h,idx in [(13,8,40,16,1),(13,16,40,16,1),(16,8,56,8,2),(16,16,56,8,2),(9,144,56,8,2)]:
 q=image(i);add(i,x,y,q[y:y+h,x:x+8]==idx,0x36)
# Kansas River: retain the original brown branch/trunk pixels, not green leaves.
q=image(1); a=np.zeros((160,160,3),float)
a[:,8:152]=np.asarray(Image.open(R/'kansas_tree_reference.png').convert('RGB'))
r,g,b=a.transpose(2,0,1)
brown=(r>g*1.25)&(g>b*1.12)&(r>65)
pal=np.array(list((R/'asset1.bin').read_bytes()[:80])).reshape(20,4)
v=pal[np.arange(160)[:,None]//8,q]
mask=brown&(q!=0)&(~np.isin(v,[0x36,0x38,0x3a]))
mask[:,:112]=False;mask[98:]=False
for _ in range(4):
 n,x,y=max((mask[y:y+27,x:x+8].sum(),x,y) for y in range(73) for x in range(112,145))
 add(1,x,y,mask[y:y+27,x:x+8],0x36)
 mask[y:y+27,x:x+8]=False
# Use the supplied original party composition. Retain white, blue and brown;
# purple dress is added by an independently positioned pair of sprites.
im=Image.open(R/'party_reference.png').convert('RGB').resize((144,52),Image.Resampling.BOX)
a=np.asarray(im,float);r,g,b=a.transpose(2,0,1);mx=a.max(2);mn=a.min(2)
q=np.zeros((56,160),np.uint8);z=np.where(mx<62,0,np.where((r>g*1.15)&(r>b*1.12)&(mn<165),3,np.where((b>r*1.13)&(b>g*1.05)&(mn<170),1,2))).astype(np.uint8)
q[2:54,8:152]=z
purple=(r>g*1.32)&(b>g*1.4)&(r>85)&(b>95)
mask=np.zeros_like(q,bool);mask[2:54,8:152]=purple
ys,xs=np.where(mask);print('party purple extent',xs.min(),xs.max(),ys.min(),ys.max())
# 2 players, up to 16 horizontal color clocks; split as required.
for x in range(int(xs.min()),int(xs.max())+1,8):
 if len(records[18])>=4:break
 m=mask[:,x:x+8]; rows=np.where(m.any(1))[0]
 if len(rows):
  y=int(rows.min());end=int(rows.max())+1
  for yy in range(y,end,27):
   if len(records[18])<4:add(18,x,yy,m[yy:min(end,yy+27)],0x64,base=24)
packed=((q[:,0::4]<<6)|(q[:,1::4]<<4)|(q[:,2::4]<<2)|q[:,3::4]).tobytes();(R/'party_art.bin').write_bytes(packed.ljust(18*128,b'\0'))
for i,rr in records.items(): (R/f'overlay{i}.bin').write_bytes(b''.join(rr).ljust(128,b'\0'))
# Preview exactly the indexed pixels + masks, with approximate colors.
colors={0:(0,0,0),1:(90,160,245),2:(245,245,245),3:(166,90,30)};rgb=np.array([colors[i] for i in range(4)],np.uint8)[q]
for rec in records[18]:
 x,c,s,y,n=rec[:5];x-=48;y-=24
 for j,bb in enumerate(rec[5:5+n]):
  for k in range(8):
   if bb&(128>>k):rgb[y+j,x+k]=(185,75,190)
Image.fromarray(rgb).resize((640,224),Image.Resampling.NEAREST).save(R.parent/'Oregon_Trail_A8_v0663_party_preview.png')
print('overlays',[(i,len(rr)) for i,rr in records.items() if rr])
