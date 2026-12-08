"""Generate hires portrait knockout tiles and PM masks from approved store art.
Hi-res set bits force COLPF1 luminance even when player graphics have priority.
Clear exactly the pairs covered by the masks so PM hue AND luminance survive.
"""
from pathlib import Path
import re
p=Path(__file__).parent
s=(p/'trail.asm').read_text(); original=(p/'store_art.inc').read_text()
def arr(name):
 m=re.search(r'^'+name+r':\n((?:\.byte [^\n]+\n)+)',original,re.M)
 return bytes(int(x) for line in m.group(1).splitlines() for x in line[6:].split(','))
def directive(name,a):return name+':\n'+''.join('.byte '+','.join(map(str,a[i:i+24]))+'\n' for i in range(0,len(a),24))
def replace(name,a):
 global s
 s,n=re.subn(r'^'+name+r':\n((?:\.byte [^\n]+\n)+)',directive(name,a),s,flags=re.M);assert n==1

def convert(upper):
 mp=arr('mattuppermap' if upper else 'mattlowmap'); src=arr('mattupper' if upper else 'mattlower'); h=72 if upper else 56
 dst=bytearray(len(src)); masks=[bytearray(h) for _ in range(4)]
 for y in range(h):
  for x in range(24):
   v=mp[y//8*6+x//4]; t=v&127
   if not t:continue
   i=(t-64)*8+y%8; shift=6-2*(x%4);n=(src[i]>>shift)&3
   if not n:continue
   blue=n==3 and v&128; warm=n==1 or (n==3 and not blue)
   player=None
   if upper:
    if warm:player=x//8
    elif blue and x<8:player=3
   else:
    if (blue and y<48) or (warm and y>=48):player=x//8
    # apron specks and the first two shoe scanlines remain white, not blue.
   if player is None:dst[i]|=3<<shift
   else:masks[player][y]|=128>>(x%8)
 return dst,masks
up,um=convert(True); low,lm=convert(False)
replace('mattupper',up);replace('mattmask',b''.join(um[:3]));replace('mattbluepm',um[3]);replace('mattlowerpm',b''.join(lm[:3]));
# Original lower multicolor tiles are still used in all merchandise screens.
s=s.replace('LDA mattupper,X\nJSR mattmonobyte','LDA mattupper,X').replace('LDA mattupper+256,X\nJSR mattmonobyte','LDA mattupper+256,X')
s=s.replace('LDA mattlower,X\nJSR mattlowconvert','LDA mattsummarymode\nBEQ mattlowernative1\nLDA mattlowhires,X\nJMP mattlowerwrite1\nmattlowernative1:\nLDA mattlower,X\nmattlowerwrite1:')
s=s.replace('LDA mattlower+256,X\nJSR mattlowconvert','LDA mattsummarymode\nBEQ mattlowernative2\nLDA mattlowhires+256,X\nJMP mattlowerwrite2\nmattlowernative2:\nLDA mattlower+256,X\nmattlowerwrite2:')
a=s.index('mattlowconvert:');b=s.index('mattdl:',a);s=s[:a]+directive('mattlowhires',low)+s[b:]
# row 8 and row 10 interrupts switch waistcoat hue; reset skin before hands.
s=s.replace('.byte 0,0,80,68,0,140,2,2,4,130,2,2,2,2,2,2,2,2,130,4,4,4,4,4,4,132,2,2,2,65,0,136','.byte 0,0,80,68,0,140,2,2,4,130,2,2,2,130,2,130,2,2,130,4,4,4,4,4,4,132,2,2,2,65,0,136')
a=s.index('mattdlitop:');b=s.index('mattdlimiddle:',a)
s=s[:a]+s[a:b].replace('mattdlimiddle','mattwaistdli')+'''mattwaistdli:
PHA
STA $D40A
LDA #$36
STA $D012
STA $D013
LDA #<mattrestoreface
STA $0200
LDA #>mattrestoreface
STA $0201
PLA
RTI
mattrestoreface:
PHA
STA $D40A
LDA #$3A
STA $D012
STA $D013
LDA #<mattdlimiddle
STA $0200
LDA #>mattdlimiddle
STA $0201
PLA
RTI
'''+s[b:]
# Prevent stale shoe/brown palette during next frame even if OS VBI updates late.
a=s.index('mattdlitop:');b=s.index('mattwaistdli:',a);s=s[:a]+s[a:b].replace('LDA #$84','LDA #$3A\nSTA $D012\nSTA $D013\nSTA $D014\nLDA #$84',1)+s[b:]
(p/'trail.asm').write_text(s)
