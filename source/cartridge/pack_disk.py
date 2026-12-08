import pathlib,struct,build,subprocess,sys
root=pathlib.Path(__file__).parent
subprocess.run([sys.executable,str(root/"build_hunt.py")],check=True)
low=build.low; high=build.high
assert len(low)<=192*128 and len(high)<=52*128
# Reuse the same assembler for the boot program.
build.origin=0x700;build.lines=(root/'boot.asm').read_text().splitlines();build.labels={}
build.run(False);boot=build.run(True)
assert len(boot)==512 and build.labels['readrange']==0x780
image=bytearray(1040*128)
used=set()
def put(sector,blob):
 n=(len(blob)+127)//128; allocation=set(range(sector,sector+n)); assert not (used & allocation), (sector,used & allocation); assert max(allocation)<=1040; used.update(allocation)
 offset=(sector-1)*128;image[offset:offset+len(blob)]=blob
put(1,boot);put(5,low);put(200,high);put(252,build.aux)
assert len(build.aux)<=26*128
put(1015,(root/"supplies_art.bin").read_bytes())
sectors=list(map(int,(root/'sectors.txt').read_text().split(',')))
for i,sector in enumerate(sectors):
 b=(root/f'packed{i}.bin').read_bytes();assert len(b)%128==0;put(sector,b)
 assert sector+len(b)//128<=1041
hunt=(root/"legacy_hunt.bin").read_bytes(); assert len(hunt)==25*128
put(278,hunt[:11*128]);put(1030,hunt[11*128:22*128]);put(197,hunt[22*128:])
put(931,(root/"party_art.bin").read_bytes())
for i in range(19): put(949+i,(root/f'overlay{i}.bin').read_bytes())
logo=(root/'title_logo.bin').read_bytes();assert len(logo)==384
put(968,logo[:256]) # last logo sector is now in cartridge extension
header=struct.pack('<HHHB',0x296, len(image)//16,128,0)+bytes(9)
assert len(header)==16
out=root.parent/'Oregon_Trail_A8_v090_raft.atr';out.write_bytes(header+image)
print('Internal cartridge staging image:',len(image),'bytes; not a playable disk distribution.')
