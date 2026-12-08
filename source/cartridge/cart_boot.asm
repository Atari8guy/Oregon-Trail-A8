; Present identically in bank 0 and bank 127 for both MaxFlash revisions.
cartboot:
SEI
LDA #0
STA $D40E
STA $D400
STA $022F
LDX #0
copyresident:
LDA $A200,X
STA $0700,X
LDA $A300,X
STA $0800,X
INX
BNE copyresident
JMP $0700
cartinit:
RTS
.org $A200
