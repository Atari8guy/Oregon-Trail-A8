from pathlib import Path
p=Path('trail.asm');s=p.read_text();start=s.index('classicmenu:\n');end=s.index('classic8:\n',start);b=s[start:end]
# The existing title and event details remain; the status block is inserted before the event.
b=b.replace('JSR print\nLDA eventptr','JSR print\nLDA loc\nBEQ.S classicnostatus\nJSR locationstatus\nclassicnostatus:\nLDA eventptr',1)
b=b.replace('LDA #<str35\nLDX #>str35\nJSR print\nJSR key','JSR locationstore\nBCC.S classicoldoptions\nLDA #<locationoptions\nLDX #>locationoptions\nJMP classicprintoptions\nclassicoldoptions:\nLDA #<str35\nLDX #>str35\nclassicprintoptions:\nJSR print\nLDA loc\nBEQ.S classicreadkey\nJSR locationinverse\nclassicreadkey:\nJSR key')
b=b.replace('CMP #55\nBEQ storecheck','CMP #55\nBEQ trade')
b=b.replace('CMP #57\nBEQ.S quit','CMP #57\nBEQ.S classicbuy\nCMP #81\nBEQ.S quit\nCMP #113\nBEQ.S quit')
b=b.replace('JMP main\n', 'JMP main\nclassicbuy:\nJSR locationstore\nBCS shop\nJMP quit\n',1)
s=s[:start]+b+s[end:]
# New code in resident low segment; no old strings modified.
new=r''' ; Carry set only at a landmark that offers purchases.
locationstore:
LDA loc
BEQ.S locationnostore
LDX place
LDA types,X
CMP #1
BEQ.S locationhasstore
locationnostore:
CLC
RTS
locationhasstore:
SEC
RTS
locationstatus:
LDA #<locationweather
LDX #>locationweather
JSR print
LDX weather
LDA weatherlo,X
PHA
LDA weatherhi,X
TAX
PLA
JSR print
LDA #<locationhealth
LDX #>locationhealth
JSR print
LDA #100
STA scenehealth
LDX #4
locationhealthloop:
LDA health,X
BEQ.S locationhealthnext
CMP scenehealth
BCS.S locationhealthnext
STA scenehealth
locationhealthnext:
DEX
BPL.S locationhealthloop
LDA scenehealth
CMP #75
BCS.S locationgood
CMP #50
BCS.S locationfair
CMP #25
BCS.S locationpoor
LDA #<str76
LDX #>str76
JMP locationhealthprint
locationgood:
LDA #<str77
LDX #>str77
JMP locationhealthprint
locationfair:
LDA #<str78
LDX #>str78
JMP locationhealthprint
locationpoor:
LDA #<str79
LDX #>str79
locationhealthprint:
JSR print
LDA #<locationpace
LDX #>locationpace
JSR print
LDX pace
LDA pacelo,X
PHA
LDA pacehi,X
TAX
PLA
JSR print
LDA #<locationration
LDX #>locationration
JSR print
LDX ration
LDA ratlo,X
PHA
LDA rathi,X
TAX
PLA
JSR print
LDA #<str12
LDX #>str12
JMP print
; Title, location, miles, date occupy rows 0-3. Invert all four status
; rows, including blank cells, using standard ANTIC 2 screen codes.
locationinverse:
CLC
LDA SAVMSC
ADC #160
STA @PTR
LDA SAVMSC+1
ADC #0
STA @PTR+1
LDY #0
locationinverseloop:
LDA (PTR),Y
ORA #128
STA (PTR),Y
INY
CPY #160
BCC.S locationinverseloop
RTS
locationweather:
.text 'Weather: '
locationhealth:
.text '\nHealth: '
locationpace:
.text 'Pace: '
locationration:
.text '\nRations: '
locationoptions:
.text '9. Buy supplies\n0. Talk to people\nQ. Abandon journey\nWhat is your choice? '
'''
s=s.replace('mainend:\n',new+'mainend:\n',1)
# The old title is already printed in both menus; retain exactly.
p.write_text(s)
