; History reader at $9000. Article pages retain their original positions.
; Chapter menu is a separate page. FIRE is edge-triggered, independent of CIO.
history_start:
LDA #0
STA history_index
STA history_fireheld
STA history_selectheld
history_show:
JSR introexit
JSR clear
LDA #0
STA $022F
STA $D400
LDX history_index
LDA history_lo,X
STA $08F0
LDA history_hi,X
STA $08F1
LDA SAVMSC
STA $08F2
LDA SAVMSC+1
STA $08F3
LDA #6
STA $08F4
JSR $0780
LDA #$22
STA $022F
LDA #0
JSR introenter
history_key:
LDA $D01F
AND #2
BNE.S history_selectrelease
LDA history_selectheld
BNE.S history_pollfire
LDA #1
STA history_selectheld
LDA history_index
CMP #HISTORY_MENU
BEQ.S history_pollfire
JMP history_contents
history_selectrelease:
LDA #0
STA history_selectheld
history_pollfire:
LDA $D010
BNE.S history_release
LDA history_fireheld
BNE.S history_keyboard
LDA #1
STA history_fireheld
JMP history_next
history_release:
LDA #0
STA history_fireheld
history_keyboard:
LDA CH
CMP #255
BEQ history_key
JSR key
CMP #27
BEQ history_exit
CMP #32
BEQ.S history_next
CMP #31
BEQ.S history_next
CMP #13
BEQ.S history_next
CMP #126
BEQ.S history_back
CMP #30
BEQ.S history_back
CMP #60
BEQ.S history_back
LDX history_index
CPX #HISTORY_MENU
BNE.S history_key
CMP #49
BCC.S history_key
CMP #56
BCS.S history_key
SEC
SBC #49
TAX
LDA history_chapters,X
JMP history_set
history_next:
LDA history_index
BEQ.S history_contents
CMP #HISTORY_MENU
BEQ.S history_first
CMP #HISTORY_COUNT-1
BEQ.S history_contents
CLC
ADC #1
JMP history_set
history_first:
LDA history_chapters
JMP history_set
history_back:
LDA history_index
BEQ history_key
CMP #HISTORY_MENU
BEQ.S history_intro
; From any chapter's opening page, BACKSPACE goes to chapter selection.
LDX #6
history_checkchapter:
CMP history_chapters,X
BEQ.S history_contents
DEX
BPL.S history_checkchapter
SEC
SBC #1
JMP history_set
history_intro:
LDA #0
JMP history_set
history_contents:
LDA #HISTORY_MENU
history_set:
STA history_index
JMP history_show
history_exit:
JSR introexit
JMP editionmenu
history_index:
.byte 0
history_fireheld:
.byte 0
history_selectheld:
.byte 0
