from pathlib import Path
import random
# 1978 listing, pp 137-139, native Atari adaptation. Integer arithmetic.
a=[]; strings={}; seq=0
vars=set()
def e(*s): a.extend(s)
def lab(s): e(s+':')
def new():
 global seq
 seq+=1;return 'L'+str(seq)
def p(s):
 if s not in strings:strings[s]='s'+str(len(strings))
 t=strings[s];e('LDA #<'+t,'LDX #>'+t,'JSR print')
def n(v):
 vars.add(v);e('LDA '+v,'LDX '+v+'+1','JSR number')
def val(v,i):
 if isinstance(v,int):return '#'+str((v>>(8*i))&255)
 vars.add(v);return v+('' if i==0 else '+1')
def setv(v,x):
 vars.add(v);e('LDA '+val(x,0),'STA '+v,'LDA '+val(x,1),'STA '+v+'+1')
def add(v,x):
 vars.add(v);e('CLC','LDA '+v,'ADC '+val(x,0),'STA '+v,'LDA '+v+'+1','ADC '+val(x,1),'STA '+v+'+1')
def sub(v,x,sat=True):
 vars.add(v);e('SEC','LDA '+v,'SBC '+val(x,0),'STA '+v,'LDA '+v+'+1','SBC '+val(x,1),'STA '+v+'+1')
 if sat:
  t=new();e('BCS '+t);setv(v,0);lab(t)
def cmp(v,x):
 vars.add(v);t=new();e('LDA '+v+'+1','CMP '+val(x,1),'BNE '+t,'LDA '+v,'CMP '+val(x,0));lab(t)
def lt(v,x,t):cmp(v,x);e('BCC '+t)
def ge(v,x,t):cmp(v,x);e('BCS '+t)
def eq(v,x,t):cmp(v,x);e('BEQ '+t)
def jump(t):e('JMP '+t)
def rand(v,max):
 vars.add(v);e('LDA #'+str(max),'JSR randbelow','STA '+v,'LDA #0','STA '+v+'+1')
def inp(v):vars.add(v);e('JSR inputnum','LDA inputvalue','STA '+v,'LDA inputvalue+1','STA '+v+'+1')
def ask(v,s,lo,hi):
 l=new();bad=new();done=new();lab(l);p(s);inp(v);lt(v,lo,bad);ge(v,hi+1,bad);jump(done);lab(bad);p('TRY AGAIN.\n');jump(l);lab(done)
def spend(v):
 t=new();done=new();lt('cash','purchase',t);sub('cash','purchase');setv('tmp','purchase');e('JSR two_thirds');add(v,'tmp');jump(done);lab(t);p("YOU DON'T HAVE THAT MUCH--NO PURCHASE.\n");lab(done)
def loss(v,base,spread=0):
 sub(v,base)
 if spread:rand('tmp',spread);sub(v,'tmp')
def showstock():
 p('FOOD        BULLETS     CLOTHING    MISC. SUPP. CASH\n')
 for i,v in enumerate(['food','bullets','clothes','misc','cash']):
  e('LDA #'+str(i*12),'STA column');n(v)
 p('\n\n')
def saynum(s,v,end='\n'):p(s);n(v);p(end)
# start
lab('start');e('CLD','JSR initvideo','NOP','NOP','NOP');lab('restart');e('JSR clear');p('                       THE OREGON TRAIL\n              1978 TEXT EDITION - ATARI MAINFRAME\n\nESC RETURNS TO MAIN MENU.\n\n');p('DO YOU NEED INSTRUCTIONS (YES/NO)? ');e('JSR inputword','LDA wordbuf','CMP #78','BEQ choose_skill');p('\nTHIS PROGRAM SIMULATES A TRIP OVER THE OREGON TRAIL FROM\nINDEPENDENCE, MISSOURI TO OREGON CITY, OREGON IN 1847.\nYOUR FAMILY OF FIVE WILL COVER 2040 MILES IN 5-6 MONTHS\nIF YOU MAKE IT ALIVE.\n\nYOU SAVED $900 AND PAID $200 FOR A WAGON. SPEND THE REST\nON OXEN ($200-$300), FOOD, AMMUNITION ($1 FOR 50 BULLETS),\nCLOTHING AND MISCELLANEOUS SUPPLIES (MEDICINE, REPAIRS).\nSUPPLIES COST MORE AT FORTS. YOU CAN HUNT FOR FOOD.\nWHEN ASKED TO SHOOT, TYPE THE WORD AND PRESS RETURN.\nTHE FASTER AND MORE ACCURATE YOU ARE, THE BETTER.\nALL SUPPLIES ARE IN DOLLAR AMOUNTS EXCEPT BULLETS.\nENTER AMOUNTS WITHOUT A DOLLAR SIGN. GOOD LUCK!\n');lab('choose_skill');ask('skill','\nHOW GOOD A SHOT ARE YOU WITH YOUR RIFLE?\n1. ACE MARKSMAN  2. GOOD SHOT  3. FAIR TO MIDDLIN\n4. NEED MORE PRACTICE  5. SHAKY KNEES\n? ',1,5)
lab('buy');setv('cash',700)
for v,s,lo,hi in [('ox','YOUR OXEN TEAM',200,300),('food','FOOD',0,700),('bullets','AMMUNITION',0,700),('clothes','CLOTHING',0,700),('misc','MISCELLANEOUS SUPPLIES',0,700)]:
 ask(v,'HOW MUCH DO YOU WANT TO SPEND ON '+s+'? ',lo,hi);lt('cash',v,'overspent');sub('cash',v)
setv('tmp','bullets');setv('bullets',0);e('LDX #50');lab('ammo_mul');add('bullets','tmp');e('DEX','BNE ammo_mul');saynum('AFTER ALL YOUR PURCHASES, YOU HAVE $', 'cash',' LEFT.\n');
for v in ['miles','turn','doctor','passone','passtwo','ill','fortflag']:setv(v,0)
jump('turnstart');lab('overspent');p('YOU OVERSPENT--YOU ONLY HAD $700. BUY AGAIN.\n');jump('buy')
lab('turnstart');ge('miles',2040,'win');ge('turn',19,'winter');eq('doctor',0,'nodoc');lt('cash',20,'nodoctor');sub('cash',20);p("DOCTOR'S BILL IS $20.\n");setv('doctor',0);lab('nodoc');p('\n');e('LDX turn','LDA dateslo,X','PHA','LDA dateshi,X','TAX','PLA','JSR print');lt('food',13,'warnfood');jump('stock');lab('warnfood');p("YOU'D BETTER HUNT OR BUY FOOD SOON!\n");lab('stock');saynum('TOTAL MILEAGE IS ','miles');showstock();eq('fortflag',0,'nofort');ask('choice','DO YOU WANT TO (1) STOP AT THE NEXT FORT, (2) HUNT,\nOR (3) CONTINUE? ',1,3);eq('choice',1,'fort');eq('choice',2,'hunt');jump('eat');lab('nofort');ask('choice','DO YOU WANT TO (1) HUNT, OR (2) CONTINUE? ',1,2);eq('choice',1,'hunt');jump('eat')
lab('fort');p('ENTER WHAT YOU WISH TO SPEND ON THE FOLLOWING:\n');
for v,s in [('food','FOOD'),('bullets','AMMUNITION'),('clothes','CLOTHING'),('misc','MISCELLANEOUS SUPPLIES')]:
 ask('purchase',s+'? ',0,700)
 if v=='bullets':
  bad=new();done=new();lt('cash','purchase',bad);sub('cash','purchase');setv('tmp',0);e('LDX #50');l=new();lab(l);add('tmp','purchase');e('DEX','BNE '+l);e('JSR two_thirds');add(v,'tmp');jump(done);lab(bad);p('NOT ENOUGH CASH--NO PURCHASE.\n');lab(done)
 else:spend(v)
setv('delay',45);jump('eatcommon')
lab('hunt');lt('bullets',40,'noammo');e('JSR shoot');setv('delay',45);ge('shot',2,'huntnormal');rand('tmp',6);add('food',52);add('food','tmp');loss('bullets',10,4);p('RIGHT BETWEEN THE EYES--YOU GOT A BIG ONE!\nFULL BELLIES TONIGHT!\n');jump('eatcommon');lab('huntnormal');rand('tmp',100);setv('chance',0);e('LDX shot');lab('huntchance');add('chance',13);e('DEX','BNE huntchance');lt('tmp','chance','miss');setv('tmp',48);sub('tmp','shot');sub('tmp','shot');add('food','tmp');sub('bullets',10);sub('bullets','shot');sub('bullets','shot');p('NICE SHOT--GOOD EATING TONIGHT!\n');jump('eatcommon');lab('miss');p('YOU MISSED--YOUR DINNER GOT AWAY.\n');jump('eatcommon');lab('noammo');p('YOU NEED MORE BULLETS TO GO HUNTING.\n');jump('turnstart')
lab('eat');setv('delay',0);lab('eatcommon');lt('food',13,'starve');lab('ration');ask('ration','DO YOU WANT TO EAT (1) POORLY (2) MODERATELY\nOR (3) WELL? ',1,3);setv('tmp',8);e('LDX ration');lab('rationloop');add('tmp',5);e('DEX','BNE rationloop');lt('food','tmp','toomuchfood');sub('food','tmp');jump('travel');lab('toomuchfood');p("YOU CAN'T EAT THAT WELL.\n");jump('ration')
lab('travel');setv('prev','miles');setv('tmp','ox');e('JSR div5');add('miles',156);add('miles','tmp');rand('tmp',10);add('miles','tmp');sub('miles','delay');
# riders probability table approximation of formula based on mileage
setv('tmp','miles');e('LDX #0');lab('riderband');lt('tmp',100,'riderprob');sub('tmp',100);e('INX','CPX #20','BCC riderband');lab('riderprob');e('LDA riderchances,X','STA chance','LDA #0','STA chance+1');rand('tmp',100);ge('tmp','chance','events');rand('friendly',10);p('RIDERS AHEAD. THEY ');lt('friendly',8,'hostileprint');p("DON'T ");lab('hostileprint');p('LOOK HOSTILE.\n');ask('tactic','TACTICS: (1) RUN (2) ATTACK (3) CONTINUE (4) CIRCLE WAGONS\n? ',1,4);rand('tmp',10);ge('tmp',2,'ridertruth');setv('tmp',9);sub('tmp','friendly');setv('friendly','tmp');lab('ridertruth');ge('friendly',8,'friend');eq('tactic',1,'run');eq('tactic',3,'rideon');e('JSR shoot');setv('tmp',80);e('LDX shot','BEQ riderammo');lab('riderammoloop');add('tmp',40);e('DEX','BNE riderammoloop');lab('riderammo');lt('bullets','tmp','massacre');sub('bullets','tmp');lt('shot',2,'goodrider');ge('shot',5,'riderdone');setv('doctor',1);p('YOU WERE INJURED. YOU NEED A DOCTOR.\n');jump('riderdone');lab('goodrider');p('NICE SHOOTING--YOU DROVE THEM OFF.\n');jump('riderdone');lab('run');add('miles',20);loss('misc',15);loss('bullets',150);loss('ox',40);jump('riderdone');lab('rideon');rand('tmp',10);ge('tmp',8,'events');loss('bullets',150);loss('misc',15);lab('riderdone');p('RIDERS WERE HOSTILE--CHECK FOR LOSSES.\n');jump('events');lab('friend');eq('tactic',1,'friendrun');eq('tactic',2,'friendattack');eq('tactic',4,'friendcircle');jump('events');lab('friendrun');add('miles',15);loss('ox',10);jump('frienddone');lab('friendattack');loss('miles',5);loss('bullets',100);jump('frienddone');lab('friendcircle');loss('miles',20);lab('frienddone');p('RIDERS WERE FRIENDLY--CHECK FOR LOSSES.\n')
# Event selection cumulative probabilities per listing (rounded)
lab('events');rand('event',100)
for i,t in enumerate([6,11,13,15,17,22,32,35,37,42,44,54,64,69,95]):lt('event',t,'event'+str(i))
jump('event15')
ev=[('WAGON BREAKS DOWN--TIME AND SUPPLIES LOST.', [('miles',15,5),('misc',8,0)]),('OX INJURES LEG--SLOWS YOU DOWN.', [('miles',25,0),('ox',20,0)]),('YOUR DAUGHTER BROKE HER ARM. SUPPLIES USED FOR A SLING.', [('miles',5,4),('misc',2,3)]),('OX WANDERS OFF--TIME SPENT LOOKING FOR IT.', [('miles',17,0)]),('YOUR SON GETS LOST--TIME SPENT LOOKING FOR HIM.', [('miles',10,0)]),('UNSAFE WATER--TIME LOST LOOKING FOR A CLEAN SPRING.', [('miles',2,10)]),('HEAVY RAINS--TIME AND SUPPLIES LOST.', [('food',10,0),('bullets',500,0),('misc',15,0),('miles',5,10)]),('BANDITS ATTACK!', []),('FIRE IN YOUR WAGON--FOOD AND SUPPLIES DAMAGED.', [('food',40,0),('bullets',400,0),('misc',3,8),('miles',15,0)]),('LOST YOUR WAY IN HEAVY FOG.', [('miles',10,5)]),('A POISONOUS SNAKE BIT YOU.', [('bullets',10,0)]),('WAGON SWAMPED FORDING A RIVER--FOOD AND CLOTHES LOST.', [('food',30,0),('clothes',20,0),('miles',20,20)]),('WILD ANIMALS ATTACK!', []),('HAIL STORM--SUPPLIES DAMAGED.', [('miles',5,10),('bullets',200,0),('misc',4,3)]),('', []),('HELPFUL INDIGENOUS PEOPLE SHOW YOU WHERE TO FIND FOOD.', [])]
for i,(msg,changes) in enumerate(ev):
 lab('event'+str(i))
 if i==6:ge('miles',950,'cold')
 if msg:p(msg+'\n')
 for v,b,s in changes:loss(v,b,s)
 if i==7:
  e('JSR shoot');setv('tmp',0);e('LDX shot','BEQ banditdone');lab('banditmul');add('tmp',20);e('DEX','BNE banditmul');lab('banditdone');lt('bullets','tmp','banditpoor');sub('bullets','tmp');lt('shot',2,'mountains');jump('banditinjury');lab('banditpoor');setv('bullets',0);setv('tmp','cash');e('JSR div3');setv('cash','tmp');lab('banditinjury');setv('doctor',1);loss('misc',5);loss('ox',20);p('YOU WERE SHOT IN THE LEG.\n')
 if i==10:lt('misc',5,'snake');loss('misc',5)
 if i==12:
  lt('bullets',40,'wolves');e('JSR shoot');setv('tmp',0);e('LDX shot','BEQ wilddone');lab('wildloop');add('tmp',20);e('DEX','BNE wildloop');lab('wilddone');sub('bullets','tmp');ge('shot',3,'wildloss');p('NICE SHOOTING--THEY DID NOT GET MUCH.\n');jump('mountains');lab('wildloss');sub('food','shot');sub('clothes','shot')
 if i==14:
  eq('ration',1,'illness');rand('tmp',100);eq('ration',2,'illmed');lt('tmp',50,'illness');jump('mountains');lab('illmed');lt('tmp',75,'illness')
 if i==15:add('food',14)
 jump('mountains')
lab('cold');p('COLD WEATHER IN THE MOUNTAINS.\n');rand('tmp',4);add('tmp',22);lt('clothes','tmp','illness');jump('mountains')
lab('illness');setv('chance',10);e('LDX ration','DEX','BEQ illchance');lab('illadd');add('chance',35);e('DEX','BNE illadd');lab('illchance');rand('tmp',100);lt('tmp','chance','mild');setv('chance',60);eq('ration',1,'illroll');setv('chance',90);eq('ration',2,'illroll');setv('chance',98);lab('illroll');rand('tmp',100);lt('tmp','chance','badill');p('SERIOUS ILLNESS--STOP FOR MEDICAL ATTENTION.\n');lt('misc',10,'nomed');sub('misc',10);setv('doctor',1);jump('mountains');lab('mild');p('MILD ILLNESS--MEDICINE USED.\n');lt('misc',2,'nomed');loss('misc',2);loss('miles',5);jump('mountains');lab('badill');p('BAD ILLNESS--MEDICINE USED.\n');lt('misc',5,'nomed');loss('misc',5);loss('miles',5);jump('mountains')
lab('mountains');lt('miles',950,'nextturn');setv('tmp','miles');e('LDX #0');lab('mountband');lt('tmp',100,'mountprob');sub('tmp',100);e('INX','CPX #20','BCC mountband');lab('mountprob');e('LDA mountainchances,X','STA chance','LDA #0','STA chance+1');rand('tmp',100);ge('tmp','chance','passes');p('RUGGED MOUNTAINS.\n');rand('tmp',100);lt('tmp',10,'mountlost');rand('tmp',100);lt('tmp',11,'mountdamage');p('THE GOING GETS SLOW.\n');loss('miles',45,50);jump('passes');lab('mountlost');p('YOU GOT LOST--TIME LOST FINDING THE TRAIL.\n');loss('miles',60);jump('passes');lab('mountdamage');p('WAGON DAMAGED--TIME AND SUPPLIES LOST.\n');loss('misc',5);loss('bullets',200);loss('miles',20,30);lab('passes');eq('passone',1,'secondpass');setv('passone',1);rand('tmp',10);lt('tmp',8,'blizzard');p('YOU MADE IT SAFELY THROUGH SOUTH PASS--NO SNOW.\n');jump('nextturn');lab('secondpass');lt('miles',1700,'nextturn');eq('passtwo',1,'nextturn');setv('passtwo',1);rand('tmp',10);ge('tmp',7,'nextturn');lab('blizzard');p('BLIZZARD IN MOUNTAIN PASS--TIME AND SUPPLIES LOST.\n');loss('food',25);loss('misc',10);loss('bullets',300);loss('miles',30,40);lt('clothes',18,'nomed');lab('nextturn');ge('miles','prev','progressok');setv('miles','prev');lab('progressok');e('LDA fortflag','EOR #1','STA fortflag');add('turn',1);jump('turnstart')
for l,msg in [('starve','YOU RAN OUT OF FOOD AND STARVED TO DEATH.'),('winter','YOUR FAMILY DIES IN THE FIRST BLIZZARD OF WINTER.'),('nodoctor',"YOU CAN'T AFFORD A DOCTOR."),('nomed','YOU RAN OUT OF MEDICAL SUPPLIES. YOU DIED OF ILLNESS.'),('snake','YOU DIED OF SNAKEBITE WITHOUT MEDICINE.'),('wolves','THE WOLVES OVERPOWERED YOU. YOU DIED OF INJURIES.'),('massacre','YOU RAN OUT OF BULLETS AND WERE KILLED BY RIDERS.')]:lab(l);p('\n'+msg+'\n');jump('death')
lab('death');p('\nTHERE ARE A FEW FORMALITIES WE MUST GO THROUGH.\nWOULD YOU LIKE A MINISTER? ');e('JSR inputword');p('WOULD YOU LIKE A FANCY FUNERAL? ');e('JSR inputword');p('WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? ');e('JSR inputword','LDA wordbuf','CMP #89','BNE sadie');p('THAT WILL BE $4.50 FOR THE TELEGRAPH CHARGE.\n');jump('condolence');lab('sadie');p('BUT YOUR AUNT SADIE IN ST. LOUIS IS WORRIED ABOUT YOU.\n');lab('condolence');p("WE ARE SORRY YOU DID NOT MAKE IT TO OREGON.\nBETTER LUCK NEXT TIME.\n\nTHE OREGON CITY CHAMBER OF COMMERCE\n");jump('again')
lab('win');e('JSR arrival');p('\nYOU FINALLY ARRIVED AT OREGON CITY AFTER 2040 LONG MILES!\nA REAL PIONEER!\n\n');e('JSR arrivaldate');showstock();p('PRESIDENT JAMES K. POLK SENDS HIS CONGRATULATIONS\nAND WISHES YOU A PROSPEROUS LIFE AT YOUR NEW HOME.\n');lab('again');p('\nPLAY AGAIN (YES/NO)? ');e('JSR inputword','LDA wordbuf','CMP #89','BEQ restart');lab('end');e('JMP $08A0')
# math / timing
lab('two_thirds');setv('quot',0);lab('thirdloop');lt('tmp',3,'thirddone');sub('tmp',3);add('quot',2);jump('thirdloop');lab('thirddone');lt('tmp',2,'thirdfinish');add('quot',1);lab('thirdfinish');setv('tmp','quot');e('RTS');lab('div5');setv('quot',0);lab('divloop');lt('tmp',5,'divdone');sub('tmp',5);add('quot',1);jump('divloop');lab('divdone');setv('tmp','quot');e('RTS')
lab('arrival');setv('distance','miles');sub('distance','prev');setv('left',2040);sub('left','prev');setv('tmp',0);e('LDX #14');lab('arrmul');add('tmp','left');e('DEX','BNE arrmul');setv('days',0);lab('arrdiv');lt('tmp','distance','arrdaydone');sub('tmp','distance');add('days',1);jump('arrdiv');lab('arrdaydone');setv('tmp','turn');sub('tmp',1);e('LDX tmp','BEQ arrdate');lab('arrweek');add('days',14);e('DEX','BNE arrweek');lab('arrdate');setv('unused','miles');sub('unused',2040);setv('tmp',0);setv('rationcost',8);e('LDX ration');lab('arrcost');add('rationcost',5);e('DEX','BNE arrcost');e('LDX rationcost');lab('refundmul');add('tmp','unused');e('DEX','BNE refundmul');lab('refunddiv');lt('tmp','distance','refunddone');sub('tmp','distance');add('food',1);jump('refunddiv');lab('refunddone');setv('miles',2040);e('RTS')
lab('arrivaldate');setv('tmp','days');lab('weekdaymod');lt('tmp',7,'weekdayout');sub('tmp',7);jump('weekdaymod');lab('weekdayout');e('LDX tmp','LDA weekdaylo,X','PHA','LDA weekdayhi,X','TAX','PLA','JSR print');setv('tmp','days');add('tmp',28);e('LDX #2');lab('monthloop');e('LDA monthlength,X','STA divisor2','LDA #0','STA divisor2+1');lt('tmp','divisor2','monthout');sub('tmp','divisor2');e('INX','JMP monthloop');lab('monthout');e('LDA monthlo,X','PHA','LDA monthhi,X','TAX','PLA','JSR print');add('tmp',1);n('tmp');p(' 1847\n\n');e('RTS')
lab('div3');setv('quot',0);lab('div3loop');lt('tmp',3,'div3done');sub('tmp',3);add('quot',1);jump('div3loop');lab('div3done');setv('tmp','quot');e('RTS')
lab('shoot');rand('tmp',4);e('LDX tmp','LDA shootlo,X','PHA','LDA shoothi,X','TAX','PLA','STA expected+1') if False else None
# expected word pointer via tables, prompt before time starts
p('TYPE ');e('LDX tmp','LDA shootlo,X','STA expected','PHA','LDA shoothi,X','STA expected+1','TAX','PLA','JSR print');p(' ? ');e('LDA $13','STA clockstart+1','LDA $14','STA clockstart','JSR inputword','SEC','LDA $14','SBC clockstart','STA elapsed','LDA $13','SBC clockstart+1','STA elapsed+1','LDX #0','LDY #0');lab('matchword');e('LDA expected','STA @PTR','LDA expected+1','STA @PTR+1','LDA (PTR),Y','CMP wordbuf,Y','BNE wrongword','CMP #0','BEQ timed','INY','JMP matchword');lab('wrongword');setv('shot',9);e('RTS');lab('timed');setv('shot',0);e('LDA #60','STA tickspersec','LDA $D014','AND #14','BNE timecalc','LDA #50','STA tickspersec');lab('timecalc');e('LDA elapsed+1','BNE subtractsec','LDA elapsed','CMP tickspersec','BCC timeskill');lab('subtractsec');e('SEC','LDA elapsed','SBC tickspersec','STA elapsed','LDA elapsed+1','SBC #0','STA elapsed+1','INC shot','LDA shot','CMP #14','BCC timecalc');lab('timeskill');setv('tmp','skill');sub('tmp',1);sub('shot','tmp');e('RTS')
# tables
lab('mountainchances');e('.byte '+','.join(str(round(10*(9-((i-15)**2+72)/((i-15)**2+12)))) for i in range(21)))
lab('monthlength');e('.byte 31,28,31,30,31,30,31,31,30,31,30,31')
import calendar
for l,items in [('weekday',[x.upper()+' ' for x in calendar.day_name]),('month',[x.upper()+' ' for x in list(calendar.month_name)[1:]])]:
 arr=[]
 for item in items:
  strings.setdefault(item,'s'+str(len(strings)));arr.append(strings[item])
 lab(l+'lo');e('.byte '+','.join('<'+x for x in arr));lab(l+'hi');e('.byte '+','.join('>'+x for x in arr))
lab('riderchances');e('.byte '+','.join(str(round(10*((i-4)**2+72)/((i-4)**2+12)-1)) for i in range(21)))
import datetime
for j in range(19):pstr=(datetime.date(1847,3,29)+datetime.timedelta(days=14*j)).strftime('%A %B %d %Y').upper()+'\n';strings.setdefault(pstr,'s'+str(len(strings)))
dates=[strings[(datetime.date(1847,3,29)+datetime.timedelta(days=14*j)).strftime('%A %B %d %Y').upper()+'\n'] for j in range(19)]
words=[]
for w in ['BANG','BLAM','POW','WHAM']:strings.setdefault(w,'s'+str(len(strings)));words.append(strings[w])
for l,arr in [('dates',dates),('shoot',words)]:lab(l+'lo');e('.byte '+','.join('<'+x for x in arr));lab(l+'hi');e('.byte '+','.join('>'+x for x in arr))
for v in sorted(vars):lab(v);e('.word 0')
for s,l in strings.items():lab(l);e('.text '+repr(s))
Path('game.inc').write_text('\n'.join(a)+'\n')
