"""Rebuild the store glyphs and splice them into the assembly source."""
import subprocess,sys
from pathlib import Path
r=Path(__file__).resolve().parent
subprocess.run([sys.executable,str(r/'make_store_art.py')],check=True)
s=(r/'trail.asm').read_text();art=(r/'store_art.inc').read_text();i=art.index('mattitemmap0:');a=s.index('mattbodyfont:\n');b=s.index('; v0.4.4:',a);s=s[:a]+art[:i]+'\n'+s[b:];a=s.index('mattitemmap0:\n');b=s.index('landend:',a);s=s[:a]+art[i:]+'\n'+s[b:];(r/'trail.asm').write_text(s)
