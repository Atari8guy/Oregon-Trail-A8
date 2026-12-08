; On-demand Oregon Top Ten editor page; normal OS font, fixed columns.
; Entry after the resident loader has blanked the display.
LDA #$E0
STA $02F4
STA $D409
LDA #<hsheading
LDX #>hsheading
JSR print
LDA #0
STA hsidx
hsdisplay:
LDX hsidx
LDA hslo,X
BNE.S hsnonempty
LDA hshi,X
BEQ hsempty
hsnonempty:
LDA hsoff,X
CLC
ADC #<hsnames
PHA
LDA #>hsnames
ADC #0
TAX
PLA
JSR print
LDA #15
STA $55
LDX hsidx
LDA hslo,X
PHA
LDA hshi,X
TAX
PLA
JSR number
LDA #24
STA $55
LDX hsidx
LDA hshi,X
CMP #>6000
BCC.S hscheckadv
BNE.S hsguide
LDA hslo,X
CMP #<6000
BCS.S hsguide
hscheckadv:
LDX hsidx
LDA hshi,X
CMP #>3000
BCC.S hsgreen
BNE.S hsadv
LDA hslo,X
CMP #<3000
BCC.S hsgreen
hsadv:
LDA #<hsadvtext
LDX #>hsadvtext
JMP hsrating
hsguide:
LDA #<hsguidetext
LDX #>hsguidetext
JMP hsrating
hsgreen:
LDA #<hsgreentext
LDX #>hsgreentext
JMP hsrating
hsempty:
LDA #<hsemptytext
LDX #>hsemptytext
hsrating:
JSR print
LDA #155
JSR put
INC hsidx
LDA hsidx
CMP #10
BCC hsdisplay
LDA hsstatus
CMP #2
BNE.S hsprompt
LDA #<hsfailedtext
LDX #>hsfailedtext
JSR print
hsprompt:
LDA #<hsquestion
LDX #>hsquestion
JSR print
JSR restoretransition
JSR key
CMP #89
BEQ.S hshelp
CMP #121
BNE.S hsreturn
hshelp:
JSR clear
LDA #<hshelptext
LDX #>hshelptext
JSR print
JSR key
hsreturn:
JSR blanktransition
JSR fontinit
JSR restoretransition
JMP title
hsheading:
.text '           The Oregon Top Ten\n\nName           Points   Rating\n------------------------------------\n'
hsguidetext:
.text 'Trail guide'
hsadvtext:
.text 'Adventurer'
hsgreentext:
.text 'Greenhorn'
hsemptytext:
.text '---            ---      ---'
hsfailedtext:
.text '\nSave error: scores in RAM.\n'
hsquestion:
.text '\nWould you like to see how\npoints are earned? Y/N'
hshelptext:
.text 'POINTS ARE EARNED FOR\n\nSurvivors: 200-500 each by health.\nWagon: 50. Oxen: 4 each.\nClothes and spare parts: 2 each.\nFood: 1 per 25 lb.\nBullets: 1 per 50. Cash: 1 per $5.\nBanker x1, carpenter x2, farmer x3.\n\nPress SPACE to return.'
