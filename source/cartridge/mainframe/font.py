from pathlib import Path
# Original, hand-built 4x7 terminal alphabet (5 pixel cell, 1 pixel gap).
patterns={
'A':'6 9 9 F 9 9 9','B':'E 9 9 E 9 9 E','C':'7 8 8 8 8 8 7','D':'E 9 9 9 9 9 E','E':'F 8 8 E 8 8 F','F':'F 8 8 E 8 8 8','G':'7 8 8 B 9 9 7','H':'9 9 9 F 9 9 9','I':'E 4 4 4 4 4 E','J':'3 1 1 1 1 9 6','K':'9 A C C A A 9','L':'8 8 8 8 8 8 F','M':'9 F F 9 9 9 9','N':'9 D D B B 9 9','O':'6 9 9 9 9 9 6','P':'E 9 9 E 8 8 8','Q':'6 9 9 9 B A 5','R':'E 9 9 E A 9 9','S':'7 8 8 6 1 1 E','T':'F 4 4 4 4 4 4','U':'9 9 9 9 9 9 6','V':'9 9 9 9 9 6 6','W':'9 9 9 9 F F 9','X':'9 9 6 6 6 9 9','Y':'9 9 9 6 4 4 4','Z':'F 1 2 4 8 8 F','0':'6 9 B D 9 9 6','1':'4 C 4 4 4 4 E','2':'6 9 1 2 4 8 F','3':'E 1 1 6 1 1 E','4':'2 6 A A F 2 2','5':'F 8 8 E 1 1 E','6':'6 8 8 E 9 9 6','7':'F 1 2 2 4 4 4','8':'6 9 9 6 9 9 6','9':'6 9 9 7 1 1 6',' ':'0 0 0 0 0 0 0','?':'6 9 1 2 4 0 4','!':'4 4 4 4 4 0 4','.':'0 0 0 0 0 0 4',',':'0 0 0 0 0 4 8',':':'0 4 0 0 4 0 0',';':'0 4 0 0 4 4 8','-':'0 0 0 F 0 0 0','/':'1 1 2 4 4 8 8','(':'2 4 8 8 8 4 2',')':'4 2 1 1 1 2 4',"'":'4 4 8 0 0 0 0','"':'A A 0 0 0 0 0','$':'4 7 C 6 3 E 4','+':'0 4 4 F 4 4 0','=':'0 0 F 0 F 0 0','&':'4 A A 4 B A 5','%':'9 1 2 4 8 8 9'}
patterns.update({'\\':'8 8 4 2 2 1 1','_':'0 0 0 0 0 0 F','*':'0 A 4 F 4 A 0','[':'4 4 4 4 4 4 4','^':'4 A 0 0 0 0 0','<':'1 2 4 8 4 2 1','>':'8 4 2 1 2 4 8'})
font=[]
for k in range(32,96):font.append([int(x,16)<<4 for x in patterns.get(chr(k),patterns['?']).split()]+[0])
lines=['fontlo:', '.byte '+','.join('<glyph'+str(i) for i in range(64)), 'fonthi:', '.byte '+','.join('>glyph'+str(i) for i in range(64))]
for i,b in enumerate(font):lines+=['glyph'+str(i)+':','.byte '+','.join(map(str,b))]
rows=[0x8000+(i%12)*320+(i//12)*4096 for i in range(25)]
for k,values in [('rowlo',[r&255 for r in rows]),('rowhi',[r>>8 for r in rows]),('shift',[i*5%8 for i in range(64)]),('bytecol',[i*5//8 for i in range(64)])]:lines += [k+':','.byte '+','.join(map(str,values))]
# ANTIC display-list fetch wraps at 1 KB boundaries. Two page-aligned
# lists, each entirely inside one 1 KB region, permit atomic high-byte swaps.
for name,addr in [('displaylist',0x7e00),('displaylist2',0x7f00)]:
 lines += [f'.org ${addr:04X}',name+':','.byte $70,$70,$70']
 for r in rows[:24]:lines += ['.byte $4F,'+str(r&255)+','+str(r>>8)+','+','.join(['$0F']*7)]
 lines += ['.byte $41,<'+name+',>'+name]
Path('font.inc').write_text('\n'.join(lines)+'\n')
