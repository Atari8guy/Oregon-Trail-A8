start:
CLD
JSR initvideo
JSR initkeys
restart:
JSR clear
LDA #<s0
LDX #>s0
JSR print
JSR waitreturn
JSR clear
LDA #<s1
LDX #>s1
JSR print
LDA #<s2
LDX #>s2
JSR print
JSR inputword
LDA wordbuf
CMP #78
BEQ choose_skill
JSR clear
LDA #<s3
LDX #>s3
JSR print
JSR waitreturn
JSR clear
LDA #<s4
LDX #>s4
JSR print
JSR waitreturn
JSR clear
LDA #<s5
LDX #>s5
JSR print
JSR waitreturn
JSR clear
choose_skill:
L1:
LDA #<s6
LDX #>s6
JSR print
JSR inputnum
LDA inputvalue
STA skill
LDA inputvalue+1
STA skill+1
LDA skill+1
CMP #0
BNE L4
LDA skill
CMP #1
L4:
BCC L2
LDA skill+1
CMP #0
BNE L5
LDA skill
CMP #6
L5:
BCS L2
JMP L3
L2:
LDA #<s7
LDX #>s7
JSR print
JMP L1
L3:
buy:
LDA #188
STA cash
LDA #2
STA cash+1
L6:
LDA #<s8
LDX #>s8
JSR print
JSR inputnum
LDA inputvalue
STA ox
LDA inputvalue+1
STA ox+1
LDA ox+1
CMP #0
BNE L9
LDA ox
CMP #200
L9:
BCC L7
LDA ox+1
CMP #1
BNE L10
LDA ox
CMP #45
L10:
BCS L7
JMP L8
L7:
LDA #<s7
LDX #>s7
JSR print
JMP L6
L8:
LDA cash+1
CMP ox+1
BNE L11
LDA cash
CMP ox
L11:
BCC overspent
SEC
LDA cash
SBC ox
STA cash
LDA cash+1
SBC ox+1
STA cash+1
BCS L12
LDA #0
STA cash
LDA #0
STA cash+1
L12:
L13:
LDA #<s9
LDX #>s9
JSR print
JSR inputnum
LDA inputvalue
STA food
LDA inputvalue+1
STA food+1
LDA food+1
CMP #0
BNE L16
LDA food
CMP #0
L16:
BCC L14
LDA food+1
CMP #2
BNE L17
LDA food
CMP #189
L17:
BCS L14
JMP L15
L14:
LDA #<s7
LDX #>s7
JSR print
JMP L13
L15:
LDA cash+1
CMP food+1
BNE L18
LDA cash
CMP food
L18:
BCC overspent
SEC
LDA cash
SBC food
STA cash
LDA cash+1
SBC food+1
STA cash+1
BCS L19
LDA #0
STA cash
LDA #0
STA cash+1
L19:
L20:
LDA #<s10
LDX #>s10
JSR print
JSR inputnum
LDA inputvalue
STA bullets
LDA inputvalue+1
STA bullets+1
LDA bullets+1
CMP #0
BNE L23
LDA bullets
CMP #0
L23:
BCC L21
LDA bullets+1
CMP #2
BNE L24
LDA bullets
CMP #189
L24:
BCS L21
JMP L22
L21:
LDA #<s7
LDX #>s7
JSR print
JMP L20
L22:
LDA cash+1
CMP bullets+1
BNE L25
LDA cash
CMP bullets
L25:
BCC overspent
SEC
LDA cash
SBC bullets
STA cash
LDA cash+1
SBC bullets+1
STA cash+1
BCS L26
LDA #0
STA cash
LDA #0
STA cash+1
L26:
L27:
LDA #<s11
LDX #>s11
JSR print
JSR inputnum
LDA inputvalue
STA clothes
LDA inputvalue+1
STA clothes+1
LDA clothes+1
CMP #0
BNE L30
LDA clothes
CMP #0
L30:
BCC L28
LDA clothes+1
CMP #2
BNE L31
LDA clothes
CMP #189
L31:
BCS L28
JMP L29
L28:
LDA #<s7
LDX #>s7
JSR print
JMP L27
L29:
LDA cash+1
CMP clothes+1
BNE L32
LDA cash
CMP clothes
L32:
BCC overspent
SEC
LDA cash
SBC clothes
STA cash
LDA cash+1
SBC clothes+1
STA cash+1
BCS L33
LDA #0
STA cash
LDA #0
STA cash+1
L33:
L34:
LDA #<s12
LDX #>s12
JSR print
JSR inputnum
LDA inputvalue
STA misc
LDA inputvalue+1
STA misc+1
LDA misc+1
CMP #0
BNE L37
LDA misc
CMP #0
L37:
BCC L35
LDA misc+1
CMP #2
BNE L38
LDA misc
CMP #189
L38:
BCS L35
JMP L36
L35:
LDA #<s7
LDX #>s7
JSR print
JMP L34
L36:
LDA cash+1
CMP misc+1
BNE L39
LDA cash
CMP misc
L39:
BCC overspent
SEC
LDA cash
SBC misc
STA cash
LDA cash+1
SBC misc+1
STA cash+1
BCS L40
LDA #0
STA cash
LDA #0
STA cash+1
L40:
LDA bullets
STA tmp
LDA bullets+1
STA tmp+1
LDA #0
STA bullets
LDA #0
STA bullets+1
LDX #50
ammo_mul:
CLC
LDA bullets
ADC tmp
STA bullets
LDA bullets+1
ADC tmp+1
STA bullets+1
DEX
BNE ammo_mul
LDA #<s13
LDX #>s13
JSR print
LDA cash
LDX cash+1
JSR number
LDA #<s14
LDX #>s14
JSR print
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA turn
LDA #0
STA turn+1
LDA #0
STA doctor
LDA #0
STA doctor+1
LDA #0
STA passone
LDA #0
STA passone+1
LDA #0
STA passtwo
LDA #0
STA passtwo+1
LDA #0
STA ill
LDA #0
STA ill+1
LDA #0
STA fortflag
LDA #0
STA fortflag+1
LDA #0
STA injury
LDA #0
STA injury+1
LDA #0
STA blizzardflag
LDA #0
STA blizzardflag+1
LDA #0
STA passdisplay
LDA #0
STA passdisplay+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
LDA #0
STA clothesfrac
LDA #0
STA clothesfrac+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
JMP turnstart
overspent:
LDA #<s15
LDX #>s15
JSR print
JMP buy
turnstart:
LDA miles+1
CMP #7
BNE L41
LDA miles
CMP #248
L41:
BCS win
LDA turn+1
CMP #0
BNE L42
LDA turn
CMP #20
L42:
BCS winter
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
LDA #0
STA clothesfrac
LDA #0
STA clothesfrac+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
LDA doctor+1
CMP #0
BNE L43
LDA doctor
CMP #0
L43:
BEQ nodoc
LDA cash+1
CMP #0
BNE L44
LDA cash
CMP #20
L44:
BCC nodoctor
SEC
LDA cash
SBC #20
STA cash
LDA cash+1
SBC #0
STA cash+1
BCS L45
LDA #0
STA cash
LDA #0
STA cash+1
L45:
LDA #<s16
LDX #>s16
JSR print
LDA #0
STA doctor
LDA #0
STA doctor+1
LDA #0
STA injury
LDA #0
STA injury+1
nodoc:
LDA #<s17
LDX #>s17
JSR print
LDX turn
LDA dateslo,X
PHA
LDA dateshi,X
TAX
PLA
JSR print
LDA food+1
CMP #0
BNE L46
LDA food
CMP #13
L46:
BCC warnfood
JMP stock
warnfood:
LDA #<s18
LDX #>s18
JSR print
stock:
LDA passdisplay+1
CMP #0
BNE L47
LDA passdisplay
CMP #0
L47:
BEQ actualmiles
LDA #<s19
LDX #>s19
JSR print
LDA #0
STA passdisplay
LDA #0
STA passdisplay+1
JMP stocks
actualmiles:
LDA #<s20
LDX #>s20
JSR print
LDA miles
LDX miles+1
JSR number
LDA #<s17
LDX #>s17
JSR print
stocks:
LDA #<s21
LDX #>s21
JSR print
LDA #0
STA column
LDA food
LDX food+1
JSR number
LDA #12
STA column
LDA bullets
LDX bullets+1
JSR number
LDA #24
STA column
LDA clothes
LDX clothes+1
JSR number
LDA #36
STA column
LDA misc
LDX misc+1
JSR number
LDA #48
STA column
LDA cash
LDX cash+1
JSR number
LDA #<s22
LDX #>s22
JSR print
LDA fortflag+1
CMP #0
BNE L48
LDA fortflag
CMP #0
L48:
BEQ nofort
fortchoice:
L49:
LDA #<s23
LDX #>s23
JSR print
JSR inputnum
LDA inputvalue
STA choice
LDA inputvalue+1
STA choice+1
LDA choice+1
CMP #0
BNE L52
LDA choice
CMP #1
L52:
BCC L50
LDA choice+1
CMP #0
BNE L53
LDA choice
CMP #4
L53:
BCS L50
JMP L51
L50:
LDA #<s7
LDX #>s7
JSR print
JMP L49
L51:
LDA choice+1
CMP #0
BNE L54
LDA choice
CMP #1
L54:
BEQ fort
LDA choice+1
CMP #0
BNE L55
LDA choice
CMP #2
L55:
BEQ hunt
JMP eat
nofort:
L56:
LDA #<s24
LDX #>s24
JSR print
JSR inputnum
LDA inputvalue
STA choice
LDA inputvalue+1
STA choice+1
LDA choice+1
CMP #0
BNE L59
LDA choice
CMP #1
L59:
BCC L57
LDA choice+1
CMP #0
BNE L60
LDA choice
CMP #3
L60:
BCS L57
JMP L58
L57:
LDA #<s7
LDX #>s7
JSR print
JMP L56
L58:
LDA choice+1
CMP #0
BNE L61
LDA choice
CMP #1
L61:
BEQ hunt
JMP eat
fort:
LDA #<s25
LDX #>s25
JSR print
L62:
LDA #<s26
LDX #>s26
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L65
LDA purchase
CMP #0
L65:
BCC L63
LDA purchase+1
CMP #2
BNE L66
LDA purchase
CMP #189
L66:
BCS L63
JMP L64
L63:
LDA #<s7
LDX #>s7
JSR print
JMP L62
L64:
LDA cash+1
CMP purchase+1
BNE L69
LDA cash
CMP purchase
L69:
BCC L67
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L70
LDA #0
STA cash
LDA #0
STA cash+1
L70:
LDA purchase
STA tmp
LDA purchase+1
STA tmp+1
JSR two_thirds
CLC
LDA food
ADC tmp
STA food
LDA food+1
ADC tmp+1
STA food+1
CLC
LDA foodfrac
ADC remainder
CMP #15
BCC L71
SBC #15
PHA
CLC
LDA food
ADC #1
STA food
LDA food+1
ADC #0
STA food+1
PLA
L71:
STA foodfrac
JMP L68
L67:
LDA #<s27
LDX #>s27
JSR print
L68:
L72:
LDA #<s28
LDX #>s28
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L75
LDA purchase
CMP #0
L75:
BCC L73
LDA purchase+1
CMP #2
BNE L76
LDA purchase
CMP #189
L76:
BCS L73
JMP L74
L73:
LDA #<s7
LDX #>s7
JSR print
JMP L72
L74:
LDA cash+1
CMP purchase+1
BNE L79
LDA cash
CMP purchase
L79:
BCC L77
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L80
LDA #0
STA cash
LDA #0
STA cash+1
L80:
LDA #0
STA tmp
LDA #0
STA tmp+1
LDX #50
L81:
CLC
LDA tmp
ADC purchase
STA tmp
LDA tmp+1
ADC purchase+1
STA tmp+1
DEX
BNE L81
JSR two_thirds
CLC
LDA bullets
ADC tmp
STA bullets
LDA bullets+1
ADC tmp+1
STA bullets+1
JMP L78
L77:
LDA #<s29
LDX #>s29
JSR print
L78:
L82:
LDA #<s30
LDX #>s30
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L85
LDA purchase
CMP #0
L85:
BCC L83
LDA purchase+1
CMP #2
BNE L86
LDA purchase
CMP #189
L86:
BCS L83
JMP L84
L83:
LDA #<s7
LDX #>s7
JSR print
JMP L82
L84:
LDA cash+1
CMP purchase+1
BNE L89
LDA cash
CMP purchase
L89:
BCC L87
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L90
LDA #0
STA cash
LDA #0
STA cash+1
L90:
LDA purchase
STA tmp
LDA purchase+1
STA tmp+1
JSR two_thirds
CLC
LDA clothes
ADC tmp
STA clothes
LDA clothes+1
ADC tmp+1
STA clothes+1
CLC
LDA clothesfrac
ADC remainder
CMP #15
BCC L91
SBC #15
PHA
CLC
LDA clothes
ADC #1
STA clothes
LDA clothes+1
ADC #0
STA clothes+1
PLA
L91:
STA clothesfrac
JMP L88
L87:
LDA #<s27
LDX #>s27
JSR print
L88:
L92:
LDA #<s31
LDX #>s31
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L95
LDA purchase
CMP #0
L95:
BCC L93
LDA purchase+1
CMP #2
BNE L96
LDA purchase
CMP #189
L96:
BCS L93
JMP L94
L93:
LDA #<s7
LDX #>s7
JSR print
JMP L92
L94:
LDA cash+1
CMP purchase+1
BNE L99
LDA cash
CMP purchase
L99:
BCC L97
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L100
LDA #0
STA cash
LDA #0
STA cash+1
L100:
LDA purchase
STA tmp
LDA purchase+1
STA tmp+1
JSR two_thirds
CLC
LDA misc
ADC tmp
STA misc
LDA misc+1
ADC tmp+1
STA misc+1
CLC
LDA miscfrac
ADC remainder
CMP #15
BCC L101
SBC #15
PHA
CLC
LDA misc
ADC #1
STA misc
LDA misc+1
ADC #0
STA misc+1
PLA
L101:
STA miscfrac
JMP L98
L97:
LDA #<s27
LDX #>s27
JSR print
L98:
LDA #45
STA delay
LDA #0
STA delay+1
JMP eatcommon
hunt:
LDA bullets+1
CMP #0
BNE L102
LDA bullets
CMP #40
L102:
BCC noammo
JSR shoot
LDA #45
STA delay
LDA #0
STA delay+1
LDA shot+1
CMP #0
BNE L103
LDA shot
CMP #2
L103:
BCS huntnormal
LDA #6
JSR randbelow
STA tmp
LDA #0
STA tmp+1
CLC
LDA food
ADC #52
STA food
LDA food+1
ADC #0
STA food+1
CLC
LDA food
ADC tmp
STA food
LDA food+1
ADC tmp+1
STA food+1
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
CLC
LDA foodfrac
ADC remainder
CMP #15
BCC L104
SBC #15
PHA
CLC
LDA food
ADC #1
STA food
LDA food+1
ADC #0
STA food+1
PLA
L104:
STA foodfrac
SEC
LDA bullets
SBC #10
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L105
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L105:
LDA #4
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L106
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L106:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA bulletsfrac
SBC remainder
BCS L107
CLC
ADC #15
PHA
LDA bullets+1
CMP #0
BNE L110
LDA bullets
CMP #0
L110:
BEQ L108
SEC
LDA bullets
SBC #1
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L111
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L111:
PLA
JMP L107
L108:
PLA
LDA #0
L107:
STA bulletsfrac
LDA #<s32
LDX #>s32
JSR print
JMP eatcommon
huntnormal:
LDA #13
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
LDA tmp
STA chance
LDA tmp+1
STA chance+1
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L112
LDA tmp
CMP chance
L112:
BCC miss
LDA tmp+1
CMP chance+1
BNE L114
LDA tmp
CMP chance
L114:
BNE L113
LDA #15
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP remainder+1
BNE L115
LDA tmp
CMP remainder
L115:
BCC miss
L113:
LDA #2
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
LDA #48
STA gain
LDA #0
STA gain+1
SEC
LDA gain
SBC tmp
STA gain
LDA gain+1
SBC tmp+1
STA gain+1
BCS L116
LDA #0
STA gain
LDA #0
STA gain+1
L116:
CLC
LDA food
ADC gain
STA food
LDA food+1
ADC gain+1
STA food+1
SEC
LDA foodfrac
SBC remainder
BCS L117
CLC
ADC #15
PHA
LDA food+1
CMP #0
BNE L120
LDA food
CMP #0
L120:
BEQ L118
SEC
LDA food
SBC #1
STA food
LDA food+1
SBC #0
STA food+1
BCS L121
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L121:
PLA
JMP L117
L118:
PLA
LDA #0
L117:
STA foodfrac
LDA #3
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
CLC
LDA tmp
ADC #10
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L122
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L122:
SEC
LDA bulletsfrac
SBC remainder
BCS L123
CLC
ADC #15
PHA
LDA bullets+1
CMP #0
BNE L126
LDA bullets
CMP #0
L126:
BEQ L124
SEC
LDA bullets
SBC #1
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L127
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L127:
PLA
JMP L123
L124:
PLA
LDA #0
L123:
STA bulletsfrac
LDA #<s33
LDX #>s33
JSR print
JMP eatcommon
miss:
LDA #<s34
LDX #>s34
JSR print
JMP eatcommon
noammo:
LDA #<s35
LDX #>s35
JSR print
LDA fortflag+1
CMP #0
BNE L128
LDA fortflag
CMP #0
L128:
BEQ nofort
JMP fortchoice
eat:
LDA #0
STA delay
LDA #0
STA delay+1
eatcommon:
LDA food+1
CMP #0
BNE L129
LDA food
CMP #13
L129:
BCC starve
ration:
L130:
LDA #<s36
LDX #>s36
JSR print
JSR inputnum
LDA inputvalue
STA ration
LDA inputvalue+1
STA ration+1
LDA ration+1
CMP #0
BNE L133
LDA ration
CMP #1
L133:
BCC L131
LDA ration+1
CMP #0
BNE L134
LDA ration
CMP #4
L134:
BCS L131
JMP L132
L131:
LDA #<s7
LDX #>s7
JSR print
JMP L130
L132:
LDA #8
STA tmp
LDA #0
STA tmp+1
LDX ration
rationloop:
CLC
LDA tmp
ADC #5
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
DEX
BNE rationloop
LDA food+1
CMP tmp+1
BNE L135
LDA food
CMP tmp
L135:
BCC toomuchfood
SEC
LDA food
SBC tmp
STA food
LDA food+1
SBC tmp+1
STA food+1
BCS L136
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L136:
JMP travel
toomuchfood:
LDA #<s37
LDX #>s37
JSR print
JMP ration
travel:
LDA #0
STA blizzardflag
LDA #0
STA blizzardflag+1
LDA miles
STA prev
LDA miles+1
STA prev+1
LDA ox
STA tmp
LDA ox+1
STA tmp+1
JSR div5
CLC
LDA miles
ADC #156
STA miles
LDA miles+1
ADC #0
STA miles+1
CLC
LDA miles
ADC tmp
STA miles
LDA miles+1
ADC tmp+1
STA miles+1
CLC
LDA milesfrac
ADC remainder
CMP #15
BCC L137
SBC #15
PHA
CLC
LDA miles
ADC #1
STA miles
LDA miles+1
ADC #0
STA miles+1
PLA
L137:
STA milesfrac
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
CLC
LDA miles
ADC tmp
STA miles
LDA miles+1
ADC tmp+1
STA miles+1
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
CLC
LDA milesfrac
ADC remainder
CMP #15
BCC L138
SBC #15
PHA
CLC
LDA miles
ADC #1
STA miles
LDA miles+1
ADC #0
STA miles+1
PLA
L138:
STA milesfrac
SEC
LDA miles
SBC delay
STA miles
LDA miles+1
SBC delay+1
STA miles+1
BCS L139
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L139:
LDA miles
STA tmp
LDA miles+1
STA tmp+1
CLC
LDA tmp
ADC #5
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDX #0
riderband:
LDA tmp+1
CMP #0
BNE L140
LDA tmp
CMP #10
L140:
BCC riderprob
SEC
LDA tmp
SBC #10
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L141
LDA #0
STA tmp
LDA #0
STA tmp+1
L141:
INX
CPX #250
BCC riderband
riderprob:
LDA riderchances,X
STA chance
LDA #0
STA chance+1
LDA #200
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L142
LDA tmp
CMP chance
L142:
BCS events
LDA #10
JSR randbelow
STA friendly
LDA #0
STA friendly+1
LDA #<s38
LDX #>s38
JSR print
LDA friendly+1
CMP #0
BNE L143
LDA friendly
CMP #8
L143:
BCC hostileprint
LDA #1
STA friendly
LDA #0
STA friendly+1
LDA #<s39
LDX #>s39
JSR print
JMP hostilityshown
hostileprint:
LDA #0
STA friendly
LDA #0
STA friendly+1
hostilityshown:
LDA #<s40
LDX #>s40
JSR print
L144:
LDA #<s41
LDX #>s41
JSR print
JSR inputnum
LDA inputvalue
STA tactic
LDA inputvalue+1
STA tactic+1
LDA tactic+1
CMP #0
BNE L147
LDA tactic
CMP #1
L147:
BCC L145
LDA tactic+1
CMP #0
BNE L148
LDA tactic
CMP #5
L148:
BCS L145
JMP L146
L145:
LDA #<s7
LDX #>s7
JSR print
JMP L144
L146:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L149
LDA tmp
CMP #2
L149:
BCS ridertruth
LDA friendly
EOR #1
STA friendly
ridertruth:
LDA friendly+1
CMP #0
BNE L150
LDA friendly
CMP #1
L150:
BEQ friend
LDA tactic+1
CMP #0
BNE L151
LDA tactic
CMP #1
L151:
BEQ run
LDA tactic+1
CMP #0
BNE L152
LDA tactic
CMP #3
L152:
BEQ rideon
JSR shoot
LDA #40
STA costper
LDA #0
STA costper+1
LDA tactic+1
CMP #0
BNE L153
LDA tactic
CMP #2
L153:
BEQ ridercost
SEC
LDA miles
SBC #25
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L154
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L154:
LDA #30
STA costper
LDA #0
STA costper+1
ridercost:
LDA costper
STA shotfactor
LDA costper+1
STA shotfactor+1
JSR shotmultiply
CLC
LDA tmp
ADC #80
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDA bullets+1
CMP tmp+1
BNE L155
LDA bullets
CMP tmp
L155:
BCC massacre
LDA bullets+1
CMP tmp+1
BNE L157
LDA bullets
CMP tmp
L157:
BNE L156
LDA bulletsfrac+1
CMP remainder+1
BNE L158
LDA bulletsfrac
CMP remainder
L158:
BCC massacre
L156:
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L159
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L159:
SEC
LDA bulletsfrac
SBC remainder
BCS L160
CLC
ADC #15
PHA
LDA bullets+1
CMP #0
BNE L163
LDA bullets
CMP #0
L163:
BEQ L161
SEC
LDA bullets
SBC #1
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L164
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L164:
PLA
JMP L160
L161:
PLA
LDA #0
L160:
STA bulletsfrac
LDA shot+1
CMP #0
BNE L165
LDA shot
CMP #2
L165:
BCC goodrider
LDA shot+1
CMP #0
BNE L166
LDA shot
CMP #5
L166:
BCC slowrider
LDA #1
STA doctor
LDA #0
STA doctor+1
LDA #1
STA injury
LDA #0
STA injury+1
LDA #<s42
LDX #>s42
JSR print
JMP riderdone
goodrider:
LDA #<s43
LDX #>s43
JSR print
JMP riderdone
slowrider:
LDA #<s44
LDX #>s44
JSR print
JMP riderdone
run:
CLC
LDA miles
ADC #20
STA miles
LDA miles+1
ADC #0
STA miles+1
SEC
LDA misc
SBC #15
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L167
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L167:
LDA bullets+1
CMP #0
BNE L168
LDA bullets
CMP #150
L168:
BCC massacre
SEC
LDA bullets
SBC #150
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L169
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L169:
SEC
LDA ox
SBC #40
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L170
LDA #0
STA ox
LDA #0
STA ox+1
L170:
JMP riderdone
rideon:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L171
LDA tmp
CMP #8
L171:
BCS noattack
LDA bullets+1
CMP #0
BNE L172
LDA bullets
CMP #150
L172:
BCC massacre
SEC
LDA bullets
SBC #150
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L173
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L173:
SEC
LDA misc
SBC #15
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L174
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L174:
riderdone:
LDA #<s45
LDX #>s45
JSR print
JMP events
noattack:
LDA #<s46
LDX #>s46
JSR print
JMP events
friend:
LDA tactic+1
CMP #0
BNE L175
LDA tactic
CMP #1
L175:
BEQ friendrun
LDA tactic+1
CMP #0
BNE L176
LDA tactic
CMP #2
L176:
BEQ friendattack
LDA tactic+1
CMP #0
BNE L177
LDA tactic
CMP #4
L177:
BEQ friendcircle
JMP frienddone
friendrun:
CLC
LDA miles
ADC #15
STA miles
LDA miles+1
ADC #0
STA miles+1
SEC
LDA ox
SBC #10
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L178
LDA #0
STA ox
LDA #0
STA ox+1
L178:
JMP frienddone
friendattack:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L179
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L179:
SEC
LDA bullets
SBC #100
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L180
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L180:
JMP frienddone
friendcircle:
SEC
LDA miles
SBC #20
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L181
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L181:
frienddone:
LDA #<s47
LDX #>s47
JSR print
events:
LDA #100
JSR randbelow
STA event
LDA #0
STA event+1
LDA event+1
CMP #0
BNE L182
LDA event
CMP #6
L182:
BCC event0
LDA event+1
CMP #0
BNE L183
LDA event
CMP #11
L183:
BCC event1
LDA event+1
CMP #0
BNE L184
LDA event
CMP #13
L184:
BCC event2
LDA event+1
CMP #0
BNE L185
LDA event
CMP #15
L185:
BCC event3
LDA event+1
CMP #0
BNE L186
LDA event
CMP #17
L186:
BCC event4
LDA event+1
CMP #0
BNE L187
LDA event
CMP #22
L187:
BCC event5
LDA event+1
CMP #0
BNE L188
LDA event
CMP #32
L188:
BCC event6
LDA event+1
CMP #0
BNE L189
LDA event
CMP #35
L189:
BCC event7
LDA event+1
CMP #0
BNE L190
LDA event
CMP #37
L190:
BCC event8
LDA event+1
CMP #0
BNE L191
LDA event
CMP #42
L191:
BCC event9
LDA event+1
CMP #0
BNE L192
LDA event
CMP #44
L192:
BCC event10
LDA event+1
CMP #0
BNE L193
LDA event
CMP #54
L193:
BCC event11
LDA event+1
CMP #0
BNE L194
LDA event
CMP #64
L194:
BCC event12
LDA event+1
CMP #0
BNE L195
LDA event
CMP #69
L195:
BCC event13
LDA event+1
CMP #0
BNE L196
LDA event
CMP #95
L196:
BCC event14
JMP event15
event0:
LDA #<s48
LDX #>s48
JSR print
SEC
LDA miles
SBC #15
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L197
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L197:
LDA #5
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L198
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L198:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L199
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L202
LDA miles
CMP #0
L202:
BEQ L200
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L203
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L203:
PLA
JMP L199
L200:
PLA
LDA #0
L199:
STA milesfrac
SEC
LDA misc
SBC #8
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L204
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L204:
JMP mountains
event1:
LDA #<s49
LDX #>s49
JSR print
SEC
LDA miles
SBC #25
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L205
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L205:
SEC
LDA ox
SBC #20
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L206
LDA #0
STA ox
LDA #0
STA ox+1
L206:
JMP mountains
event2:
LDA #<s50
LDX #>s50
JSR print
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L207
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L207:
LDA #4
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L208
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L208:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L209
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L212
LDA miles
CMP #0
L212:
BEQ L210
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L213
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L213:
PLA
JMP L209
L210:
PLA
LDA #0
L209:
STA milesfrac
SEC
LDA misc
SBC #2
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L214
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L214:
LDA #3
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA misc
SBC tmp
STA misc
LDA misc+1
SBC tmp+1
STA misc+1
BCS L215
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L215:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA miscfrac
SBC remainder
BCS L216
CLC
ADC #15
PHA
LDA misc+1
CMP #0
BNE L219
LDA misc
CMP #0
L219:
BEQ L217
SEC
LDA misc
SBC #1
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L220
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L220:
PLA
JMP L216
L217:
PLA
LDA #0
L216:
STA miscfrac
JMP mountains
event3:
LDA #<s51
LDX #>s51
JSR print
SEC
LDA miles
SBC #17
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L221
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L221:
JMP mountains
event4:
LDA #<s52
LDX #>s52
JSR print
SEC
LDA miles
SBC #10
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L222
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L222:
JMP mountains
event5:
LDA #<s53
LDX #>s53
JSR print
SEC
LDA miles
SBC #2
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L223
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L223:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L224
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L224:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L225
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L228
LDA miles
CMP #0
L228:
BEQ L226
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L229
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L229:
PLA
JMP L225
L226:
PLA
LDA #0
L225:
STA milesfrac
JMP mountains
event6:
LDA miles+1
CMP #3
BNE L230
LDA miles
CMP #183
L230:
BCS cold
LDA miles+1
CMP #3
BNE L232
LDA miles
CMP #182
L232:
BCC L231
LDA milesfrac+1
CMP #0
BNE L233
LDA milesfrac
CMP #1
L233:
BCS cold
L231:
LDA #<s54
LDX #>s54
JSR print
SEC
LDA food
SBC #10
STA food
LDA food+1
SBC #0
STA food+1
BCS L234
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L234:
SEC
LDA bullets
SBC #244
STA bullets
LDA bullets+1
SBC #1
STA bullets+1
BCS L235
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L235:
SEC
LDA misc
SBC #15
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L236
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L236:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L237
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L237:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L238
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L238:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L239
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L242
LDA miles
CMP #0
L242:
BEQ L240
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L243
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L243:
PLA
JMP L239
L240:
PLA
LDA #0
L239:
STA milesfrac
JMP mountains
event7:
LDA #<s55
LDX #>s55
JSR print
JSR shoot
LDA #20
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
LDA bullets+1
CMP tmp+1
BNE L244
LDA bullets
CMP tmp
L244:
BCC banditpoor
LDA bullets+1
CMP tmp+1
BNE L246
LDA bullets
CMP tmp
L246:
BNE L245
LDA bulletsfrac+1
CMP remainder+1
BNE L247
LDA bulletsfrac
CMP remainder
L247:
BCC banditpoor
L245:
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L248
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L248:
SEC
LDA bulletsfrac
SBC remainder
BCS L249
CLC
ADC #15
PHA
LDA bullets+1
CMP #0
BNE L252
LDA bullets
CMP #0
L252:
BEQ L250
SEC
LDA bullets
SBC #1
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L253
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L253:
PLA
JMP L249
L250:
PLA
LDA #0
L249:
STA bulletsfrac
LDA shot+1
CMP #0
BNE L254
LDA shot
CMP #2
L254:
BCC banditgood
JMP banditinjury
banditpoor:
LDA #<s56
LDX #>s56
JSR print
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA cash
STA tmp
LDA cash+1
STA tmp+1
JSR div3
LDA tmp
STA cash
LDA tmp+1
STA cash+1
banditinjury:
LDA #1
STA doctor
LDA #0
STA doctor+1
LDA #1
STA injury
LDA #0
STA injury+1
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L255
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L255:
SEC
LDA ox
SBC #20
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L256
LDA #0
STA ox
LDA #0
STA ox+1
L256:
LDA #<s57
LDX #>s57
JSR print
JMP mountains
banditgood:
LDA #<s58
LDX #>s58
JSR print
JMP mountains
event8:
LDA #<s59
LDX #>s59
JSR print
SEC
LDA food
SBC #40
STA food
LDA food+1
SBC #0
STA food+1
BCS L257
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L257:
SEC
LDA bullets
SBC #144
STA bullets
LDA bullets+1
SBC #1
STA bullets+1
BCS L258
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L258:
SEC
LDA misc
SBC #3
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L259
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L259:
LDA #8
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA misc
SBC tmp
STA misc
LDA misc+1
SBC tmp+1
STA misc+1
BCS L260
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L260:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA miscfrac
SBC remainder
BCS L261
CLC
ADC #15
PHA
LDA misc+1
CMP #0
BNE L264
LDA misc
CMP #0
L264:
BEQ L262
SEC
LDA misc
SBC #1
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L265
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L265:
PLA
JMP L261
L262:
PLA
LDA #0
L261:
STA miscfrac
SEC
LDA miles
SBC #15
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L266
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L266:
JMP mountains
event9:
LDA #<s60
LDX #>s60
JSR print
SEC
LDA miles
SBC #10
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L267
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L267:
LDA #5
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L268
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L268:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L269
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L272
LDA miles
CMP #0
L272:
BEQ L270
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L273
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L273:
PLA
JMP L269
L270:
PLA
LDA #0
L269:
STA milesfrac
JMP mountains
event10:
LDA #<s61
LDX #>s61
JSR print
SEC
LDA bullets
SBC #10
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L274
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L274:
LDA misc+1
CMP #0
BNE L275
LDA misc
CMP #5
L275:
BCC snake
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L276
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L276:
JMP mountains
event11:
LDA #<s62
LDX #>s62
JSR print
SEC
LDA food
SBC #30
STA food
LDA food+1
SBC #0
STA food+1
BCS L277
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L277:
SEC
LDA clothes
SBC #20
STA clothes
LDA clothes+1
SBC #0
STA clothes+1
BCS L278
LDA #0
STA clothes
LDA #0
STA clothes+1
LDA #0
STA clothesfrac
LDA #0
STA clothesfrac+1
L278:
SEC
LDA miles
SBC #20
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L279
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L279:
LDA #20
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L280
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L280:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L281
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L284
LDA miles
CMP #0
L284:
BEQ L282
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L285
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L285:
PLA
JMP L281
L282:
PLA
LDA #0
L281:
STA milesfrac
JMP mountains
event12:
LDA #<s63
LDX #>s63
JSR print
JSR shoot
LDA bullets+1
CMP #0
BNE L286
LDA bullets
CMP #40
L286:
BCC wolves
LDA #20
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L287
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L287:
SEC
LDA bulletsfrac
SBC remainder
BCS L288
CLC
ADC #15
PHA
LDA bullets+1
CMP #0
BNE L291
LDA bullets
CMP #0
L291:
BEQ L289
SEC
LDA bullets
SBC #1
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L292
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L292:
PLA
JMP L288
L289:
PLA
LDA #0
L288:
STA bulletsfrac
LDA shot+1
CMP #0
BNE L293
LDA shot
CMP #3
L293:
BCS wildslow
LDA #<s64
LDX #>s64
JSR print
JMP wildloss
wildslow:
LDA #<s65
LDX #>s65
JSR print
wildloss:
LDA #8
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
SEC
LDA food
SBC tmp
STA food
LDA food+1
SBC tmp+1
STA food+1
BCS L294
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L294:
SEC
LDA foodfrac
SBC remainder
BCS L295
CLC
ADC #15
PHA
LDA food+1
CMP #0
BNE L298
LDA food
CMP #0
L298:
BEQ L296
SEC
LDA food
SBC #1
STA food
LDA food+1
SBC #0
STA food+1
BCS L299
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L299:
PLA
JMP L295
L296:
PLA
LDA #0
L295:
STA foodfrac
LDA #4
STA shotfactor
LDA #0
STA shotfactor+1
JSR shotmultiply
SEC
LDA clothes
SBC tmp
STA clothes
LDA clothes+1
SBC tmp+1
STA clothes+1
BCS L300
LDA #0
STA clothes
LDA #0
STA clothes+1
LDA #0
STA clothesfrac
LDA #0
STA clothesfrac+1
L300:
SEC
LDA clothesfrac
SBC remainder
BCS L301
CLC
ADC #15
PHA
LDA clothes+1
CMP #0
BNE L304
LDA clothes
CMP #0
L304:
BEQ L302
SEC
LDA clothes
SBC #1
STA clothes
LDA clothes+1
SBC #0
STA clothes+1
BCS L305
LDA #0
STA clothes
LDA #0
STA clothes+1
LDA #0
STA clothesfrac
LDA #0
STA clothesfrac+1
L305:
PLA
JMP L301
L302:
PLA
LDA #0
L301:
STA clothesfrac
JMP mountains
event13:
LDA #<s66
LDX #>s66
JSR print
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L306
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L306:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L307
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L307:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L308
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L311
LDA miles
CMP #0
L311:
BEQ L309
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L312
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L312:
PLA
JMP L308
L309:
PLA
LDA #0
L308:
STA milesfrac
SEC
LDA bullets
SBC #200
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L313
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L313:
SEC
LDA misc
SBC #4
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L314
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L314:
LDA #3
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA misc
SBC tmp
STA misc
LDA misc+1
SBC tmp+1
STA misc+1
BCS L315
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L315:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA miscfrac
SBC remainder
BCS L316
CLC
ADC #15
PHA
LDA misc+1
CMP #0
BNE L319
LDA misc
CMP #0
L319:
BEQ L317
SEC
LDA misc
SBC #1
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L320
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L320:
PLA
JMP L316
L317:
PLA
LDA #0
L316:
STA miscfrac
JMP mountains
event14:
LDA ration+1
CMP #0
BNE L321
LDA ration
CMP #1
L321:
BEQ illness
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA ration+1
CMP #0
BNE L322
LDA ration
CMP #2
L322:
BEQ illmed
LDA tmp+1
CMP #0
BNE L323
LDA tmp
CMP #50
L323:
BCC illness
JMP mountains
illmed:
LDA tmp+1
CMP #0
BNE L324
LDA tmp
CMP #75
L324:
BCC illness
JMP mountains
event15:
LDA #<s67
LDX #>s67
JSR print
CLC
LDA food
ADC #14
STA food
LDA food+1
ADC #0
STA food+1
JMP mountains
cold:
LDA #<s68
LDX #>s68
JSR print
LDA #4
JSR randbelow
STA tmp
LDA #0
STA tmp+1
CLC
LDA tmp
ADC #22
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
LDA clothes+1
CMP tmp+1
BNE L325
LDA clothes
CMP tmp
L325:
BCC coldshort
LDA clothes+1
CMP tmp+1
BNE L326
LDA clothes
CMP tmp
L326:
BCS coldcompare
coldcompare:
LDA clothes+1
CMP tmp+1
BNE coldenough
LDA clothes
CMP tmp
BNE coldenough
LDA remainder+1
CMP clothesfrac+1
BNE L327
LDA remainder
CMP clothesfrac
L327:
BCC coldenough
coldshort:
LDA #<s69
LDX #>s69
JSR print
JMP illness
coldenough:
LDA #<s70
LDX #>s70
JSR print
JMP mountains
illness:
LDA #10
STA chance
LDA #0
STA chance+1
LDX ration
DEX
BEQ illchance
illadd:
CLC
LDA chance
ADC #35
STA chance
LDA chance+1
ADC #0
STA chance+1
DEX
BNE illadd
illchance:
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L328
LDA tmp
CMP chance
L328:
BCC mild
LDA #120
STA chance
LDA #0
STA chance+1
LDA ration+1
CMP #0
BNE L329
LDA ration
CMP #1
L329:
BEQ illroll
LDA #180
STA chance
LDA #0
STA chance+1
LDA ration+1
CMP #0
BNE L330
LDA ration
CMP #2
L330:
BEQ illroll
LDA #195
STA chance
LDA #0
STA chance+1
illroll:
LDA #200
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L331
LDA tmp
CMP chance
L331:
BCC badill
LDA #<s71
LDX #>s71
JSR print
LDA misc+1
CMP #0
BNE L332
LDA misc
CMP #10
L332:
BCC nomed
SEC
LDA misc
SBC #10
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L333
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L333:
LDA #1
STA doctor
LDA #0
STA doctor+1
JMP illreturn
mild:
LDA #<s72
LDX #>s72
JSR print
LDA misc+1
CMP #0
BNE L334
LDA misc
CMP #2
L334:
BCC nomed
SEC
LDA misc
SBC #2
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L335
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L335:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L336
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L336:
JMP illreturn
badill:
LDA #<s73
LDX #>s73
JSR print
LDA misc+1
CMP #0
BNE L337
LDA misc
CMP #5
L337:
BCC nomed
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L338
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L338:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L339
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L339:
illreturn:
LDA blizzardflag+1
CMP #0
BNE L340
LDA blizzardflag
CMP #1
L340:
BEQ passfinish
JMP mountains
mountains:
LDA miles+1
CMP #3
BNE L341
LDA miles
CMP #182
L341:
BCC nextturn
LDA miles+1
CMP #3
BNE L342
LDA miles
CMP #183
L342:
BCS mountenter
LDA milesfrac+1
CMP #0
BNE L343
LDA milesfrac
CMP #0
L343:
BEQ nextturn
mountenter:
LDA miles
STA tmp
LDA miles+1
STA tmp+1
CLC
LDA tmp
ADC #5
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDX #0
mountband:
LDA tmp+1
CMP #0
BNE L344
LDA tmp
CMP #10
L344:
BCC mountprob
SEC
LDA tmp
SBC #10
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L345
LDA #0
STA tmp
LDA #0
STA tmp+1
L345:
INX
CPX #250
BCC mountband
mountprob:
LDA mountainchances,X
STA chance
LDA #0
STA chance+1
LDA #200
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L346
LDA tmp
CMP chance
L346:
BCS passes
LDA #<s74
LDX #>s74
JSR print
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L347
LDA tmp
CMP #10
L347:
BCC mountlost
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L348
LDA tmp
CMP #11
L348:
BCC mountdamage
LDA #<s75
LDX #>s75
JSR print
SEC
LDA miles
SBC #45
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L349
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L349:
LDA #50
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L350
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L350:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L351
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L354
LDA miles
CMP #0
L354:
BEQ L352
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L355
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L355:
PLA
JMP L351
L352:
PLA
LDA #0
L351:
STA milesfrac
JMP passes
mountlost:
LDA #<s76
LDX #>s76
JSR print
SEC
LDA miles
SBC #60
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L356
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L356:
JMP passes
mountdamage:
LDA #<s77
LDX #>s77
JSR print
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L357
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L357:
SEC
LDA bullets
SBC #200
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L358
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L358:
SEC
LDA miles
SBC #20
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L359
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L359:
LDA #30
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L360
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L360:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L361
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L364
LDA miles
CMP #0
L364:
BEQ L362
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L365
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L365:
PLA
JMP L361
L362:
PLA
LDA #0
L361:
STA milesfrac
passes:
LDA passone+1
CMP #0
BNE L366
LDA passone
CMP #1
L366:
BEQ secondpass
LDA #1
STA passone
LDA #0
STA passone+1
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L367
LDA tmp
CMP #8
L367:
BCC blizzard
LDA #<s78
LDX #>s78
JSR print
JMP secondpass
secondpass:
LDA miles+1
CMP #6
BNE L368
LDA miles
CMP #164
L368:
BCC passfinish
LDA passtwo+1
CMP #0
BNE L369
LDA passtwo
CMP #1
L369:
BEQ passfinish
LDA #1
STA passtwo
LDA #0
STA passtwo+1
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L370
LDA tmp
CMP #7
L370:
BCS passfinish
blizzard:
LDA #1
STA blizzardflag
LDA #0
STA blizzardflag+1
LDA #<s79
LDX #>s79
JSR print
SEC
LDA food
SBC #25
STA food
LDA food+1
SBC #0
STA food+1
BCS L371
LDA #0
STA food
LDA #0
STA food+1
LDA #0
STA foodfrac
LDA #0
STA foodfrac+1
L371:
SEC
LDA misc
SBC #10
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L372
LDA #0
STA misc
LDA #0
STA misc+1
LDA #0
STA miscfrac
LDA #0
STA miscfrac+1
L372:
SEC
LDA bullets
SBC #44
STA bullets
LDA bullets+1
SBC #1
STA bullets+1
BCS L373
LDA #0
STA bullets
LDA #0
STA bullets+1
LDA #0
STA bulletsfrac
LDA #0
STA bulletsfrac+1
L373:
SEC
LDA miles
SBC #30
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L374
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L374:
LDA #40
JSR randbelow
STA tmp
LDA #0
STA tmp+1
SEC
LDA miles
SBC tmp
STA miles
LDA miles+1
SBC tmp+1
STA miles+1
BCS L375
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L375:
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
SEC
LDA milesfrac
SBC remainder
BCS L376
CLC
ADC #15
PHA
LDA miles+1
CMP #0
BNE L379
LDA miles
CMP #0
L379:
BEQ L377
SEC
LDA miles
SBC #1
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L380
LDA #0
STA miles
LDA #0
STA miles+1
LDA #0
STA milesfrac
LDA #0
STA milesfrac+1
L380:
PLA
JMP L376
L377:
PLA
LDA #0
L376:
STA milesfrac
LDA #2
JSR randbelow
STA tmp
LDA #0
STA tmp+1
CLC
LDA tmp
ADC #18
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDA #15
JSR randbelow
STA remainder
LDA #0
STA remainder+1
LDA clothes+1
CMP tmp+1
BNE L381
LDA clothes
CMP tmp
L381:
BCC illness
LDA clothes+1
CMP tmp+1
BNE passfinish
LDA clothes
CMP tmp
BNE passfinish
LDA clothesfrac+1
CMP remainder+1
BNE L382
LDA clothesfrac
CMP remainder
L382:
BCC illness
passfinish:
LDA miles+1
CMP #3
BNE L383
LDA miles
CMP #183
L383:
BCS nextturn
LDA miles+1
CMP #3
BNE L384
LDA miles
CMP #182
L384:
BCC passmarker
LDA milesfrac+1
CMP #0
BNE L385
LDA milesfrac
CMP #1
L385:
BCS nextturn
passmarker:
LDA #1
STA passdisplay
LDA #0
STA passdisplay+1
nextturn:
LDA fortflag
EOR #1
STA fortflag
CLC
LDA turn
ADC #1
STA turn
LDA turn+1
ADC #0
STA turn+1
JMP turnstart
starve:
LDA #<s80
LDX #>s80
JSR print
JMP death
winter:
LDA #<s81
LDX #>s81
JSR print
JMP death
snake:
LDA #<s82
LDX #>s82
JSR print
JMP death
wolves:
LDA #<s83
LDX #>s83
JSR print
JMP death
massacre:
LDA #<s84
LDX #>s84
JSR print
JMP death
nodoctor:
LDA #<s85
LDX #>s85
JSR print
LDA #0
STA cash
LDA #0
STA cash+1
JMP medicaldeath
nomed:
LDA #<s86
LDX #>s86
JSR print
medicaldeath:
LDA injury+1
CMP #0
BNE L386
LDA injury
CMP #1
L386:
BEQ injurydeath
LDA #<s87
LDX #>s87
JSR print
JMP death
injurydeath:
LDA #<s88
LDX #>s88
JSR print
JMP death
death:
LDA #<s89
LDX #>s89
JSR print
JSR inputword
LDA #<s90
LDX #>s90
JSR print
JSR inputword
LDA #<s91
LDX #>s91
JSR print
JSR inputword
LDA wordbuf
CMP #89
BNE sadie
LDA #<s92
LDX #>s92
JSR print
JMP condolence
sadie:
LDA #<s93
LDX #>s93
JSR print
condolence:
LDA #<s94
LDX #>s94
JSR print
JMP again
win:
JSR arrival
LDA #<s95
LDX #>s95
JSR print
JSR arrivaldate
LDA #<s21
LDX #>s21
JSR print
LDA #0
STA column
LDA food
LDX food+1
JSR number
LDA #12
STA column
LDA bullets
LDX bullets+1
JSR number
LDA #24
STA column
LDA clothes
LDX clothes+1
JSR number
LDA #36
STA column
LDA misc
LDX misc+1
JSR number
LDA #48
STA column
LDA cash
LDX cash+1
JSR number
LDA #<s22
LDX #>s22
JSR print
LDA #<s96
LDX #>s96
JSR print
again:
LDA #<s97
LDX #>s97
JSR print
JSR inputword
LDA wordbuf
CMP #89
BEQ restart
end:
JMP $08A0
two_thirds:
LDA #0
STA quot
LDA #0
STA quot+1
thirdloop:
LDA tmp+1
CMP #0
BNE L387
LDA tmp
CMP #3
L387:
BCC thirddone
SEC
LDA tmp
SBC #3
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L388
LDA #0
STA tmp
LDA #0
STA tmp+1
L388:
CLC
LDA quot
ADC #2
STA quot
LDA quot+1
ADC #0
STA quot+1
JMP thirdloop
thirddone:
LDA #0
STA remainder
LDA #0
STA remainder+1
LDA tmp+1
CMP #0
BNE L389
LDA tmp
CMP #0
L389:
BEQ thirdfinish
LDA #10
STA remainder
LDA #0
STA remainder+1
LDA tmp+1
CMP #0
BNE L390
LDA tmp
CMP #2
L390:
BCC thirdfinish
CLC
LDA quot
ADC #1
STA quot
LDA quot+1
ADC #0
STA quot+1
LDA #5
STA remainder
LDA #0
STA remainder+1
thirdfinish:
LDA quot
STA tmp
LDA quot+1
STA tmp+1
RTS
div5:
LDA #0
STA quot
LDA #0
STA quot+1
divloop:
LDA tmp+1
CMP #0
BNE L391
LDA tmp
CMP #5
L391:
BCC divdone
SEC
LDA tmp
SBC #5
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L392
LDA #0
STA tmp
LDA #0
STA tmp+1
L392:
CLC
LDA quot
ADC #1
STA quot
LDA quot+1
ADC #0
STA quot+1
JMP divloop
divdone:
LDA #0
STA remainder
LDA #0
STA remainder+1
LDX tmp
BEQ divfracdone
divfracloop:
CLC
LDA remainder
ADC #3
STA remainder
LDA remainder+1
ADC #0
STA remainder+1
DEX
BNE divfracloop
divfracdone:
LDA quot
STA tmp
LDA quot+1
STA tmp+1
RTS
arrival:
LDA miles
STA distance
LDA miles+1
STA distance+1
SEC
LDA distance
SBC prev
STA distance
LDA distance+1
SBC prev+1
STA distance+1
BCS L393
LDA #0
STA distance
LDA #0
STA distance+1
L393:
LDA distance
STA tmp
LDA distance+1
STA tmp+1
JSR mul15
LDA tmp
STA distance
LDA tmp+1
STA distance+1
CLC
LDA distance
ADC milesfrac
STA distance
LDA distance+1
ADC milesfrac+1
STA distance+1
LDA #248
STA tmp
LDA #7
STA tmp+1
SEC
LDA tmp
SBC prev
STA tmp
LDA tmp+1
SBC prev+1
STA tmp+1
BCS L394
LDA #0
STA tmp
LDA #0
STA tmp+1
L394:
JSR mul15
LDA tmp
STA left
LDA tmp+1
STA left+1
LDA #0
STA days
LDA #0
STA days+1
LDA #0
STA tmp
LDA #0
STA tmp+1
LDX #14
arrmul:
CLC
LDA tmp
ADC left
STA tmp
LDA tmp+1
ADC left+1
STA tmp+1
arrdiv:
LDA tmp+1
CMP distance+1
BNE L395
LDA tmp
CMP distance
L395:
BCC arrstep
SEC
LDA tmp
SBC distance
STA tmp
LDA tmp+1
SBC distance+1
STA tmp+1
BCS L396
LDA #0
STA tmp
LDA #0
STA tmp+1
L396:
CLC
LDA days
ADC #1
STA days
LDA days+1
ADC #0
STA days+1
JMP arrdiv
arrstep:
DEX
BNE arrmul
LDA turn
STA tmp
LDA turn+1
STA tmp+1
SEC
LDA tmp
SBC #1
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L397
LDA #0
STA tmp
LDA #0
STA tmp+1
L397:
LDX tmp
BEQ arrdate
arrweek:
CLC
LDA days
ADC #14
STA days
LDA days+1
ADC #0
STA days+1
DEX
BNE arrweek
arrdate:
LDA distance
STA unused
LDA distance+1
STA unused+1
SEC
LDA unused
SBC left
STA unused
LDA unused+1
SBC left+1
STA unused+1
BCS L398
LDA #0
STA unused
LDA #0
STA unused+1
L398:
LDA #0
STA tmp
LDA #0
STA tmp+1
LDA #8
STA rationcost
LDA #0
STA rationcost+1
LDX ration
arrcost:
CLC
LDA rationcost
ADC #5
STA rationcost
LDA rationcost+1
ADC #0
STA rationcost+1
DEX
BNE arrcost
LDX rationcost
refundmul:
CLC
LDA tmp
ADC unused
STA tmp
LDA tmp+1
ADC unused+1
STA tmp+1
refunddiv:
LDA tmp+1
CMP distance+1
BNE L399
LDA tmp
CMP distance
L399:
BCC refundstep
SEC
LDA tmp
SBC distance
STA tmp
LDA tmp+1
SBC distance+1
STA tmp+1
BCS L400
LDA #0
STA tmp
LDA #0
STA tmp+1
L400:
CLC
LDA food
ADC #1
STA food
LDA food+1
ADC #0
STA food+1
JMP refunddiv
refundstep:
DEX
BNE refundmul
LDA tmp
STA left
LDA tmp+1
STA left+1
LDA #0
STA tmp
LDA #0
STA tmp+1
LDA #0
STA quot
LDA #0
STA quot+1
LDX #15
refundfracloop:
CLC
LDA tmp
ADC left
STA tmp
LDA tmp+1
ADC left+1
STA tmp+1
LDA tmp+1
CMP distance+1
BNE L401
LDA tmp
CMP distance
L401:
BCC refundfracnext
SEC
LDA tmp
SBC distance
STA tmp
LDA tmp+1
SBC distance+1
STA tmp+1
BCS L402
LDA #0
STA tmp
LDA #0
STA tmp+1
L402:
CLC
LDA quot
ADC #1
STA quot
LDA quot+1
ADC #0
STA quot+1
refundfracnext:
DEX
BNE refundfracloop
CLC
LDA quot
ADC foodfrac
STA quot
LDA quot+1
ADC foodfrac+1
STA quot+1
LDA quot+1
CMP #0
BNE L403
LDA quot
CMP #15
L403:
BCC refundend
CLC
LDA food
ADC #1
STA food
LDA food+1
ADC #0
STA food+1
refundend:
LDA #248
STA miles
LDA #7
STA miles+1
RTS
mul15:
LDA #0
STA product
LDA #0
STA product+1
LDX #15
mul15loop:
CLC
LDA product
ADC tmp
STA product
LDA product+1
ADC tmp+1
STA product+1
DEX
BNE mul15loop
LDA product
STA tmp
LDA product+1
STA tmp+1
RTS
arrivaldate:
LDA days
STA tmp
LDA days+1
STA tmp+1
weekdaymod:
LDA tmp+1
CMP #0
BNE L404
LDA tmp
CMP #7
L404:
BCC weekdayout
SEC
LDA tmp
SBC #7
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L405
LDA #0
STA tmp
LDA #0
STA tmp+1
L405:
JMP weekdaymod
weekdayout:
LDX tmp
LDA weekdaylo,X
PHA
LDA weekdayhi,X
TAX
PLA
JSR print
LDA days
STA tmp
LDA days+1
STA tmp+1
CLC
LDA tmp
ADC #28
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDA #0
STA newyear
LDA #0
STA newyear+1
LDX #2
monthloop:
LDA monthlength,X
STA divisor2
LDA #0
STA divisor2+1
LDA tmp+1
CMP divisor2+1
BNE L406
LDA tmp
CMP divisor2
L406:
BCC monthout
SEC
LDA tmp
SBC divisor2
STA tmp
LDA tmp+1
SBC divisor2+1
STA tmp+1
BCS L407
LDA #0
STA tmp
LDA #0
STA tmp+1
L407:
INX
CPX #12
BCC monthloop
LDX #0
LDA #1
STA newyear
LDA #0
STA newyear+1
JMP monthloop
monthout:
LDA monthlo,X
PHA
LDA monthhi,X
TAX
PLA
JSR print
CLC
LDA tmp
ADC #1
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
LDA tmp
LDX tmp+1
JSR number
LDA newyear+1
CMP #0
BNE L408
LDA newyear
CMP #1
L408:
BEQ date1848
LDA #<s98
LDX #>s98
JSR print
RTS
date1848:
LDA #<s99
LDX #>s99
JSR print
RTS
div3:
LDA #0
STA quot
LDA #0
STA quot+1
div3loop:
LDA tmp+1
CMP #0
BNE L409
LDA tmp
CMP #3
L409:
BCC div3done
SEC
LDA tmp
SBC #3
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L410
LDA #0
STA tmp
LDA #0
STA tmp+1
L410:
CLC
LDA quot
ADC #1
STA quot
LDA quot+1
ADC #0
STA quot+1
JMP div3loop
div3done:
LDA quot
STA tmp
LDA quot+1
STA tmp+1
RTS
shotmultiply:
LDA #0
STA tmp
LDA #0
STA tmp+1
LDA #0
STA shotrem
LDA #0
STA shotrem+1
LDX shotfactor
BEQ shotmulfrac
shotmuladd:
CLC
LDA shotrem
ADC shotunits
STA shotrem
LDA shotrem+1
ADC shotunits+1
STA shotrem+1
shotmuldiv:
LDA shotrem+1
CMP #1
BNE L411
LDA shotrem
CMP #44
L411:
BCC shotmulnext
SEC
LDA shotrem
SBC #44
STA shotrem
LDA shotrem+1
SBC #1
STA shotrem+1
CLC
LDA tmp
ADC #1
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
JMP shotmuldiv
shotmulnext:
DEX
BNE shotmuladd
shotmulfrac:
LDA #0
STA remainder
LDA #0
STA remainder+1
shotfracloop:
LDA shotrem+1
CMP #0
BNE L412
LDA shotrem
CMP #20
L412:
BCC shotmulend
SEC
LDA shotrem
SBC #20
STA shotrem
LDA shotrem+1
SBC #0
STA shotrem+1
CLC
LDA remainder
ADC #1
STA remainder
LDA remainder+1
ADC #0
STA remainder+1
JMP shotfracloop
shotmulend:
RTS
shoot:
LDA #4
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA #<s100
LDX #>s100
JSR print
LDX tmp
LDA shootlo,X
STA expected
PHA
LDA shoothi,X
STA expected+1
TAX
PLA
JSR print
LDA #<s101
LDX #>s101
JSR print
JSR clockread
LDA clockend
STA clockstart
LDA clockend+1
STA clockstart+1
LDA clockend+2
STA clockstart+2
LDA #1
STA timingactive
JSR inputword
LDY #0
matchword:
LDA expected
STA @PTR
LDA expected+1
STA @PTR+1
LDA (PTR),Y
CMP wordbuf,Y
BNE wrongword
CMP #0
BEQ timed
INY
JMP matchword
wrongword:
LDA #140
STA shotunits
LDA #10
STA shotunits+1
LDA #9
STA shot
LDA #0
STA shot+1
RTS
timed:
SEC
LDA clockend
SBC clockstart
STA elapsed
LDA clockend+1
SBC clockstart+1
STA elapsed+1
LDA clockend+2
SBC clockstart+2
STA elapsed+2
LDA #72
STA tickcap
LDA #3
STA tickcap+1
LDX #5
LDA $D014
AND #14
BNE tickrate
LDA #188
STA tickcap
LDA #2
STA tickcap+1
LDX #6
tickrate:
LDA elapsed+2
BNE capticks
LDA elapsed+1
CMP tickcap+1
BNE L413
LDA elapsed
CMP tickcap
L413:
BCC scaleticks
capticks:
LDA tickcap
STA elapsed
LDA tickcap+1
STA elapsed+1
scaleticks:
LDA #0
STA shotunits
LDA #0
STA shotunits+1
tickmul:
CLC
LDA shotunits
ADC elapsed
STA shotunits
LDA shotunits+1
ADC elapsed+1
STA shotunits+1
DEX
BNE tickmul
LDX skill
DEX
BEQ shotskilldone
shotskillloop:
SEC
LDA shotunits
SBC #44
STA shotunits
LDA shotunits+1
SBC #1
STA shotunits+1
BCS L414
LDA #0
STA shotunits
LDA #0
STA shotunits+1
L414:
DEX
BNE shotskillloop
shotskilldone:
LDA #0
STA shot
LDA #0
STA shot+1
LDA shotunits
STA tmp
LDA shotunits+1
STA tmp+1
shotceil:
LDA tmp+1
CMP #0
BNE L415
LDA tmp
CMP #0
L415:
BEQ shotend
CLC
LDA shot
ADC #1
STA shot
LDA shot+1
ADC #0
STA shot+1
SEC
LDA tmp
SBC #44
STA tmp
LDA tmp+1
SBC #1
STA tmp+1
BCS L416
LDA #0
STA tmp
LDA #0
STA tmp+1
L416:
JMP shotceil
shotend:
RTS
mountainchances:
.byte 155,155,155,155,155,155,155,154,154,154,154,154,154,154,154,154,154,154,154,153,153,153,153,153,153,153,153,153,153,152,152,152,152,152,152,152,152,151,151,151,151,151,151,151,150,150,150,150,150,149,149,149,149,149,148,148,148,148,148,147,147,147,147,146,146,146,145,145,145,145,144,144,144,143,143,142,142,142,141,141,140,140,139,139,138,138,137,137,136,136,135,134,134,133,132,132,131,130,129,128,128,127,126,125,124,123,122,121,120,118,117,116,115,113,112,111,109,108,106,104,103,101,100,98,96,94,92,91,89,87,85,83,81,79,78,76,74,72,71,69,68,66,65,64,63,62,61,61,60,60,60,60,60,61,61,62,63,64,65,66,68,69,71,72,74,76,78,79,81,83,85,87,89,91,92,94,96,98,100,101,103,104,106,108,109,111,112,113,115,116,117,118,120,121,122,123,124,125,126,127,128,128,129,130,131,132,132,133,134,134,135,136,136,137,137,138,138,139,139,140,140,141,141,142,142,142,143,143,144,144,144,145,145,145,145,146,146,146,147,147,147,147,148,148,148,148,148,149,149,149,149
monthlength:
.byte 31,28,31,30,31,30,31,31,30,31,30,31
weekdaylo:
.byte <s102,<s103,<s104,<s105,<s106,<s107,<s108
weekdayhi:
.byte >s102,>s103,>s104,>s105,>s106,>s107,>s108
monthlo:
.byte <s109,<s110,<s111,<s112,<s113,<s114,<s115,<s116,<s117,<s118,<s119,<s120
monthhi:
.byte >s109,>s110,>s111,>s112,>s113,>s114,>s115,>s116,>s117,>s118,>s119,>s120
riderchances:
.byte 43,44,45,47,48,49,51,52,54,56,57,59,60,62,64,66,68,69,71,73,75,77,79,81,82,84,86,88,89,91,92,94,95,96,97,98,99,99,100,100,100,100,100,99,99,98,97,96,95,94,92,91,89,88,86,84,82,81,79,77,75,73,71,69,68,66,64,62,60,59,57,56,54,52,51,49,48,47,45,44,43,42,40,39,38,37,36,35,34,33,32,32,31,30,29,28,28,27,26,26,25,24,24,23,23,22,22,21,21,20,20,19,19,18,18,18,17,17,16,16,16,15,15,15,15,14,14,14,13,13,13,13,12,12,12,12,12,11,11,11,11,11,10,10,10,10,10,9,9,9,9,9,9,9,8,8,8,8,8,8,8,8,7,7,7,7,7,7,7,7,7,7,6,6,6,6,6,6,6,6,6,6,6,6,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3,3
dateslo:
.byte <s121,<s122,<s123,<s124,<s125,<s126,<s127,<s128,<s129,<s130,<s131,<s132,<s133,<s134,<s135,<s136,<s137,<s138,<s139,<s140
dateshi:
.byte >s121,>s122,>s123,>s124,>s125,>s126,>s127,>s128,>s129,>s130,>s131,>s132,>s133,>s134,>s135,>s136,>s137,>s138,>s139,>s140
shootlo:
.byte <s141,<s142,<s143,<s144
shoothi:
.byte >s141,>s142,>s143,>s144
blizzardflag:
.word 0
bullets:
.word 0
bulletsfrac:
.word 0
cash:
.word 0
chance:
.word 0
choice:
.word 0
clothes:
.word 0
clothesfrac:
.word 0
costper:
.word 0
days:
.word 0
delay:
.word 0
distance:
.word 0
divisor2:
.word 0
doctor:
.word 0
elapsed:
.word 0
event:
.word 0
food:
.word 0
foodfrac:
.word 0
fortflag:
.word 0
friendly:
.word 0
gain:
.word 0
ill:
.word 0
injury:
.word 0
left:
.word 0
miles:
.word 0
milesfrac:
.word 0
misc:
.word 0
miscfrac:
.word 0
newyear:
.word 0
ox:
.word 0
passdisplay:
.word 0
passone:
.word 0
passtwo:
.word 0
prev:
.word 0
product:
.word 0
purchase:
.word 0
quot:
.word 0
ration:
.word 0
rationcost:
.word 0
remainder:
.word 0
shot:
.word 0
shotfactor:
.word 0
shotrem:
.word 0
shotunits:
.word 0
skill:
.word 0
tactic:
.word 0
tickcap:
.word 0
tmp:
.word 0
turn:
.word 0
unused:
.word 0
s0:
.text '        /\\        _  __  ___  _   _  _ _    ___ __   /\\  _ _\n       /**\\      / \\ | ) |_  /   / \\ |\\|     |  | ) /  \\ | |\n      /****\\     | | |<  |   | _ | | | |     |  |<  |--| | |\n     /      \\    \\_/ | \\ |__ \\_/ \\_/ | |     |  | \\ |  | | |__\n    /   /\\   \\      /\\     /\\    /\\     /\\    /\\\n   /   /  \\   \\    /  \\   /  \\  /  \\   /  \\  /  \\\n  /   /    \\   \\  / /\\ \\ / /\\ \\/ /\\ \\_/    \\/    \\\n /   /  /\\  \\   \\/ /  \\ V /  \\  /  \\             \\\n/___/__/__\\__\\________________________\\____________\\\n\n                                           _____________\n                                          /  (  (  )   \\\n BY DON RAWITSCH,                        /   (  (  )    \\\n BILL HEINEMANN AND               (__)  |________________|\n PAUL DILLENBERGER, 1971.          (OO)---/ |             |\n                                  (__)====|_____________|\n VERSION: JANUARY 1, 1978.          || ||     (X)     (X)\n CREATIVE COMPUTING, MAY/JUNE 1978.\n\n              1978 TEXT EDITION - ATARI MAINFRAME\n\n                     PRESS RETURN TO BEGIN'
s1:
.text '                       THE OREGON TRAIL\n              1978 TEXT EDITION - ATARI MAINFRAME\n\nESC RETURNS TO THE MENU.\n\n'
s2:
.text 'DO YOU NEED INSTRUCTIONS (YES/NO)? '
s3:
.text "                       INSTRUCTIONS 1/3\n\nTHIS PROGRAM SIMULATES A TRIP OVER THE OREGON TRAIL FROM\nINDEPENDENCE, MISSOURI TO OREGON CITY, OREGON IN 1847.\nYOUR FAMILY OF FIVE WILL COVER THE 2040 MILE OREGON TRAIL\nIN 5-6 MONTHS --- IF YOU MAKE IT ALIVE.\n\nYOU HAD SAVED $900 TO SPEND FOR THE TRIP, AND YOU'VE JUST\n   PAID $200 FOR A WAGON.\nYOU WILL NEED TO SPEND THE REST OF YOUR MONEY ON THE\n   FOLLOWING ITEMS:\n\n     OXEN - YOU CAN SPEND $200-$300 ON YOUR TEAM\n            THE MORE YOU SPEND, THE FASTER YOU'LL GO\n               BECAUSE YOU'LL HAVE BETTER ANIMALS\n\n     FOOD - THE MORE YOU HAVE, THE LESS CHANCE THERE\n               IS OF GETTING SICK\n\n                    PRESS RETURN TO CONTINUE"
s4:
.text '                       INSTRUCTIONS 2/3\n\n     AMMUNITION - $1 BUYS A BELT OF 50 BULLETS\n            YOU WILL NEED BULLETS FOR ATTACKS BY ANIMALS\n               AND BANDITS, AND FOR HUNTING FOOD\n\n     CLOTHING - THIS IS ESPECIALLY IMPORTANT FOR THE COLD\n               WEATHER YOU WILL ENCOUNTER WHEN CROSSING\n               THE MOUNTAINS\n\n     MISCELLANEOUS SUPPLIES - THIS INCLUDES MEDICINE AND\n               OTHER THINGS YOU WILL NEED FOR SICKNESS\n               AND EMERGENCY REPAIRS\n\n                    PRESS RETURN TO CONTINUE'
s5:
.text '                       INSTRUCTIONS 3/3\n\nYOU CAN SPEND ALL YOUR MONEY BEFORE YOU START YOUR TRIP -\nOR YOU CAN SAVE SOME OF YOUR CASH TO SPEND AT FORTS ALONG\nTHE WAY WHEN YOU RUN LOW. HOWEVER, ITEMS COST MORE AT\nTHE FORTS. YOU CAN ALSO GO HUNTING ALONG THE WAY TO GET\nMORE FOOD.\nWHENEVER YOU HAVE TO USE YOUR TRUSTY RIFLE ALONG THE WAY,\nYOU WILL BE TOLD TO TYPE IN A WORD (ONE THAT SOUNDS LIKE A\nGUN SHOT). THE FASTER YOU TYPE IN THAT WORD AND HIT THE\n"RETURN" KEY, THE BETTER LUCK YOU\'LL HAVE WITH YOUR GUN.\n\nAT EACH TURN, ALL ITEMS ARE SHOWN IN DOLLAR AMOUNTS\nEXCEPT BULLETS.\nWHEN ASKED TO ENTER MONEY AMOUNTS, DON\'T USE A "$".\n\nGOOD LUCK!!!\n\n                    PRESS RETURN TO BEGIN'
s6:
.text "\nHOW GOOD A SHOT ARE YOU WITH YOUR RIFLE?\n1. ACE MARKSMAN  2. GOOD SHOT  3. FAIR TO MIDDLIN\n4. NEED MORE PRACTICE  5. SHAKY KNEES\nTHE BETTER YOU CLAIM YOU ARE, THE FASTER YOU'LL HAVE TO BE.\n? "
s7:
.text 'TRY AGAIN.\n'
s8:
.text 'HOW MUCH DO YOU WANT TO SPEND ON YOUR OXEN TEAM? '
s9:
.text 'HOW MUCH DO YOU WANT TO SPEND ON FOOD? '
s10:
.text 'HOW MUCH DO YOU WANT TO SPEND ON AMMUNITION? '
s11:
.text 'HOW MUCH DO YOU WANT TO SPEND ON CLOTHING? '
s12:
.text 'HOW MUCH DO YOU WANT TO SPEND ON MISCELLANEOUS SUPPLIES? '
s13:
.text 'AFTER ALL YOUR PURCHASES, YOU NOW HAVE '
s14:
.text ' DOLLARS LEFT.\n'
s15:
.text 'YOU OVERSPENT--YOU ONLY HAD $700 TO SPEND. BUY AGAIN.\n'
s16:
.text "DOCTOR'S BILL IS $20.\n"
s17:
.text '\n'
s18:
.text "YOU'D BETTER DO SOME HUNTING OR BUY FOOD AND SOON!!!!\n"
s19:
.text 'TOTAL MILEAGE IS 950\n'
s20:
.text 'TOTAL MILEAGE IS '
s21:
.text 'FOOD        BULLETS     CLOTHING    MISC. SUPP. CASH\n'
s22:
.text '\n\n'
s23:
.text 'DO YOU WANT TO (1) STOP AT THE NEXT FORT, (2) HUNT,\nOR (3) CONTINUE? '
s24:
.text 'DO YOU WANT TO (1) HUNT, OR (2) CONTINUE? '
s25:
.text 'ENTER WHAT YOU WISH TO SPEND ON THE FOLLOWING:\n'
s26:
.text 'FOOD? '
s27:
.text "YOU DON'T HAVE THAT MUCH--NO PURCHASE.\n"
s28:
.text 'AMMUNITION? '
s29:
.text 'YOU DO NOT HAVE THAT MUCH--NO PURCHASE.\n'
s30:
.text 'CLOTHING? '
s31:
.text 'MISCELLANEOUS SUPPLIES? '
s32:
.text 'RIGHT BETWEEN THE EYES---YOU GOT A BIG ONE!!!!\nFULL BELLIES TONIGHT!\n'
s33:
.text "NICE SHOT--RIGHT ON TARGET--GOOD EATIN' TONIGHT!!\n"
s34:
.text 'YOU MISSED---AND YOUR DINNER GOT AWAY.....\n'
s35:
.text 'TOUGH---YOU NEED MORE BULLETS TO GO HUNTING.\n'
s36:
.text 'DO YOU WANT TO EAT (1) POORLY (2) MODERATELY\nOR (3) WELL? '
s37:
.text "YOU CAN'T EAT THAT WELL.\n"
s38:
.text 'RIDERS AHEAD. THEY '
s39:
.text "DON'T "
s40:
.text 'LOOK HOSTILE.\n'
s41:
.text 'TACTICS: (1) RUN (2) ATTACK (3) CONTINUE (4) CIRCLE WAGONS\n? '
s42:
.text "LOUSY SHOT---YOU GOT KNIFED\nYOU HAVE TO SEE OL' DOC BLANCHARD.\n"
s43:
.text 'NICE SHOOTING---YOU DROVE THEM OFF.\n'
s44:
.text 'KINDA SLOW WITH YOUR COLT .45.\n'
s45:
.text 'RIDERS WERE HOSTILE--CHECK FOR LOSSES.\n'
s46:
.text 'THEY DID NOT ATTACK.\n'
s47:
.text 'RIDERS WERE FRIENDLY, BUT CHECK FOR POSSIBLE LOSSES.\n'
s48:
.text 'WAGON BREAKS DOWN--LOSE TIME AND SUPPLIES FIXING IT.\n'
s49:
.text 'OX INJURES LEG---SLOWS YOU DOWN REST OF TRIP.\n'
s50:
.text 'BAD LUCK---YOUR DAUGHTER BROKE HER ARM\nYOU HAD TO STOP AND USE SUPPLIES TO MAKE A SLING.\n'
s51:
.text 'OX WANDERS OFF---SPEND TIME LOOKING FOR IT.\n'
s52:
.text 'YOUR SON GETS LOST---SPEND HALF THE DAY LOOKING FOR HIM.\n'
s53:
.text 'UNSAFE WATER--LOSE TIME LOOKING FOR CLEAN SPRING.\n'
s54:
.text 'HEAVY RAINS--TIME AND SUPPLIES LOST.\n'
s55:
.text 'BANDITS ATTACK!\n'
s56:
.text 'YOU RAN OUT OF BULLETS---THEY GET LOTS OF CASH.\n'
s57:
.text 'YOU GOT SHOT IN THE LEG AND THEY TOOK ONE OF YOUR OXEN.\nBETTER HAVE A DOC LOOK AT YOUR WOUND.\n'
s58:
.text "QUICKEST DRAW OUTSIDE OF DODGE CITY!!!\nYOU GOT 'EM!\n"
s59:
.text 'THERE WAS A FIRE IN YOUR WAGON--FOOD AND SUPPLIES DAMAGED.\n'
s60:
.text 'LOSE YOUR WAY IN HEAVY FOG---TIME IS LOST.\n'
s61:
.text 'YOU KILLED A POISONOUS SNAKE AFTER IT BIT YOU.\n'
s62:
.text 'WAGON GETS SWAMPED FORDING RIVER--LOSE FOOD AND CLOTHES.\n'
s63:
.text 'WILD ANIMALS ATTACK!\n'
s64:
.text "NICE SHOOTIN' PARDNER---THEY DIDN'T GET MUCH.\n"
s65:
.text 'SLOW ON THE DRAW---THEY GOT AT YOUR FOOD AND CLOTHES.\n'
s66:
.text 'HAIL STORM--SUPPLIES DAMAGED.\n'
s67:
.text 'HELPFUL INDIGENOUS PEOPLE SHOW YOU WHERE TO FIND FOOD.\n'
s68:
.text 'COLD WEATHER---BRRRRRRR!---YOU '
s69:
.text "DON'T HAVE ENOUGH CLOTHING TO KEEP YOU WARM.\n"
s70:
.text 'HAVE ENOUGH CLOTHING TO KEEP YOU WARM.\n'
s71:
.text 'SERIOUS ILLNESS---\nYOU MUST STOP FOR MEDICAL ATTENTION.\n'
s72:
.text 'MILD ILLNESS--MEDICINE USED.\n'
s73:
.text 'BAD ILLNESS--MEDICINE USED.\n'
s74:
.text 'RUGGED MOUNTAINS.\n'
s75:
.text 'THE GOING GETS SLOW.\n'
s76:
.text 'YOU GOT LOST---LOSE VALUABLE TIME TRYING TO FIND TRAIL!\n'
s77:
.text 'WAGON DAMAGED--TIME AND SUPPLIES LOST.\n'
s78:
.text 'YOU MADE IT SAFELY THROUGH SOUTH PASS--NO SNOW.\n'
s79:
.text 'BLIZZARD IN MOUNTAIN PASS--TIME AND SUPPLIES LOST.\n'
s80:
.text '\nYOU RAN OUT OF FOOD AND STARVED TO DEATH.\n'
s81:
.text '\nYOU HAVE BEEN ON THE TRAIL TOO LONG ------\nYOUR FAMILY DIES IN THE FIRST BLIZZARD OF WINTER.\n'
s82:
.text '\nYOU DIE OF SNAKEBITE SINCE YOU HAVE NO MEDICINE.\n'
s83:
.text '\nYOU WERE TOO LOW ON BULLETS--\nTHE WOLVES OVERPOWERED YOU.\nYOU DIED OF INJURIES.\n'
s84:
.text '\nYOU RAN OUT OF BULLETS AND GOT MASSACRED BY THE RIDERS.\n'
s85:
.text "YOU CAN'T AFFORD A DOCTOR.\n"
s86:
.text 'YOU RAN OUT OF MEDICAL SUPPLIES.\n'
s87:
.text 'YOU DIED OF PNEUMONIA.\n'
s88:
.text 'YOU DIED OF INJURIES.\n'
s89:
.text '\nDUE TO YOUR UNFORTUNATE SITUATION, THERE ARE A FEW\nFORMALITIES WE MUST GO THROUGH.\nWOULD YOU LIKE A MINISTER? '
s90:
.text 'WOULD YOU LIKE A FANCY FUNERAL? '
s91:
.text 'WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? '
s92:
.text 'THAT WILL BE $4.50 FOR THE TELEGRAPH CHARGE.\n'
s93:
.text 'BUT YOUR AUNT SADIE IN ST. LOUIS IS REALLY WORRIED ABOUT YOU.\n'
s94:
.text "WE THANK YOU FOR THIS INFORMATION AND WE ARE SORRY YOU\nDIDN'T MAKE IT TO THE GREAT TERRITORY OF OREGON\nBETTER LUCK NEXT TIME.\n\n                         SINCERELY\n\nTHE OREGON CITY CHAMBER OF COMMERCE\n"
s95:
.text '\nYOU FINALLY ARRIVED AT OREGON CITY\nAFTER 2040 LONG MILES---HOORAY!!!!!\nA REAL PIONEER!\n\n'
s96:
.text 'PRESIDENT JAMES K. POLK SENDS YOU HIS\nHEARTIEST CONGRATULATIONS\nAND WISHES YOU A PROSPEROUS LIFE AHEAD\nAT YOUR NEW HOME.\n'
s97:
.text '\nPLAY AGAIN (YES/NO)? '
s98:
.text ' 1847\n\n'
s99:
.text ' 1848\n\n'
s100:
.text 'TYPE '
s101:
.text ' ? '
s102:
.text 'MONDAY '
s103:
.text 'TUESDAY '
s104:
.text 'WEDNESDAY '
s105:
.text 'THURSDAY '
s106:
.text 'FRIDAY '
s107:
.text 'SATURDAY '
s108:
.text 'SUNDAY '
s109:
.text 'JANUARY '
s110:
.text 'FEBRUARY '
s111:
.text 'MARCH '
s112:
.text 'APRIL '
s113:
.text 'MAY '
s114:
.text 'JUNE '
s115:
.text 'JULY '
s116:
.text 'AUGUST '
s117:
.text 'SEPTEMBER '
s118:
.text 'OCTOBER '
s119:
.text 'NOVEMBER '
s120:
.text 'DECEMBER '
s121:
.text 'MONDAY MARCH 29 1847\n'
s122:
.text 'MONDAY APRIL 12 1847\n'
s123:
.text 'MONDAY APRIL 26 1847\n'
s124:
.text 'MONDAY MAY 10 1847\n'
s125:
.text 'MONDAY MAY 24 1847\n'
s126:
.text 'MONDAY JUNE 07 1847\n'
s127:
.text 'MONDAY JUNE 21 1847\n'
s128:
.text 'MONDAY JULY 05 1847\n'
s129:
.text 'MONDAY JULY 19 1847\n'
s130:
.text 'MONDAY AUGUST 02 1847\n'
s131:
.text 'MONDAY AUGUST 16 1847\n'
s132:
.text 'MONDAY AUGUST 30 1847\n'
s133:
.text 'MONDAY SEPTEMBER 13 1847\n'
s134:
.text 'MONDAY SEPTEMBER 27 1847\n'
s135:
.text 'MONDAY OCTOBER 11 1847\n'
s136:
.text 'MONDAY OCTOBER 25 1847\n'
s137:
.text 'MONDAY NOVEMBER 08 1847\n'
s138:
.text 'MONDAY NOVEMBER 22 1847\n'
s139:
.text 'MONDAY DECEMBER 06 1847\n'
s140:
.text 'MONDAY DECEMBER 20 1847\n'
s141:
.text 'BANG'
s142:
.text 'BLAM'
s143:
.text 'POW'
s144:
.text 'WHAM'
PTR = $CB
DST = $CD
G = $CF
initvideo:
LDA #0
STA $022F
STA $D400
STA $D01D
STA $026F
STA $D01B
LDA #$40
STA $D40E
LDA #$20
STA $02C6
STA $D018
LDA #$2E
STA $02C5
STA $D017
LDA #0
STA $02C8
STA $D01A
LDA #<displaylist
STA $0230
STA $D402
LDA #>displaylist
STA $0231
STA $D403
STA activeDL
RTS
initkeys:
LDA #3
STA $03A2
LDA #<keyname
STA $03A4
LDA #>keyname
STA $03A5
LDA #4
STA $03AA
LDA #0
STA $03AB
LDX #$60
JSR $E456
RTS
keyname:
.byte 75,58,155
key:
LDA #7
STA $03A2
LDA #0
STA $03A8
STA $03A9
LDX #$60
JSR $E456
RTS
clear:
LDA #0
STA $022F
STA $D400
STA column
STA row
STA top
LDX #0
clearrows:
STX clearslot
JSR clearrow
LDX clearslot
INX
CPX #25
BCC clearrows
JSR updateDL
LDA #34
STA $022F
STA $D400
RTS
clearrow:
LDA rowlo,X
STA @DST
LDA rowhi,X
STA @DST+1
LDY #0
LDA #0
crloop:
STA (DST),Y
INY
BNE crloop
INC @DST+1
crloop2:
STA (DST),Y
INY
CPY #64
BCC crloop2
RTS
updateDL:
; Build the inactive display list. Both lists share low byte zero.
LDA activeDL
EOR #1
STA nextDL
STA @DST+1
LDA #0
STA @DST
LDA top
STA dlrow
LDY #4
udloop:
LDX dlrow
LDA rowlo,X
STA (DST),Y
INY
LDA rowhi,X
STA (DST),Y
INC dlrow
LDA dlrow
CMP #25
BCC udnext
LDA #0
STA dlrow
udnext:
TYA
CLC
ADC #9
TAY
CPY #244
BCC udloop
; Publish one byte atomically; OS VBI copies SDLST into ANTIC.
LDA nextDL
STA $0231
STA activeDL
; Wait for the OS VBI before allowing reuse of the old list.
LDA $14
udwait:
CMP $14
BEQ.S udwait
RTS
newline:
LDA #0
STA column
INC row
LDA row
CMP #24
BCC nlend
DEC row
; Clear the spare row (not currently visible) before scrolling.
LDX top
BNE nlspare
LDX #25
nlspare:
DEX
JSR clearrow
INC top
LDA top
CMP #25
BCC nlupdate
LDA #0
STA top
nlupdate:
JSR updateDL
nlend:
RTS
; ASCII uppercase, 5 pixels per character, 64 columns. 4 pixel glyph + gap.
put:
CMP #124
BNE.S putnormal
LDA #91
putnormal:
CMP #10
BEQ newline
CMP #155
BEQ newline
CMP #32
BCS putrange
LDA #32
putrange:
CMP #96
BCC putascii
CMP #123
BCS putunknown
SEC
SBC #32
JMP putascii
putunknown:
LDA #63
putascii:
CMP #96
BCC putvalid
LDA #63
putvalid:
SEC
SBC #32
TAX
LDA fontlo,X
STA @G
LDA fonthi,X
STA @G+1
LDA row
CLC
ADC top
CMP #25
BCC putrow
SBC #25
putrow:
TAX
LDA rowlo,X
STA @DST
LDA rowhi,X
STA @DST+1
LDX column
LDA shift,X
STA bitshift
LDA bytecol,X
CLC
ADC @DST
STA @DST
BCC putdest
INC @DST+1
putdest:
LDA #0
STA glyphrow
putloop:
LDY glyphrow
LDA (G),Y
STA pixhi
LDA #0
STA pixlo
LDA #$F8
STA maskhi
LDA #0
STA masklo
LDX bitshift
BEQ putblend
putshift:
LSR pixhi
ROR pixlo
LSR maskhi
ROR masklo
DEX
BNE putshift
putblend:
LDY #0
LDA maskhi
EOR #255
AND (DST),Y
ORA pixhi
STA (DST),Y
LDA masklo
BEQ putnext
INY
LDA masklo
EOR #255
AND (DST),Y
ORA pixlo
STA (DST),Y
putnext:
CLC
LDA @DST
ADC #40
STA @DST
BCC putrownext
INC @DST+1
putrownext:
INC glyphrow
LDA glyphrow
CMP #8
BCC putloop
INC column
LDA column
CMP #64
BCC putdone
JSR newline
putdone:
RTS
print:
STA strptr
STX strptr+1
printloop:
LDA strptr
STA @PTR
LDA strptr+1
STA @PTR+1
LDY #0
LDA (PTR),Y
BEQ printdone
JSR put
INC strptr
BNE printloop
INC strptr+1
JMP printloop
printdone:
RTS
; Wait for RETURN without echo or newline, keeping a full page visible.
waitreturn:
JSR key
CMP #27
BEQ exitmainframe
CMP #155
BEQ waitreturndone
CMP #13
BNE waitreturn
waitreturndone:
RTS
inputword:
LDA #0
STA inputlen
wordloop:
JSR key
CMP #27
BEQ exitmainframe
CMP #155
BEQ worddone
CMP #13
BEQ worddone
CMP #126
BEQ worddelete
AND #127
CMP #97
BCC wordupper
CMP #123
BCS wordupper
SEC
SBC #32
wordupper:
CMP #32
BCC wordloop
CMP #96
BCS wordloop
LDX inputlen
CPX #12
BCS wordloop
STA wordbuf,X
INC inputlen
JSR put
JMP wordloop
worddelete:
LDA inputlen
BEQ wordloop
LDA column
BEQ wordloop
DEC inputlen
DEC column
LDA #32
JSR put
DEC column
JMP wordloop
exitmainframe:
JMP $08A0
worddone:
LDA timingactive
BEQ worduntimed
JSR clockread
LDA #0
STA timingactive
worduntimed:
LDX inputlen
LDA #0
STA wordbuf,X
JSR newline
RTS
inputnum:
JSR inputword
LDA #0
STA inputvalue
STA inputvalue+1
LDX #0
LDA inputlen
BEQ numinvalid
CMP #3
BCS numchecklen
JMP numparse
numchecklen:
CMP #4
BCS numinvalid
numparse:
LDA wordbuf,X
BEQ inputdone
CMP #48
BCC numinvalid
CMP #58
BCS numinvalid
SEC
SBC #48
STA diginput
; multiply current number by 10
LDA inputvalue
STA multold
LDA inputvalue+1
STA multold+1
ASL inputvalue
ROL inputvalue+1
ASL inputvalue
ROL inputvalue+1
CLC
LDA inputvalue
ADC multold
STA inputvalue
LDA inputvalue+1
ADC multold+1
STA inputvalue+1
ASL inputvalue
ROL inputvalue+1
CLC
LDA inputvalue
ADC diginput
STA inputvalue
LDA inputvalue+1
ADC #0
STA inputvalue+1
INX
JMP numparse
numinvalid:
LDA #255
STA inputvalue
STA inputvalue+1
inputdone:
RTS
randbelow:
STA randmax
LDA #255
randlimitloop:
CMP randmax
BCC randlimitdone
SEC
SBC randmax
JMP randlimitloop
randlimitdone:
EOR #255
STA randlimit
randtry:
LDA $D20A
CMP randlimit
BCC randreduce
JMP randtry
randreduce:
CMP randmax
BCC randend
SEC
SBC randmax
JMP randreduce
randend:
RTS
number:
STA nval
STX nval+1
LDA #0
STA digitpos
STA leading
numloop:
LDX digitpos
LDA tenslo,X
STA divisor
LDA tenshi,X
STA divisor+1
LDA #0
STA digit
numsub:
LDA nval+1
CMP divisor+1
BCC.S numout
BNE.S numsubtract
LDA nval
CMP divisor
BCC.S numout
numsubtract:
SEC
LDA nval
SBC divisor
STA nval
LDA nval+1
SBC divisor+1
STA nval+1
INC digit
JMP numsub
numout:
LDA digit
BNE.S numshow
LDA leading
BNE.S numshow
LDA digitpos
CMP #4
BNE.S numnext
numshow:
LDA #1
STA leading
LDA digit
CLC
ADC #48
JSR put
numnext:
INC digitpos
LDA digitpos
CMP #5
BCC.S numloop
RTS
tenslo:
.byte 16,232,100,10,1
tenshi:
tenshi:
.byte 39,3,0,0,0
column:
.byte 0
row:
.byte 0
top:
.byte 0
clearslot:
.byte 0
dlrow:
.byte 0
activeDL:
.byte 0
nextDL:
.byte 0
glyphrow:
.byte 0
bitshift:
.byte 0
pixhi:
.byte 0
pixlo:
.byte 0
maskhi:
.byte 0
masklo:
.byte 0
strptr:
.word 0
inputvalue:
.word 0
inputlen:
.byte 0
wordbuf:
.fill 13
multold:
.word 0
diginput:
.byte 0
randmax:
.byte 0
randlimit:
.byte 0
expected:
.word 0
; Capture RTCLOK before echoing the final newline. Retry if upper bytes
; change during the read, including rollover from $FFFFFF to zero.
clockread:
LDA $12
STA clockend+2
LDA $13
STA clockend+1
LDA $14
STA clockend
LDA $13
CMP clockend+1
BNE.S clockread
LDA $12
CMP clockend+2
BNE.S clockread
RTS
clockstart:
.fill 3
clockend:
.fill 3
elapsed:
.fill 3
timingactive:
.byte 0
nval:
.word 0
divisor:
.word 0
digitpos:
.byte 0
leading:
.byte 0
digit:
.byte 0
fontlo:
.byte <glyph0,<glyph1,<glyph2,<glyph3,<glyph4,<glyph5,<glyph6,<glyph7,<glyph8,<glyph9,<glyph10,<glyph11,<glyph12,<glyph13,<glyph14,<glyph15,<glyph16,<glyph17,<glyph18,<glyph19,<glyph20,<glyph21,<glyph22,<glyph23,<glyph24,<glyph25,<glyph26,<glyph27,<glyph28,<glyph29,<glyph30,<glyph31,<glyph32,<glyph33,<glyph34,<glyph35,<glyph36,<glyph37,<glyph38,<glyph39,<glyph40,<glyph41,<glyph42,<glyph43,<glyph44,<glyph45,<glyph46,<glyph47,<glyph48,<glyph49,<glyph50,<glyph51,<glyph52,<glyph53,<glyph54,<glyph55,<glyph56,<glyph57,<glyph58,<glyph59,<glyph60,<glyph61,<glyph62,<glyph63
fonthi:
.byte >glyph0,>glyph1,>glyph2,>glyph3,>glyph4,>glyph5,>glyph6,>glyph7,>glyph8,>glyph9,>glyph10,>glyph11,>glyph12,>glyph13,>glyph14,>glyph15,>glyph16,>glyph17,>glyph18,>glyph19,>glyph20,>glyph21,>glyph22,>glyph23,>glyph24,>glyph25,>glyph26,>glyph27,>glyph28,>glyph29,>glyph30,>glyph31,>glyph32,>glyph33,>glyph34,>glyph35,>glyph36,>glyph37,>glyph38,>glyph39,>glyph40,>glyph41,>glyph42,>glyph43,>glyph44,>glyph45,>glyph46,>glyph47,>glyph48,>glyph49,>glyph50,>glyph51,>glyph52,>glyph53,>glyph54,>glyph55,>glyph56,>glyph57,>glyph58,>glyph59,>glyph60,>glyph61,>glyph62,>glyph63
glyph0:
.byte 0,0,0,0,0,0,0,0
glyph1:
.byte 64,64,64,64,64,0,64,0
glyph2:
.byte 160,160,0,0,0,0,0,0
glyph3:
.byte 96,144,16,32,64,0,64,0
glyph4:
.byte 64,112,192,96,48,224,64,0
glyph5:
.byte 144,16,32,64,128,128,144,0
glyph6:
.byte 64,160,160,64,176,160,80,0
glyph7:
.byte 64,64,128,0,0,0,0,0
glyph8:
.byte 32,64,128,128,128,64,32,0
glyph9:
.byte 64,32,16,16,16,32,64,0
glyph10:
.byte 0,160,64,240,64,160,0,0
glyph11:
.byte 0,64,64,240,64,64,0,0
glyph12:
.byte 0,0,0,0,0,64,128,0
glyph13:
.byte 0,0,0,240,0,0,0,0
glyph14:
.byte 0,0,0,0,0,0,64,0
glyph15:
.byte 16,16,32,64,64,128,128,0
glyph16:
.byte 96,144,176,208,144,144,96,0
glyph17:
.byte 64,192,64,64,64,64,224,0
glyph18:
.byte 96,144,16,32,64,128,240,0
glyph19:
.byte 224,16,16,96,16,16,224,0
glyph20:
.byte 32,96,160,160,240,32,32,0
glyph21:
.byte 240,128,128,224,16,16,224,0
glyph22:
.byte 96,128,128,224,144,144,96,0
glyph23:
.byte 240,16,32,32,64,64,64,0
glyph24:
.byte 96,144,144,96,144,144,96,0
glyph25:
.byte 96,144,144,112,16,16,96,0
glyph26:
.byte 0,64,0,0,64,0,0,0
glyph27:
.byte 0,64,0,0,64,64,128,0
glyph28:
.byte 16,32,64,128,64,32,16,0
glyph29:
.byte 0,0,240,0,240,0,0,0
glyph30:
.byte 128,64,32,16,32,64,128,0
glyph31:
.byte 96,144,16,32,64,0,64,0
glyph32:
.byte 96,144,16,32,64,0,64,0
glyph33:
.byte 96,144,144,240,144,144,144,0
glyph34:
.byte 224,144,144,224,144,144,224,0
glyph35:
.byte 112,128,128,128,128,128,112,0
glyph36:
.byte 224,144,144,144,144,144,224,0
glyph37:
.byte 240,128,128,224,128,128,240,0
glyph38:
.byte 240,128,128,224,128,128,128,0
glyph39:
.byte 112,128,128,176,144,144,112,0
glyph40:
.byte 144,144,144,240,144,144,144,0
glyph41:
.byte 224,64,64,64,64,64,224,0
glyph42:
.byte 48,16,16,16,16,144,96,0
glyph43:
.byte 144,160,192,192,160,160,144,0
glyph44:
.byte 128,128,128,128,128,128,240,0
glyph45:
.byte 144,240,240,144,144,144,144,0
glyph46:
.byte 144,208,208,176,176,144,144,0
glyph47:
.byte 96,144,144,144,144,144,96,0
glyph48:
.byte 224,144,144,224,128,128,128,0
glyph49:
.byte 96,144,144,144,176,160,80,0
glyph50:
.byte 224,144,144,224,160,144,144,0
glyph51:
.byte 112,128,128,96,16,16,224,0
glyph52:
.byte 240,64,64,64,64,64,64,0
glyph53:
.byte 144,144,144,144,144,144,96,0
glyph54:
.byte 144,144,144,144,144,96,96,0
glyph55:
.byte 144,144,144,144,240,240,144,0
glyph56:
.byte 144,144,96,96,96,144,144,0
glyph57:
.byte 144,144,144,96,64,64,64,0
glyph58:
.byte 240,16,32,64,128,128,240,0
glyph59:
.byte 64,64,64,64,64,64,64,0
glyph60:
.byte 128,128,64,32,32,16,16,0
glyph61:
.byte 96,144,16,32,64,0,64,0
glyph62:
.byte 64,160,0,0,0,0,0,0
glyph63:
.byte 0,0,0,0,0,0,240,0
rowlo:
.byte 0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0
rowhi:
.byte 128,129,130,131,133,134,135,136,138,139,140,141,144,145,146,147,149,150,151,152,154,155,156,157,160
shift:
.byte 0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3
bytecol:
.byte 0,0,1,1,2,3,3,4,5,5,6,6,7,8,8,9,10,10,11,11,12,13,13,14,15,15,16,16,17,18,18,19,20,20,21,21,22,23,23,24,25,25,26,26,27,28,28,29,30,30,31,31,32,33,33,34,35,35,36,36,37,38,38,39
.org $7E00
displaylist:
.byte $70,$70,$70
.byte $4F,0,128,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,129,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,130,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,131,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,133,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,134,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,135,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,136,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,138,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,139,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,140,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,141,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,144,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,145,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,146,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,147,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,149,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,150,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,151,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,152,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,154,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,155,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,156,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,157,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $41,<displaylist,>displaylist
.org $7F00
displaylist2:
.byte $70,$70,$70
.byte $4F,0,128,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,129,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,130,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,131,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,133,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,134,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,135,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,136,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,138,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,139,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,140,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,141,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,144,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,145,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,146,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,147,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,149,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,150,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,151,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,152,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,154,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,155,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,156,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,157,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $41,<displaylist2,>displaylist2
