start:
CLD
JSR initvideo
NOP
NOP
NOP
restart:
JSR clear
LDA #<s0
LDX #>s0
JSR print
LDA #<s1
LDX #>s1
JSR print
JSR inputword
LDA wordbuf
CMP #78
BEQ choose_skill
LDA #<s2
LDX #>s2
JSR print
choose_skill:
L1:
LDA #<s3
LDX #>s3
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
LDA #<s4
LDX #>s4
JSR print
JMP L1
L3:
buy:
LDA #188
STA cash
LDA #2
STA cash+1
L6:
LDA #<s5
LDX #>s5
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
LDA #<s4
LDX #>s4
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
LDA #<s6
LDX #>s6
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
LDA #<s4
LDX #>s4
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
LDA #<s7
LDX #>s7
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
LDA #<s4
LDX #>s4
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
LDA #<s8
LDX #>s8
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
LDA #<s4
LDX #>s4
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
LDA #<s9
LDX #>s9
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
LDA #<s4
LDX #>s4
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
LDA #<s10
LDX #>s10
JSR print
LDA cash
LDX cash+1
JSR number
LDA #<s11
LDX #>s11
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
JMP turnstart
overspent:
LDA #<s12
LDX #>s12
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
CMP #19
L42:
BCS winter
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
LDA #<s13
LDX #>s13
JSR print
LDA #0
STA doctor
LDA #0
STA doctor+1
nodoc:
LDA #<s14
LDX #>s14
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
LDA #<s15
LDX #>s15
JSR print
stock:
LDA #<s16
LDX #>s16
JSR print
LDA miles
LDX miles+1
JSR number
LDA #<s14
LDX #>s14
JSR print
LDA #<s17
LDX #>s17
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
LDA #<s18
LDX #>s18
JSR print
LDA fortflag+1
CMP #0
BNE L47
LDA fortflag
CMP #0
L47:
BEQ nofort
L48:
LDA #<s19
LDX #>s19
JSR print
JSR inputnum
LDA inputvalue
STA choice
LDA inputvalue+1
STA choice+1
LDA choice+1
CMP #0
BNE L51
LDA choice
CMP #1
L51:
BCC L49
LDA choice+1
CMP #0
BNE L52
LDA choice
CMP #4
L52:
BCS L49
JMP L50
L49:
LDA #<s4
LDX #>s4
JSR print
JMP L48
L50:
LDA choice+1
CMP #0
BNE L53
LDA choice
CMP #1
L53:
BEQ fort
LDA choice+1
CMP #0
BNE L54
LDA choice
CMP #2
L54:
BEQ hunt
JMP eat
nofort:
L55:
LDA #<s20
LDX #>s20
JSR print
JSR inputnum
LDA inputvalue
STA choice
LDA inputvalue+1
STA choice+1
LDA choice+1
CMP #0
BNE L58
LDA choice
CMP #1
L58:
BCC L56
LDA choice+1
CMP #0
BNE L59
LDA choice
CMP #3
L59:
BCS L56
JMP L57
L56:
LDA #<s4
LDX #>s4
JSR print
JMP L55
L57:
LDA choice+1
CMP #0
BNE L60
LDA choice
CMP #1
L60:
BEQ hunt
JMP eat
fort:
LDA #<s21
LDX #>s21
JSR print
L61:
LDA #<s22
LDX #>s22
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L64
LDA purchase
CMP #0
L64:
BCC L62
LDA purchase+1
CMP #2
BNE L65
LDA purchase
CMP #189
L65:
BCS L62
JMP L63
L62:
LDA #<s4
LDX #>s4
JSR print
JMP L61
L63:
LDA cash+1
CMP purchase+1
BNE L68
LDA cash
CMP purchase
L68:
BCC L66
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L69
LDA #0
STA cash
LDA #0
STA cash+1
L69:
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
JMP L67
L66:
LDA #<s23
LDX #>s23
JSR print
L67:
L70:
LDA #<s24
LDX #>s24
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L73
LDA purchase
CMP #0
L73:
BCC L71
LDA purchase+1
CMP #2
BNE L74
LDA purchase
CMP #189
L74:
BCS L71
JMP L72
L71:
LDA #<s4
LDX #>s4
JSR print
JMP L70
L72:
LDA cash+1
CMP purchase+1
BNE L77
LDA cash
CMP purchase
L77:
BCC L75
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L78
LDA #0
STA cash
LDA #0
STA cash+1
L78:
LDA #0
STA tmp
LDA #0
STA tmp+1
LDX #50
L79:
CLC
LDA tmp
ADC purchase
STA tmp
LDA tmp+1
ADC purchase+1
STA tmp+1
DEX
BNE L79
JSR two_thirds
CLC
LDA bullets
ADC tmp
STA bullets
LDA bullets+1
ADC tmp+1
STA bullets+1
JMP L76
L75:
LDA #<s25
LDX #>s25
JSR print
L76:
L80:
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
BNE L83
LDA purchase
CMP #0
L83:
BCC L81
LDA purchase+1
CMP #2
BNE L84
LDA purchase
CMP #189
L84:
BCS L81
JMP L82
L81:
LDA #<s4
LDX #>s4
JSR print
JMP L80
L82:
LDA cash+1
CMP purchase+1
BNE L87
LDA cash
CMP purchase
L87:
BCC L85
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L88
LDA #0
STA cash
LDA #0
STA cash+1
L88:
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
JMP L86
L85:
LDA #<s23
LDX #>s23
JSR print
L86:
L89:
LDA #<s27
LDX #>s27
JSR print
JSR inputnum
LDA inputvalue
STA purchase
LDA inputvalue+1
STA purchase+1
LDA purchase+1
CMP #0
BNE L92
LDA purchase
CMP #0
L92:
BCC L90
LDA purchase+1
CMP #2
BNE L93
LDA purchase
CMP #189
L93:
BCS L90
JMP L91
L90:
LDA #<s4
LDX #>s4
JSR print
JMP L89
L91:
LDA cash+1
CMP purchase+1
BNE L96
LDA cash
CMP purchase
L96:
BCC L94
SEC
LDA cash
SBC purchase
STA cash
LDA cash+1
SBC purchase+1
STA cash+1
BCS L97
LDA #0
STA cash
LDA #0
STA cash+1
L97:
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
JMP L95
L94:
LDA #<s23
LDX #>s23
JSR print
L95:
LDA #45
STA delay
LDA #0
STA delay+1
JMP eatcommon
hunt:
LDA bullets+1
CMP #0
BNE L98
LDA bullets
CMP #40
L98:
BCC noammo
JSR shoot
LDA #45
STA delay
LDA #0
STA delay+1
LDA shot+1
CMP #0
BNE L99
LDA shot
CMP #2
L99:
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
SEC
LDA bullets
SBC #10
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L100
LDA #0
STA bullets
LDA #0
STA bullets+1
L100:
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
BCS L101
LDA #0
STA bullets
LDA #0
STA bullets+1
L101:
LDA #<s28
LDX #>s28
JSR print
JMP eatcommon
huntnormal:
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA #0
STA chance
LDA #0
STA chance+1
LDX shot
huntchance:
CLC
LDA chance
ADC #13
STA chance
LDA chance+1
ADC #0
STA chance+1
DEX
BNE huntchance
LDA tmp+1
CMP chance+1
BNE L102
LDA tmp
CMP chance
L102:
BCC miss
LDA #48
STA tmp
LDA #0
STA tmp+1
SEC
LDA tmp
SBC shot
STA tmp
LDA tmp+1
SBC shot+1
STA tmp+1
BCS L103
LDA #0
STA tmp
LDA #0
STA tmp+1
L103:
SEC
LDA tmp
SBC shot
STA tmp
LDA tmp+1
SBC shot+1
STA tmp+1
BCS L104
LDA #0
STA tmp
LDA #0
STA tmp+1
L104:
CLC
LDA food
ADC tmp
STA food
LDA food+1
ADC tmp+1
STA food+1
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
L105:
SEC
LDA bullets
SBC shot
STA bullets
LDA bullets+1
SBC shot+1
STA bullets+1
BCS L106
LDA #0
STA bullets
LDA #0
STA bullets+1
L106:
SEC
LDA bullets
SBC shot
STA bullets
LDA bullets+1
SBC shot+1
STA bullets+1
BCS L107
LDA #0
STA bullets
LDA #0
STA bullets+1
L107:
LDA #<s29
LDX #>s29
JSR print
JMP eatcommon
miss:
LDA #<s30
LDX #>s30
JSR print
JMP eatcommon
noammo:
LDA #<s31
LDX #>s31
JSR print
JMP turnstart
eat:
LDA #0
STA delay
LDA #0
STA delay+1
eatcommon:
LDA food+1
CMP #0
BNE L108
LDA food
CMP #13
L108:
BCC starve
ration:
L109:
LDA #<s32
LDX #>s32
JSR print
JSR inputnum
LDA inputvalue
STA ration
LDA inputvalue+1
STA ration+1
LDA ration+1
CMP #0
BNE L112
LDA ration
CMP #1
L112:
BCC L110
LDA ration+1
CMP #0
BNE L113
LDA ration
CMP #4
L113:
BCS L110
JMP L111
L110:
LDA #<s4
LDX #>s4
JSR print
JMP L109
L111:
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
BNE L114
LDA food
CMP tmp
L114:
BCC toomuchfood
SEC
LDA food
SBC tmp
STA food
LDA food+1
SBC tmp+1
STA food+1
BCS L115
LDA #0
STA food
LDA #0
STA food+1
L115:
JMP travel
toomuchfood:
LDA #<s33
LDX #>s33
JSR print
JMP ration
travel:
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
SEC
LDA miles
SBC delay
STA miles
LDA miles+1
SBC delay+1
STA miles+1
BCS L116
LDA #0
STA miles
LDA #0
STA miles+1
L116:
LDA miles
STA tmp
LDA miles+1
STA tmp+1
LDX #0
riderband:
LDA tmp+1
CMP #0
BNE L117
LDA tmp
CMP #100
L117:
BCC riderprob
SEC
LDA tmp
SBC #100
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L118
LDA #0
STA tmp
LDA #0
STA tmp+1
L118:
INX
CPX #20
BCC riderband
riderprob:
LDA riderchances,X
STA chance
LDA #0
STA chance+1
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L119
LDA tmp
CMP chance
L119:
BCS events
LDA #10
JSR randbelow
STA friendly
LDA #0
STA friendly+1
LDA #<s34
LDX #>s34
JSR print
LDA friendly+1
CMP #0
BNE L120
LDA friendly
CMP #8
L120:
BCC hostileprint
LDA #<s35
LDX #>s35
JSR print
hostileprint:
LDA #<s36
LDX #>s36
JSR print
L121:
LDA #<s37
LDX #>s37
JSR print
JSR inputnum
LDA inputvalue
STA tactic
LDA inputvalue+1
STA tactic+1
LDA tactic+1
CMP #0
BNE L124
LDA tactic
CMP #1
L124:
BCC L122
LDA tactic+1
CMP #0
BNE L125
LDA tactic
CMP #5
L125:
BCS L122
JMP L123
L122:
LDA #<s4
LDX #>s4
JSR print
JMP L121
L123:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L126
LDA tmp
CMP #2
L126:
BCS ridertruth
LDA #9
STA tmp
LDA #0
STA tmp+1
SEC
LDA tmp
SBC friendly
STA tmp
LDA tmp+1
SBC friendly+1
STA tmp+1
BCS L127
LDA #0
STA tmp
LDA #0
STA tmp+1
L127:
LDA tmp
STA friendly
LDA tmp+1
STA friendly+1
ridertruth:
LDA friendly+1
CMP #0
BNE L128
LDA friendly
CMP #8
L128:
BCS friend
LDA tactic+1
CMP #0
BNE L129
LDA tactic
CMP #1
L129:
BEQ run
LDA tactic+1
CMP #0
BNE L130
LDA tactic
CMP #3
L130:
BEQ rideon
JSR shoot
LDA #80
STA tmp
LDA #0
STA tmp+1
LDX shot
BEQ riderammo
riderammoloop:
CLC
LDA tmp
ADC #40
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
DEX
BNE riderammoloop
riderammo:
LDA bullets+1
CMP tmp+1
BNE L131
LDA bullets
CMP tmp
L131:
BCC massacre
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L132
LDA #0
STA bullets
LDA #0
STA bullets+1
L132:
LDA shot+1
CMP #0
BNE L133
LDA shot
CMP #2
L133:
BCC goodrider
LDA shot+1
CMP #0
BNE L134
LDA shot
CMP #5
L134:
BCS riderdone
LDA #1
STA doctor
LDA #0
STA doctor+1
LDA #<s38
LDX #>s38
JSR print
JMP riderdone
goodrider:
LDA #<s39
LDX #>s39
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
BCS L135
LDA #0
STA misc
LDA #0
STA misc+1
L135:
SEC
LDA bullets
SBC #150
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L136
LDA #0
STA bullets
LDA #0
STA bullets+1
L136:
SEC
LDA ox
SBC #40
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L137
LDA #0
STA ox
LDA #0
STA ox+1
L137:
JMP riderdone
rideon:
LDA #10
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L138
LDA tmp
CMP #8
L138:
BCS events
SEC
LDA bullets
SBC #150
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L139
LDA #0
STA bullets
LDA #0
STA bullets+1
L139:
SEC
LDA misc
SBC #15
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L140
LDA #0
STA misc
LDA #0
STA misc+1
L140:
riderdone:
LDA #<s40
LDX #>s40
JSR print
JMP events
friend:
LDA tactic+1
CMP #0
BNE L141
LDA tactic
CMP #1
L141:
BEQ friendrun
LDA tactic+1
CMP #0
BNE L142
LDA tactic
CMP #2
L142:
BEQ friendattack
LDA tactic+1
CMP #0
BNE L143
LDA tactic
CMP #4
L143:
BEQ friendcircle
JMP events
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
BCS L144
LDA #0
STA ox
LDA #0
STA ox+1
L144:
JMP frienddone
friendattack:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L145
LDA #0
STA miles
LDA #0
STA miles+1
L145:
SEC
LDA bullets
SBC #100
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L146
LDA #0
STA bullets
LDA #0
STA bullets+1
L146:
JMP frienddone
friendcircle:
SEC
LDA miles
SBC #20
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L147
LDA #0
STA miles
LDA #0
STA miles+1
L147:
frienddone:
LDA #<s41
LDX #>s41
JSR print
events:
LDA #100
JSR randbelow
STA event
LDA #0
STA event+1
LDA event+1
CMP #0
BNE L148
LDA event
CMP #6
L148:
BCC event0
LDA event+1
CMP #0
BNE L149
LDA event
CMP #11
L149:
BCC event1
LDA event+1
CMP #0
BNE L150
LDA event
CMP #13
L150:
BCC event2
LDA event+1
CMP #0
BNE L151
LDA event
CMP #15
L151:
BCC event3
LDA event+1
CMP #0
BNE L152
LDA event
CMP #17
L152:
BCC event4
LDA event+1
CMP #0
BNE L153
LDA event
CMP #22
L153:
BCC event5
LDA event+1
CMP #0
BNE L154
LDA event
CMP #32
L154:
BCC event6
LDA event+1
CMP #0
BNE L155
LDA event
CMP #35
L155:
BCC event7
LDA event+1
CMP #0
BNE L156
LDA event
CMP #37
L156:
BCC event8
LDA event+1
CMP #0
BNE L157
LDA event
CMP #42
L157:
BCC event9
LDA event+1
CMP #0
BNE L158
LDA event
CMP #44
L158:
BCC event10
LDA event+1
CMP #0
BNE L159
LDA event
CMP #54
L159:
BCC event11
LDA event+1
CMP #0
BNE L160
LDA event
CMP #64
L160:
BCC event12
LDA event+1
CMP #0
BNE L161
LDA event
CMP #69
L161:
BCC event13
LDA event+1
CMP #0
BNE L162
LDA event
CMP #95
L162:
BCC event14
JMP event15
event0:
LDA #<s42
LDX #>s42
JSR print
SEC
LDA miles
SBC #15
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L163
LDA #0
STA miles
LDA #0
STA miles+1
L163:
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
BCS L164
LDA #0
STA miles
LDA #0
STA miles+1
L164:
SEC
LDA misc
SBC #8
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L165
LDA #0
STA misc
LDA #0
STA misc+1
L165:
JMP mountains
event1:
LDA #<s43
LDX #>s43
JSR print
SEC
LDA miles
SBC #25
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L166
LDA #0
STA miles
LDA #0
STA miles+1
L166:
SEC
LDA ox
SBC #20
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L167
LDA #0
STA ox
LDA #0
STA ox+1
L167:
JMP mountains
event2:
LDA #<s44
LDX #>s44
JSR print
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L168
LDA #0
STA miles
LDA #0
STA miles+1
L168:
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
BCS L169
LDA #0
STA miles
LDA #0
STA miles+1
L169:
SEC
LDA misc
SBC #2
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L170
LDA #0
STA misc
LDA #0
STA misc+1
L170:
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
BCS L171
LDA #0
STA misc
LDA #0
STA misc+1
L171:
JMP mountains
event3:
LDA #<s45
LDX #>s45
JSR print
SEC
LDA miles
SBC #17
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L172
LDA #0
STA miles
LDA #0
STA miles+1
L172:
JMP mountains
event4:
LDA #<s46
LDX #>s46
JSR print
SEC
LDA miles
SBC #10
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L173
LDA #0
STA miles
LDA #0
STA miles+1
L173:
JMP mountains
event5:
LDA #<s47
LDX #>s47
JSR print
SEC
LDA miles
SBC #2
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L174
LDA #0
STA miles
LDA #0
STA miles+1
L174:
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
BCS L175
LDA #0
STA miles
LDA #0
STA miles+1
L175:
JMP mountains
event6:
LDA miles+1
CMP #3
BNE L176
LDA miles
CMP #182
L176:
BCS cold
LDA #<s48
LDX #>s48
JSR print
SEC
LDA food
SBC #10
STA food
LDA food+1
SBC #0
STA food+1
BCS L177
LDA #0
STA food
LDA #0
STA food+1
L177:
SEC
LDA bullets
SBC #244
STA bullets
LDA bullets+1
SBC #1
STA bullets+1
BCS L178
LDA #0
STA bullets
LDA #0
STA bullets+1
L178:
SEC
LDA misc
SBC #15
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L179
LDA #0
STA misc
LDA #0
STA misc+1
L179:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L180
LDA #0
STA miles
LDA #0
STA miles+1
L180:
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
BCS L181
LDA #0
STA miles
LDA #0
STA miles+1
L181:
JMP mountains
event7:
LDA #<s49
LDX #>s49
JSR print
JSR shoot
LDA #0
STA tmp
LDA #0
STA tmp+1
LDX shot
BEQ banditdone
banditmul:
CLC
LDA tmp
ADC #20
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
DEX
BNE banditmul
banditdone:
LDA bullets+1
CMP tmp+1
BNE L182
LDA bullets
CMP tmp
L182:
BCC banditpoor
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L183
LDA #0
STA bullets
LDA #0
STA bullets+1
L183:
LDA shot+1
CMP #0
BNE L184
LDA shot
CMP #2
L184:
BCC mountains
JMP banditinjury
banditpoor:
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
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L185
LDA #0
STA misc
LDA #0
STA misc+1
L185:
SEC
LDA ox
SBC #20
STA ox
LDA ox+1
SBC #0
STA ox+1
BCS L186
LDA #0
STA ox
LDA #0
STA ox+1
L186:
LDA #<s50
LDX #>s50
JSR print
JMP mountains
event8:
LDA #<s51
LDX #>s51
JSR print
SEC
LDA food
SBC #40
STA food
LDA food+1
SBC #0
STA food+1
BCS L187
LDA #0
STA food
LDA #0
STA food+1
L187:
SEC
LDA bullets
SBC #144
STA bullets
LDA bullets+1
SBC #1
STA bullets+1
BCS L188
LDA #0
STA bullets
LDA #0
STA bullets+1
L188:
SEC
LDA misc
SBC #3
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L189
LDA #0
STA misc
LDA #0
STA misc+1
L189:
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
BCS L190
LDA #0
STA misc
LDA #0
STA misc+1
L190:
SEC
LDA miles
SBC #15
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L191
LDA #0
STA miles
LDA #0
STA miles+1
L191:
JMP mountains
event9:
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
BCS L192
LDA #0
STA miles
LDA #0
STA miles+1
L192:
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
BCS L193
LDA #0
STA miles
LDA #0
STA miles+1
L193:
JMP mountains
event10:
LDA #<s53
LDX #>s53
JSR print
SEC
LDA bullets
SBC #10
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L194
LDA #0
STA bullets
LDA #0
STA bullets+1
L194:
LDA misc+1
CMP #0
BNE L195
LDA misc
CMP #5
L195:
BCC snake
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L196
LDA #0
STA misc
LDA #0
STA misc+1
L196:
JMP mountains
event11:
LDA #<s54
LDX #>s54
JSR print
SEC
LDA food
SBC #30
STA food
LDA food+1
SBC #0
STA food+1
BCS L197
LDA #0
STA food
LDA #0
STA food+1
L197:
SEC
LDA clothes
SBC #20
STA clothes
LDA clothes+1
SBC #0
STA clothes+1
BCS L198
LDA #0
STA clothes
LDA #0
STA clothes+1
L198:
SEC
LDA miles
SBC #20
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L199
LDA #0
STA miles
LDA #0
STA miles+1
L199:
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
BCS L200
LDA #0
STA miles
LDA #0
STA miles+1
L200:
JMP mountains
event12:
LDA #<s55
LDX #>s55
JSR print
LDA bullets+1
CMP #0
BNE L201
LDA bullets
CMP #40
L201:
BCC wolves
JSR shoot
LDA #0
STA tmp
LDA #0
STA tmp+1
LDX shot
BEQ wilddone
wildloop:
CLC
LDA tmp
ADC #20
STA tmp
LDA tmp+1
ADC #0
STA tmp+1
DEX
BNE wildloop
wilddone:
SEC
LDA bullets
SBC tmp
STA bullets
LDA bullets+1
SBC tmp+1
STA bullets+1
BCS L202
LDA #0
STA bullets
LDA #0
STA bullets+1
L202:
LDA shot+1
CMP #0
BNE L203
LDA shot
CMP #3
L203:
BCS wildloss
LDA #<s56
LDX #>s56
JSR print
JMP mountains
wildloss:
SEC
LDA food
SBC shot
STA food
LDA food+1
SBC shot+1
STA food+1
BCS L204
LDA #0
STA food
LDA #0
STA food+1
L204:
SEC
LDA clothes
SBC shot
STA clothes
LDA clothes+1
SBC shot+1
STA clothes+1
BCS L205
LDA #0
STA clothes
LDA #0
STA clothes+1
L205:
JMP mountains
event13:
LDA #<s57
LDX #>s57
JSR print
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L206
LDA #0
STA miles
LDA #0
STA miles+1
L206:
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
BCS L207
LDA #0
STA miles
LDA #0
STA miles+1
L207:
SEC
LDA bullets
SBC #200
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L208
LDA #0
STA bullets
LDA #0
STA bullets+1
L208:
SEC
LDA misc
SBC #4
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L209
LDA #0
STA misc
LDA #0
STA misc+1
L209:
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
BCS L210
LDA #0
STA misc
LDA #0
STA misc+1
L210:
JMP mountains
event14:
LDA ration+1
CMP #0
BNE L211
LDA ration
CMP #1
L211:
BEQ illness
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA ration+1
CMP #0
BNE L212
LDA ration
CMP #2
L212:
BEQ illmed
LDA tmp+1
CMP #0
BNE L213
LDA tmp
CMP #50
L213:
BCC illness
JMP mountains
illmed:
LDA tmp+1
CMP #0
BNE L214
LDA tmp
CMP #75
L214:
BCC illness
JMP mountains
event15:
LDA #<s58
LDX #>s58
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
LDA #<s59
LDX #>s59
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
LDA clothes+1
CMP tmp+1
BNE L215
LDA clothes
CMP tmp
L215:
BCC illness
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
BNE L216
LDA tmp
CMP chance
L216:
BCC mild
LDA #60
STA chance
LDA #0
STA chance+1
LDA ration+1
CMP #0
BNE L217
LDA ration
CMP #1
L217:
BEQ illroll
LDA #90
STA chance
LDA #0
STA chance+1
LDA ration+1
CMP #0
BNE L218
LDA ration
CMP #2
L218:
BEQ illroll
LDA #98
STA chance
LDA #0
STA chance+1
illroll:
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L219
LDA tmp
CMP chance
L219:
BCC badill
LDA #<s60
LDX #>s60
JSR print
LDA misc+1
CMP #0
BNE L220
LDA misc
CMP #10
L220:
BCC nomed
SEC
LDA misc
SBC #10
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L221
LDA #0
STA misc
LDA #0
STA misc+1
L221:
LDA #1
STA doctor
LDA #0
STA doctor+1
JMP mountains
mild:
LDA #<s61
LDX #>s61
JSR print
LDA misc+1
CMP #0
BNE L222
LDA misc
CMP #2
L222:
BCC nomed
SEC
LDA misc
SBC #2
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L223
LDA #0
STA misc
LDA #0
STA misc+1
L223:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L224
LDA #0
STA miles
LDA #0
STA miles+1
L224:
JMP mountains
badill:
LDA #<s62
LDX #>s62
JSR print
LDA misc+1
CMP #0
BNE L225
LDA misc
CMP #5
L225:
BCC nomed
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L226
LDA #0
STA misc
LDA #0
STA misc+1
L226:
SEC
LDA miles
SBC #5
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L227
LDA #0
STA miles
LDA #0
STA miles+1
L227:
JMP mountains
mountains:
LDA miles+1
CMP #3
BNE L228
LDA miles
CMP #182
L228:
BCC nextturn
LDA miles
STA tmp
LDA miles+1
STA tmp+1
LDX #0
mountband:
LDA tmp+1
CMP #0
BNE L229
LDA tmp
CMP #100
L229:
BCC mountprob
SEC
LDA tmp
SBC #100
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L230
LDA #0
STA tmp
LDA #0
STA tmp+1
L230:
INX
CPX #20
BCC mountband
mountprob:
LDA mountainchances,X
STA chance
LDA #0
STA chance+1
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP chance+1
BNE L231
LDA tmp
CMP chance
L231:
BCS passes
LDA #<s63
LDX #>s63
JSR print
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L232
LDA tmp
CMP #10
L232:
BCC mountlost
LDA #100
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA tmp+1
CMP #0
BNE L233
LDA tmp
CMP #11
L233:
BCC mountdamage
LDA #<s64
LDX #>s64
JSR print
SEC
LDA miles
SBC #45
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L234
LDA #0
STA miles
LDA #0
STA miles+1
L234:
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
BCS L235
LDA #0
STA miles
LDA #0
STA miles+1
L235:
JMP passes
mountlost:
LDA #<s65
LDX #>s65
JSR print
SEC
LDA miles
SBC #60
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L236
LDA #0
STA miles
LDA #0
STA miles+1
L236:
JMP passes
mountdamage:
LDA #<s66
LDX #>s66
JSR print
SEC
LDA misc
SBC #5
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L237
LDA #0
STA misc
LDA #0
STA misc+1
L237:
SEC
LDA bullets
SBC #200
STA bullets
LDA bullets+1
SBC #0
STA bullets+1
BCS L238
LDA #0
STA bullets
LDA #0
STA bullets+1
L238:
SEC
LDA miles
SBC #20
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L239
LDA #0
STA miles
LDA #0
STA miles+1
L239:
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
BCS L240
LDA #0
STA miles
LDA #0
STA miles+1
L240:
passes:
LDA passone+1
CMP #0
BNE L241
LDA passone
CMP #1
L241:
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
BNE L242
LDA tmp
CMP #8
L242:
BCC blizzard
LDA #<s67
LDX #>s67
JSR print
JMP nextturn
secondpass:
LDA miles+1
CMP #6
BNE L243
LDA miles
CMP #164
L243:
BCC nextturn
LDA passtwo+1
CMP #0
BNE L244
LDA passtwo
CMP #1
L244:
BEQ nextturn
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
BNE L245
LDA tmp
CMP #7
L245:
BCS nextturn
blizzard:
LDA #<s68
LDX #>s68
JSR print
SEC
LDA food
SBC #25
STA food
LDA food+1
SBC #0
STA food+1
BCS L246
LDA #0
STA food
LDA #0
STA food+1
L246:
SEC
LDA misc
SBC #10
STA misc
LDA misc+1
SBC #0
STA misc+1
BCS L247
LDA #0
STA misc
LDA #0
STA misc+1
L247:
SEC
LDA bullets
SBC #44
STA bullets
LDA bullets+1
SBC #1
STA bullets+1
BCS L248
LDA #0
STA bullets
LDA #0
STA bullets+1
L248:
SEC
LDA miles
SBC #30
STA miles
LDA miles+1
SBC #0
STA miles+1
BCS L249
LDA #0
STA miles
LDA #0
STA miles+1
L249:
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
BCS L250
LDA #0
STA miles
LDA #0
STA miles+1
L250:
LDA clothes+1
CMP #0
BNE L251
LDA clothes
CMP #18
L251:
BCC nomed
nextturn:
LDA miles+1
CMP prev+1
BNE L252
LDA miles
CMP prev
L252:
BCS progressok
LDA prev
STA miles
LDA prev+1
STA miles+1
progressok:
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
LDA #<s69
LDX #>s69
JSR print
JMP death
winter:
LDA #<s70
LDX #>s70
JSR print
JMP death
nodoctor:
LDA #<s71
LDX #>s71
JSR print
JMP death
nomed:
LDA #<s72
LDX #>s72
JSR print
JMP death
snake:
LDA #<s73
LDX #>s73
JSR print
JMP death
wolves:
LDA #<s74
LDX #>s74
JSR print
JMP death
massacre:
LDA #<s75
LDX #>s75
JSR print
JMP death
death:
LDA #<s76
LDX #>s76
JSR print
JSR inputword
LDA #<s77
LDX #>s77
JSR print
JSR inputword
LDA #<s78
LDX #>s78
JSR print
JSR inputword
LDA wordbuf
CMP #89
BNE sadie
LDA #<s79
LDX #>s79
JSR print
JMP condolence
sadie:
LDA #<s80
LDX #>s80
JSR print
condolence:
LDA #<s81
LDX #>s81
JSR print
JMP again
win:
JSR arrival
LDA #<s82
LDX #>s82
JSR print
JSR arrivaldate
LDA #<s17
LDX #>s17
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
LDA #<s18
LDX #>s18
JSR print
LDA #<s83
LDX #>s83
JSR print
again:
LDA #<s84
LDX #>s84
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
BNE L253
LDA tmp
CMP #3
L253:
BCC thirddone
SEC
LDA tmp
SBC #3
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L254
LDA #0
STA tmp
LDA #0
STA tmp+1
L254:
CLC
LDA quot
ADC #2
STA quot
LDA quot+1
ADC #0
STA quot+1
JMP thirdloop
thirddone:
LDA tmp+1
CMP #0
BNE L255
LDA tmp
CMP #2
L255:
BCC thirdfinish
CLC
LDA quot
ADC #1
STA quot
LDA quot+1
ADC #0
STA quot+1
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
BNE L256
LDA tmp
CMP #5
L256:
BCC divdone
SEC
LDA tmp
SBC #5
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L257
LDA #0
STA tmp
LDA #0
STA tmp+1
L257:
CLC
LDA quot
ADC #1
STA quot
LDA quot+1
ADC #0
STA quot+1
JMP divloop
divdone:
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
BCS L258
LDA #0
STA distance
LDA #0
STA distance+1
L258:
LDA #248
STA left
LDA #7
STA left+1
SEC
LDA left
SBC prev
STA left
LDA left+1
SBC prev+1
STA left+1
BCS L259
LDA #0
STA left
LDA #0
STA left+1
L259:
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
DEX
BNE arrmul
LDA #0
STA days
LDA #0
STA days+1
arrdiv:
LDA tmp+1
CMP distance+1
BNE L260
LDA tmp
CMP distance
L260:
BCC arrdaydone
SEC
LDA tmp
SBC distance
STA tmp
LDA tmp+1
SBC distance+1
STA tmp+1
BCS L261
LDA #0
STA tmp
LDA #0
STA tmp+1
L261:
CLC
LDA days
ADC #1
STA days
LDA days+1
ADC #0
STA days+1
JMP arrdiv
arrdaydone:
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
BCS L262
LDA #0
STA tmp
LDA #0
STA tmp+1
L262:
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
LDA miles
STA unused
LDA miles+1
STA unused+1
SEC
LDA unused
SBC #248
STA unused
LDA unused+1
SBC #7
STA unused+1
BCS L263
LDA #0
STA unused
LDA #0
STA unused+1
L263:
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
DEX
BNE refundmul
refunddiv:
LDA tmp+1
CMP distance+1
BNE L264
LDA tmp
CMP distance
L264:
BCC refunddone
SEC
LDA tmp
SBC distance
STA tmp
LDA tmp+1
SBC distance+1
STA tmp+1
BCS L265
LDA #0
STA tmp
LDA #0
STA tmp+1
L265:
CLC
LDA food
ADC #1
STA food
LDA food+1
ADC #0
STA food+1
JMP refunddiv
refunddone:
LDA #248
STA miles
LDA #7
STA miles+1
RTS
arrivaldate:
LDA days
STA tmp
LDA days+1
STA tmp+1
weekdaymod:
LDA tmp+1
CMP #0
BNE L266
LDA tmp
CMP #7
L266:
BCC weekdayout
SEC
LDA tmp
SBC #7
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L267
LDA #0
STA tmp
LDA #0
STA tmp+1
L267:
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
LDX #2
monthloop:
LDA monthlength,X
STA divisor2
LDA #0
STA divisor2+1
LDA tmp+1
CMP divisor2+1
BNE L268
LDA tmp
CMP divisor2
L268:
BCC monthout
SEC
LDA tmp
SBC divisor2
STA tmp
LDA tmp+1
SBC divisor2+1
STA tmp+1
BCS L269
LDA #0
STA tmp
LDA #0
STA tmp+1
L269:
INX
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
LDA #<s85
LDX #>s85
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
BNE L270
LDA tmp
CMP #3
L270:
BCC div3done
SEC
LDA tmp
SBC #3
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L271
LDA #0
STA tmp
LDA #0
STA tmp+1
L271:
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
shoot:
LDA #4
JSR randbelow
STA tmp
LDA #0
STA tmp+1
LDA #<s86
LDX #>s86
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
LDA #<s87
LDX #>s87
JSR print
LDA $13
STA clockstart+1
LDA $14
STA clockstart
JSR inputword
SEC
LDA $14
SBC clockstart
STA elapsed
LDA $13
SBC clockstart+1
STA elapsed+1
LDX #0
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
LDA #9
STA shot
LDA #0
STA shot+1
RTS
timed:
LDA #0
STA shot
LDA #0
STA shot+1
LDA #60
STA tickspersec
LDA $D014
AND #14
BNE timecalc
LDA #50
STA tickspersec
timecalc:
LDA elapsed+1
BNE subtractsec
LDA elapsed
CMP tickspersec
BCC timeskill
subtractsec:
SEC
LDA elapsed
SBC tickspersec
STA elapsed
LDA elapsed+1
SBC #0
STA elapsed+1
INC shot
LDA shot
CMP #14
BCC timecalc
timeskill:
LDA skill
STA tmp
LDA skill+1
STA tmp+1
SEC
LDA tmp
SBC #1
STA tmp
LDA tmp+1
SBC #0
STA tmp+1
BCS L272
LDA #0
STA tmp
LDA #0
STA tmp+1
L272:
SEC
LDA shot
SBC tmp
STA shot
LDA shot+1
SBC tmp+1
STA shot+1
BCS L273
LDA #0
STA shot
LDA #0
STA shot+1
L273:
RTS
mountainchances:
.byte 77,77,77,76,75,75,74,72,70,68,64,59,51,42,34,30,34,42,51,59,64
monthlength:
.byte 31,28,31,30,31,30,31,31,30,31,30,31
weekdaylo:
.byte <s88,<s89,<s90,<s91,<s92,<s93,<s94
weekdayhi:
.byte >s88,>s89,>s90,>s91,>s92,>s93,>s94
monthlo:
.byte <s95,<s96,<s97,<s98,<s99,<s100,<s101,<s102,<s103,<s104,<s105,<s106
monthhi:
.byte >s95,>s96,>s97,>s98,>s99,>s100,>s101,>s102,>s103,>s104,>s105,>s106
riderchances:
.byte 30,38,46,55,59,55,46,38,30,25,22,19,17,15,14,14,13,12,12,12,11
dateslo:
.byte <s107,<s108,<s109,<s110,<s111,<s112,<s113,<s114,<s115,<s116,<s117,<s118,<s119,<s120,<s121,<s122,<s123,<s124,<s125
dateshi:
.byte >s107,>s108,>s109,>s110,>s111,>s112,>s113,>s114,>s115,>s116,>s117,>s118,>s119,>s120,>s121,>s122,>s123,>s124,>s125
shootlo:
.byte <s126,<s127,<s128,<s129
shoothi:
.byte >s126,>s127,>s128,>s129
bullets:
.word 0
cash:
.word 0
chance:
.word 0
choice:
.word 0
clothes:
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
event:
.word 0
food:
.word 0
fortflag:
.word 0
friendly:
.word 0
ill:
.word 0
left:
.word 0
miles:
.word 0
misc:
.word 0
ox:
.word 0
passone:
.word 0
passtwo:
.word 0
prev:
.word 0
purchase:
.word 0
quot:
.word 0
ration:
.word 0
rationcost:
.word 0
shot:
.word 0
skill:
.word 0
tactic:
.word 0
tmp:
.word 0
turn:
.word 0
unused:
.word 0
s0:
.text '                       THE OREGON TRAIL\n              1978 TEXT EDITION - ATARI MAINFRAME\n\nESC RETURNS TO MAIN MENU.\n\n'
s1:
.text 'DO YOU NEED INSTRUCTIONS (YES/NO)? '
s2:
.text '\nTHIS PROGRAM SIMULATES A TRIP OVER THE OREGON TRAIL FROM\nINDEPENDENCE, MISSOURI TO OREGON CITY, OREGON IN 1847.\nYOUR FAMILY OF FIVE WILL COVER 2040 MILES IN 5-6 MONTHS\nIF YOU MAKE IT ALIVE.\n\nYOU SAVED $900 AND PAID $200 FOR A WAGON. SPEND THE REST\nON OXEN ($200-$300), FOOD, AMMUNITION ($1 FOR 50 BULLETS),\nCLOTHING AND MISCELLANEOUS SUPPLIES (MEDICINE, REPAIRS).\nSUPPLIES COST MORE AT FORTS. YOU CAN HUNT FOR FOOD.\nWHEN ASKED TO SHOOT, TYPE THE WORD AND PRESS RETURN.\nTHE FASTER AND MORE ACCURATE YOU ARE, THE BETTER.\nALL SUPPLIES ARE IN DOLLAR AMOUNTS EXCEPT BULLETS.\nENTER AMOUNTS WITHOUT A DOLLAR SIGN. GOOD LUCK!\n'
s3:
.text '\nHOW GOOD A SHOT ARE YOU WITH YOUR RIFLE?\n1. ACE MARKSMAN  2. GOOD SHOT  3. FAIR TO MIDDLIN\n4. NEED MORE PRACTICE  5. SHAKY KNEES\n? '
s4:
.text 'TRY AGAIN.\n'
s5:
.text 'HOW MUCH DO YOU WANT TO SPEND ON YOUR OXEN TEAM? '
s6:
.text 'HOW MUCH DO YOU WANT TO SPEND ON FOOD? '
s7:
.text 'HOW MUCH DO YOU WANT TO SPEND ON AMMUNITION? '
s8:
.text 'HOW MUCH DO YOU WANT TO SPEND ON CLOTHING? '
s9:
.text 'HOW MUCH DO YOU WANT TO SPEND ON MISCELLANEOUS SUPPLIES? '
s10:
.text 'AFTER ALL YOUR PURCHASES, YOU HAVE $'
s11:
.text ' LEFT.\n'
s12:
.text 'YOU OVERSPENT--YOU ONLY HAD $700. BUY AGAIN.\n'
s13:
.text "DOCTOR'S BILL IS $20.\n"
s14:
.text '\n'
s15:
.text "YOU'D BETTER HUNT OR BUY FOOD SOON!\n"
s16:
.text 'TOTAL MILEAGE IS '
s17:
.text 'FOOD        BULLETS     CLOTHING    MISC. SUPP. CASH\n'
s18:
.text '\n\n'
s19:
.text 'DO YOU WANT TO (1) STOP AT THE NEXT FORT, (2) HUNT,\nOR (3) CONTINUE? '
s20:
.text 'DO YOU WANT TO (1) HUNT, OR (2) CONTINUE? '
s21:
.text 'ENTER WHAT YOU WISH TO SPEND ON THE FOLLOWING:\n'
s22:
.text 'FOOD? '
s23:
.text "YOU DON'T HAVE THAT MUCH--NO PURCHASE.\n"
s24:
.text 'AMMUNITION? '
s25:
.text 'NOT ENOUGH CASH--NO PURCHASE.\n'
s26:
.text 'CLOTHING? '
s27:
.text 'MISCELLANEOUS SUPPLIES? '
s28:
.text 'RIGHT BETWEEN THE EYES--YOU GOT A BIG ONE!\nFULL BELLIES TONIGHT!\n'
s29:
.text 'NICE SHOT--GOOD EATING TONIGHT!\n'
s30:
.text 'YOU MISSED--YOUR DINNER GOT AWAY.\n'
s31:
.text 'YOU NEED MORE BULLETS TO GO HUNTING.\n'
s32:
.text 'DO YOU WANT TO EAT (1) POORLY (2) MODERATELY\nOR (3) WELL? '
s33:
.text "YOU CAN'T EAT THAT WELL.\n"
s34:
.text 'RIDERS AHEAD. THEY '
s35:
.text "DON'T "
s36:
.text 'LOOK HOSTILE.\n'
s37:
.text 'TACTICS: (1) RUN (2) ATTACK (3) CONTINUE (4) CIRCLE WAGONS\n? '
s38:
.text 'YOU WERE INJURED. YOU NEED A DOCTOR.\n'
s39:
.text 'NICE SHOOTING--YOU DROVE THEM OFF.\n'
s40:
.text 'RIDERS WERE HOSTILE--CHECK FOR LOSSES.\n'
s41:
.text 'RIDERS WERE FRIENDLY--CHECK FOR LOSSES.\n'
s42:
.text 'WAGON BREAKS DOWN--TIME AND SUPPLIES LOST.\n'
s43:
.text 'OX INJURES LEG--SLOWS YOU DOWN.\n'
s44:
.text 'YOUR DAUGHTER BROKE HER ARM. SUPPLIES USED FOR A SLING.\n'
s45:
.text 'OX WANDERS OFF--TIME SPENT LOOKING FOR IT.\n'
s46:
.text 'YOUR SON GETS LOST--TIME SPENT LOOKING FOR HIM.\n'
s47:
.text 'UNSAFE WATER--TIME LOST LOOKING FOR A CLEAN SPRING.\n'
s48:
.text 'HEAVY RAINS--TIME AND SUPPLIES LOST.\n'
s49:
.text 'BANDITS ATTACK!\n'
s50:
.text 'YOU WERE SHOT IN THE LEG.\n'
s51:
.text 'FIRE IN YOUR WAGON--FOOD AND SUPPLIES DAMAGED.\n'
s52:
.text 'LOST YOUR WAY IN HEAVY FOG.\n'
s53:
.text 'A POISONOUS SNAKE BIT YOU.\n'
s54:
.text 'WAGON SWAMPED FORDING A RIVER--FOOD AND CLOTHES LOST.\n'
s55:
.text 'WILD ANIMALS ATTACK!\n'
s56:
.text 'NICE SHOOTING--THEY DID NOT GET MUCH.\n'
s57:
.text 'HAIL STORM--SUPPLIES DAMAGED.\n'
s58:
.text 'HELPFUL INDIGENOUS PEOPLE SHOW YOU WHERE TO FIND FOOD.\n'
s59:
.text 'COLD WEATHER IN THE MOUNTAINS.\n'
s60:
.text 'SERIOUS ILLNESS--STOP FOR MEDICAL ATTENTION.\n'
s61:
.text 'MILD ILLNESS--MEDICINE USED.\n'
s62:
.text 'BAD ILLNESS--MEDICINE USED.\n'
s63:
.text 'RUGGED MOUNTAINS.\n'
s64:
.text 'THE GOING GETS SLOW.\n'
s65:
.text 'YOU GOT LOST--TIME LOST FINDING THE TRAIL.\n'
s66:
.text 'WAGON DAMAGED--TIME AND SUPPLIES LOST.\n'
s67:
.text 'YOU MADE IT SAFELY THROUGH SOUTH PASS--NO SNOW.\n'
s68:
.text 'BLIZZARD IN MOUNTAIN PASS--TIME AND SUPPLIES LOST.\n'
s69:
.text '\nYOU RAN OUT OF FOOD AND STARVED TO DEATH.\n'
s70:
.text '\nYOUR FAMILY DIES IN THE FIRST BLIZZARD OF WINTER.\n'
s71:
.text "\nYOU CAN'T AFFORD A DOCTOR.\n"
s72:
.text '\nYOU RAN OUT OF MEDICAL SUPPLIES. YOU DIED OF ILLNESS.\n'
s73:
.text '\nYOU DIED OF SNAKEBITE WITHOUT MEDICINE.\n'
s74:
.text '\nTHE WOLVES OVERPOWERED YOU. YOU DIED OF INJURIES.\n'
s75:
.text '\nYOU RAN OUT OF BULLETS AND WERE KILLED BY RIDERS.\n'
s76:
.text '\nTHERE ARE A FEW FORMALITIES WE MUST GO THROUGH.\nWOULD YOU LIKE A MINISTER? '
s77:
.text 'WOULD YOU LIKE A FANCY FUNERAL? '
s78:
.text 'WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? '
s79:
.text 'THAT WILL BE $4.50 FOR THE TELEGRAPH CHARGE.\n'
s80:
.text 'BUT YOUR AUNT SADIE IN ST. LOUIS IS WORRIED ABOUT YOU.\n'
s81:
.text 'WE ARE SORRY YOU DID NOT MAKE IT TO OREGON.\nBETTER LUCK NEXT TIME.\n\nTHE OREGON CITY CHAMBER OF COMMERCE\n'
s82:
.text '\nYOU FINALLY ARRIVED AT OREGON CITY AFTER 2040 LONG MILES!\nA REAL PIONEER!\n\n'
s83:
.text 'PRESIDENT JAMES K. POLK SENDS HIS CONGRATULATIONS\nAND WISHES YOU A PROSPEROUS LIFE AT YOUR NEW HOME.\n'
s84:
.text '\nPLAY AGAIN (YES/NO)? '
s85:
.text ' 1847\n\n'
s86:
.text 'TYPE '
s87:
.text ' ? '
s88:
.text 'MONDAY '
s89:
.text 'TUESDAY '
s90:
.text 'WEDNESDAY '
s91:
.text 'THURSDAY '
s92:
.text 'FRIDAY '
s93:
.text 'SATURDAY '
s94:
.text 'SUNDAY '
s95:
.text 'JANUARY '
s96:
.text 'FEBRUARY '
s97:
.text 'MARCH '
s98:
.text 'APRIL '
s99:
.text 'MAY '
s100:
.text 'JUNE '
s101:
.text 'JULY '
s102:
.text 'AUGUST '
s103:
.text 'SEPTEMBER '
s104:
.text 'OCTOBER '
s105:
.text 'NOVEMBER '
s106:
.text 'DECEMBER '
s107:
.text 'MONDAY MARCH 29 1847\n'
s108:
.text 'MONDAY APRIL 12 1847\n'
s109:
.text 'MONDAY APRIL 26 1847\n'
s110:
.text 'MONDAY MAY 10 1847\n'
s111:
.text 'MONDAY MAY 24 1847\n'
s112:
.text 'MONDAY JUNE 07 1847\n'
s113:
.text 'MONDAY JUNE 21 1847\n'
s114:
.text 'MONDAY JULY 05 1847\n'
s115:
.text 'MONDAY JULY 19 1847\n'
s116:
.text 'MONDAY AUGUST 02 1847\n'
s117:
.text 'MONDAY AUGUST 16 1847\n'
s118:
.text 'MONDAY AUGUST 30 1847\n'
s119:
.text 'MONDAY SEPTEMBER 13 1847\n'
s120:
.text 'MONDAY SEPTEMBER 27 1847\n'
s121:
.text 'MONDAY OCTOBER 11 1847\n'
s122:
.text 'MONDAY OCTOBER 25 1847\n'
s123:
.text 'MONDAY NOVEMBER 08 1847\n'
s124:
.text 'MONDAY NOVEMBER 22 1847\n'
s125:
.text 'MONDAY DECEMBER 06 1847\n'
s126:
.text 'BANG'
s127:
.text 'BLAM'
s128:
.text 'POW'
s129:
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
randtry:
LDA $D20A
CMP #200
BCS randtry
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
expected:
.word 0
clockstart:
.word 0
elapsed:
.word 0
tickspersec:
.byte 60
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
.byte 96,144,16,32,64,0,64,0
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
.byte 96,144,16,32,64,0,64,0
glyph29:
.byte 0,0,240,0,240,0,0,0
glyph30:
.byte 96,144,16,32,64,0,64,0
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
.byte 240,96,96,96,96,96,96,0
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
.byte 96,144,16,32,64,0,64,0
glyph60:
.byte 96,144,16,32,64,0,64,0
glyph61:
.byte 96,144,16,32,64,0,64,0
glyph62:
.byte 96,144,16,32,64,0,64,0
glyph63:
.byte 96,144,16,32,64,0,64,0
rowlo:
.byte 0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0,64,128,192,0
rowhi:
.byte 112,113,114,115,117,118,119,120,122,123,124,125,128,129,130,131,133,134,135,136,138,139,140,141,144
shift:
.byte 0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3,0,5,2,7,4,1,6,3
bytecol:
.byte 0,0,1,1,2,3,3,4,5,5,6,6,7,8,8,9,10,10,11,11,12,13,13,14,15,15,16,16,17,18,18,19,20,20,21,21,22,23,23,24,25,25,26,26,27,28,28,29,30,30,31,31,32,33,33,34,35,35,36,36,37,38,38,39
.org $6400
displaylist:
.byte $70,$70,$70
.byte $4F,0,112,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,113,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,114,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,115,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,117,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,118,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,119,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,120,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,122,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,123,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,124,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,125,$0F,$0F,$0F,$0F,$0F,$0F,$0F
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
.byte $41,<displaylist,>displaylist
.org $6500
displaylist2:
.byte $70,$70,$70
.byte $4F,0,112,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,113,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,114,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,115,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,117,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,118,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,119,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,120,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,0,122,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,64,123,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,128,124,$0F,$0F,$0F,$0F,$0F,$0F,$0F
.byte $4F,192,125,$0F,$0F,$0F,$0F,$0F,$0F,$0F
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
.byte $41,<displaylist2,>displaylist2
