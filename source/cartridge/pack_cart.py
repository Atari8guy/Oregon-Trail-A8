"""Build a MaxFlash 1 MiB cartridge from the identical disk asset image."""
from pathlib import Path
import struct, subprocess, sys
import build
root=Path(__file__).resolve().parent
game_labels=dict(build.labels)
subprocess.run([sys.executable,str(root/"pack_approved_art.py")],check=True)
subprocess.run([sys.executable,str(root/"pack_disk.py")],check=True)
subprocess.run([sys.executable,str(root/"build_raft.py")],check=True)
# Assemble the RAM-resident loader and the cartridge entry separately.
def assemble(filename,origin):
    build.origin=origin;build.lines=(root/filename).read_text().splitlines();build.labels={}
    build.run(False); result=build.run(True)
    return bytes(result),dict(build.labels)
loader,labels=assemble('cart_loader.asm',0x700)
assert len(loader)==512 and labels['readrange']==0x780
boot,bl=assemble('cart_boot.asm',0xA000)
assert len(boot)==512
bank=bytearray([255])*8192
bank[:512]=boot;bank[512:1024]=loader
bank[-6:]=struct.pack('<HBBH',bl['cartboot'],0,4,bl['cartinit'])
raw=bytearray([255])*(1024*1024)
raw[:8192]=bank;raw[-8192:]=bank
# Preserve the logical sector IDs, even when there are gaps in the disk layout.
atr=(root.parent/'Oregon_Trail_A8_v090_raft.atr').read_bytes()
assert atr[:2]==b'\x96\x02' and len(atr)==16+1040*128
raw[8192:8192+len(atr)-16]=atr[16:]
raft=(root/'raft.bin').read_bytes();assert len(raft)==48*128
raw[8192+1065*128:8192+1113*128]=raft
raw[8192+1064*128:8192+1065*128]=(root/'title_logo.bin').read_bytes()[256:]
raw[8192+1667*128:8192+1675*128]=build.extra.ljust(1024,b'\0')
raw[8192+1119*128:8192+1137*128]=(root/'tomb_art.bin').read_bytes()
raw[8192+1137*128:8192+1147*128]=build.ending.ljust(1280,b"\0")
raw[8192+1147*128:8192+1151*128]=build.engrave.ljust(512,b"\0")
build.origin=0x8E00;build.lines=(root/'scores_flash.asm').read_text().splitlines();build.labels=dict(game_labels)
build.run(False);scoreio=bytes(build.run(True))
assert len(scoreio)<=768
raw[8192+1151*128:8192+1157*128]=scoreio.ljust(768,b'\0')
subprocess.run([sys.executable,str(root/'make_history.py')],check=True)
build.origin=0x9000;build.lines=((root/'history_view.asm').read_text()+'\n'+(root/'history_index.inc').read_text()).splitlines();build.labels=dict(game_labels)
build.run(False); history=bytes(build.run(True))
assert len(history)<=512
raw[8192+1429*128:8192+1433*128]=history.ljust(512,b'\0')
pages=(root/'history_pages.bin').read_bytes()
assert len(pages)==(int((root/'history_count.inc').read_text())+1)*768
page_offset=8192+1433*128
assert page_offset+len(pages)<len(raw)-8192
raw[page_offset:page_offset+len(pages)]=pages
# Keep the legacy Mainframe payload in its old allocation for binary preservation.
# New Mainframe code begins at $1800; 208 sectors at ROM $50000, past the journal.
legacy=(root/'mainframe_legacy'/'Oregon_Trail_Text_1978_v02.xex').read_bytes()
_,lo,hi=struct.unpack('<HHH',legacy[:6]); assert lo==0x2000
raw[8192+1283*128:8192+1423*128]=legacy[6:6+hi-lo+1].ljust(140*128,b'\0')
subprocess.run([sys.executable,str(root/'mainframe'/'build.py')],check=True)
xex=(root/'mainframe'/'Oregon_Trail_Mainframe_v0991c.xex').read_bytes()
magic,lo,hi=struct.unpack('<HHH',xex[:6]); assert magic==65535 and lo==0x1800
payload=xex[6:6+hi-lo+1]; assert 207*128<len(payload)<=208*128
start=8192+(2497-1)*128; assert start==0x50000
assert raw[start:start+208*128]==bytes([255])*(208*128)
raw[start:start+208*128]=payload.ljust(208*128,b'\0')
# New on-demand travel data and dedicated victory scenery; no existing asset overwritten.
scene=build.data[game_labels['scenedatastart']-0x0B00:game_labels['scenedataend']-0x0B00]
assert len(scene)<=9*128 and len(scene)>7*128
assert page_offset+len(pages)<8192+1599*128
raw[8192+1599*128:8192+1608*128]=scene.ljust(9*128,b'\0')
victory=(root/'victory_packed.bin').read_bytes();start=8192+1609*128
raw[start:start+len(victory)]=victory
assert start+len(victory)<=8192+1659*128
build.origin=0x9000;build.lines=(root/'highscores.asm').read_text().splitlines();build.labels=dict(game_labels)
build.run(False);scoreview=bytes(build.run(True));assert len(scoreview)<=1024
raw[8192+1659*128:8192+1667*128]=scoreview.ljust(1024,b'\0')
# On-demand dialogue sectors and separate grave journal writer.
subprocess.run([sys.executable,str(root/'make_dialogue.py')],check=True)
dialogue=(root/'dialogue.bin').read_bytes();assert len(dialogue)==54*128
raw[8192+1679*128:8192+1733*128]=dialogue
build.origin=0x8E00;build.lines=(root/'graves_flash.asm').read_text().splitlines();build.labels=dict(game_labels)
build.run(False);graves=bytes(build.run(True));assert len(graves)<=1024
raw[8192+1733*128:8192+1741*128]=graves.ljust(1024,b'\0')
walla=(root/'walla_packed.bin').read_bytes();start=8192+1741*128
raw[start:start+len(walla)]=walla
assert start+len(walla)<0x40000
assert start+len(walla)<=8192+1799*128
for sector,name in [(1800,'victory_pmg.bin'),(1801,'walla_pmg.bin')]:
    mask=(root/name).read_bytes();assert len(mask)==128
    offset=8192+(sector-1)*128
    assert raw[offset:offset+128]==bytes([255])*128
    raw[offset:offset+128]=mask
# Contiguous hunting module and two 1 KB region fonts; no resident RAM overwritten.
for sector,name,n in [(1802,'hunt.bin',29*128),(1831,'region_fonts.bin',16*128)]:
    blob=(root/name).read_bytes();assert len(blob)==n
    offset=8192+(sector-1)*128
    assert raw[offset:offset+n]==bytes([255])*n
    raw[offset:offset+n]=blob
# Reserved flash journal: banks $20-$27 (64 KiB), no game assets or boot bank.
assert raw[0x40000:0x50000] == bytes([255])*0x10000
for typ,name in [(42,'Oregon_Trail_A8_v100.car'),(75,'Oregon_Trail_A8_v100_MaxFlash_New.car')]:
    header=b'CART'+struct.pack('>III',typ,sum(raw)&0xffffffff,0)
    (root.parent/name).write_bytes(header+raw)
    print(f'{name}: type {typ}, {len(raw)} ROM bytes, checksum {sum(raw)&0xffffffff:08X}')
(root/'cart_symbols.txt').write_text('\n'.join(f'{k} = ${v:04X}' for k,v in (labels|bl).items()))
