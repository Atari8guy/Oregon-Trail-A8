import build
from pathlib import Path
mainlabels=dict(build.labels)
build.origin=0x8000;build.lines=Path('raft.asm').read_text().splitlines();build.labels=mainlabels.copy()
build.run(False);overlay=build.run(True)
assert len(overlay)<=4096,len(overlay)
font=Path('raft_font.bin').read_bytes(); bg=Path('raft_bg.bin').read_bytes()
assert len(font)==len(bg)==1024
Path('raft.bin').write_bytes(overlay.ljust(4096,b'\0')+font+bg)
Path('raft_symbols.txt').write_text('\n'.join(f'{k} = ${v:04X}' for k,v in build.labels.items() if k not in mainlabels))
print('Rafting overlay:',len(overlay),'bytes')
