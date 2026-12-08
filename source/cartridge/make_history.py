from pathlib import Path
import textwrap,re,json
root=Path(__file__).resolve().parent
src=(root/'history.txt').read_text().replace('–','-').replace('—','-')
sections=re.split(r'^# (.+)\n',src,flags=re.M)[1:]
pages=[]; starts=[]
for heading,body in zip(sections[::2],sections[1::2]):
    starts.append(len(pages));lines=[]
    for paragraph in body.strip().split('\n\n'):
        if lines: lines.append('')
        for line in paragraph.splitlines():
            lines.extend(textwrap.wrap(line,36,break_long_words=True,break_on_hyphens=False))
    head=textwrap.wrap(heading.upper(),36)
    while lines:
        size=15-len(head)-1
        chunk=lines[:size];lines=lines[size:]
        if lines and lines[0]=='': lines.pop(0)
        pages.append(head+['']+chunk)
assert starts[1]==1 and len(starts)==8
count=len(pages)
menu=['HISTORY - CHAPTER SELECTION','']
for i,h in enumerate(sections[::2][1:],1):
    menu.extend(textwrap.wrap(f'{i}. {h}',36,subsequent_indent='   '))
menu+=['','Choose 1-7 to open a chapter.']
pages.append(menu)
for i,p in enumerate(pages):
    assert len(p)<=15, (i,len(p))
    p+=['']*(16-len(p))
    p.append('SPACE/FIRE: NEXT   BACKSPACE: BACK')
    p.append('SELECT - RETURN TO CHAPTER MENU')
    p.append('ESC: MAIN MENU')
    assert len(p)==19 and max(map(len,p))<=38
    b=bytes(c-32 if 32<=c<96 else c for row in p for c in ('  '+row).ljust(40).encode('ascii'))
    pages[i]=b.ljust(768,b'\0')
(root/'history_pages.bin').write_bytes(b''.join(pages))
(root/'history_count.inc').write_text(str(count))
sectors=[1434+6*i for i in range(count+1)]
(root/'history_index.inc').write_text('HISTORY_COUNT = '+str(count)+'\nHISTORY_MENU = '+str(count)+'\nhistory_lo:\n.byte '+','.join(str(x&255) for x in sectors)+'\nhistory_hi:\n.byte '+','.join(str(x>>8) for x in sectors)+'\nhistory_chapters:\n.byte '+','.join(map(str,starts[1:]))+'\n')
(root/'history_chapters.json').write_text(json.dumps(starts[1:]))
print(count,'article pages plus chapter menu; chapter starts:',starts[1:])
