import build
from pathlib import Path
root=Path(__file__).resolve().parent
mainlabels=dict(build.labels)
build.origin=0x8000;build.lines=(root/'hunt.asm').read_text().splitlines();build.labels=mainlabels.copy()
build.run(False);overlay=build.run(True)
assert len(overlay)<=29*128, len(overlay)
(root/'hunt.bin').write_bytes(overlay.ljust(29*128,b'\0'))
(root/'hunt_symbols.txt').write_text('\n'.join(f'{k} = ${v:04X}' for k,v in build.labels.items() if k not in mainlabels))
print('Hunting overlay:',len(overlay),'bytes')
