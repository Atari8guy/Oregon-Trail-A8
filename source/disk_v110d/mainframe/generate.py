from pathlib import Path
import random
# 1978 listing, pp 137-139, native Atari adaptation. Integer plus 1/15-unit fractional arithmetic.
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
  t=new();e('BCS '+t);setv(v,0)
  if v in ('food','clothes','misc','bullets','miles'):setv(v+'frac',0)
  lab(t)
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
fractional=('food','clothes','misc','bullets','miles')
def fracadd(v, source):
 # source is a 0..14 numerator. Carry into whole units.
 vars.add(v+'frac');vars.add(source);done=new()
 e('CLC','LDA '+v+'frac','ADC '+source,'CMP #15','BCC '+done,'SBC #15','PHA');add(v,1);e('PLA');lab(done);e('STA '+v+'frac')
def fracloss(v, source):
 vars.add(v+'frac');vars.add(source);done=new();zero=new();end=new()
 e('SEC','LDA '+v+'frac','SBC '+source,'BCS '+done,'CLC','ADC #15','PHA');eq(v,0,zero);sub(v,1);e('PLA');jump(done);lab(zero);e('PLA','LDA #0');lab(done);e('STA '+v+'frac')
def fractrunc():
 for v in fractional:setv(v+'frac',0)
def spend(v):
 t=new();done=new();lt('cash','purchase',t);sub('cash','purchase');setv('tmp','purchase');e('JSR two_thirds');add(v,'tmp');fracadd(v,'remainder');jump(done);lab(t);p("YOU DON'T HAVE THAT MUCH--NO PURCHASE.\n");lab(done)
def loss(v,base,spread=0):
 sub(v,base)
 if spread:
  rand('tmp',spread);sub(v,'tmp')
  if v in fractional:rand('remainder',15);fracloss(v,'remainder')
def shotproduct(factor):
 setv('shotfactor',factor);e('JSR shotmultiply')
def shotloss(v,factor,base=0,fail=None):
 shotproduct(factor)
 if base:add('tmp',base)
 if fail:
  lt(v,'tmp',fail);enough=new();cmp(v,'tmp');e('BNE '+enough);lt(v+'frac','remainder',fail);lab(enough)
 sub(v,'tmp');fracloss(v,'remainder')
def showstock():
 p('FOOD        BULLETS     CLOTHING    MISC. SUPP. CASH\n')
 for i,v in enumerate(['food','bullets','clothes','misc','cash']):
  e('LDA #'+str(i*12),'STA column');n(v)
 p('\n\n')
def saynum(s,v,end='\n'):p(s);n(v);p(end)
# start
lab('start');e('CLD','JSR initvideo','JSR initkeys');lab('restart');e('JSR clear');p('        /\\        _  __  ___  _   _  _ _    ___ __   /\\  _ _\n       /**\\      / \\ | ) |_  /   / \\ |\\|     |  | ) /  \\ | |\n      /****\\     | | |<  |   | _ | | | |     |  |<  |--| | |\n     /      \\    \\_/ | \\ |__ \\_/ \\_/ | |     |  | \\ |  | | |__\n    /   /\\   \\      /\\     /\\    /\\     /\\    /\\\n   /   /  \\   \\    /  \\   /  \\  /  \\   /  \\  /  \\\n  /   /    \\   \\  / /\\ \\ / /\\ \\/ /\\ \\_/    \\/    \\\n /   /  /\\  \\   \\/ /  \\ V /  \\  /  \\             \\\n/___/__/__\\__\\________________________\\____________\\\n\n                                           _____________\n                                          /  (  (  )   \\\n BY DON RAWITSCH,                        /   (  (  )    \\\n BILL HEINEMANN AND               (__)  |________________|\n PAUL DILLENBERGER, 1971.          (OO)---/ |             |\n                                  (__)====|_____________|\n VERSION: JANUARY 1, 1978.          || ||     (X)     (X)\n CREATIVE COMPUTING, MAY/JUNE 1978.\n\n              1978 TEXT EDITION - ATARI MAINFRAME\n\n                     PRESS RETURN TO BEGIN');e('JSR waitreturn','JSR clear');p('                       THE OREGON TRAIL\n              1978 TEXT EDITION - ATARI MAINFRAME\n\nESC RETURNS TO THE MENU.\n\n');p('DO YOU NEED INSTRUCTIONS (YES/NO)? ');e('JSR inputword','LDA wordbuf','CMP #78','BEQ choose_skill');e('JSR clear');p("                       INSTRUCTIONS 1/3\n\nTHIS PROGRAM SIMULATES A TRIP OVER THE OREGON TRAIL FROM\nINDEPENDENCE, MISSOURI TO OREGON CITY, OREGON IN 1847.\nYOUR FAMILY OF FIVE WILL COVER THE 2040 MILE OREGON TRAIL\nIN 5-6 MONTHS --- IF YOU MAKE IT ALIVE.\n\nYOU HAD SAVED $900 TO SPEND FOR THE TRIP, AND YOU'VE JUST\n   PAID $200 FOR A WAGON.\nYOU WILL NEED TO SPEND THE REST OF YOUR MONEY ON THE\n   FOLLOWING ITEMS:\n\n     OXEN - YOU CAN SPEND $200-$300 ON YOUR TEAM\n            THE MORE YOU SPEND, THE FASTER YOU'LL GO\n               BECAUSE YOU'LL HAVE BETTER ANIMALS\n\n     FOOD - THE MORE YOU HAVE, THE LESS CHANCE THERE\n               IS OF GETTING SICK\n\n                    PRESS RETURN TO CONTINUE");e('JSR waitreturn');e('JSR clear');p('                       INSTRUCTIONS 2/3\n\n     AMMUNITION - $1 BUYS A BELT OF 50 BULLETS\n            YOU WILL NEED BULLETS FOR ATTACKS BY ANIMALS\n               AND BANDITS, AND FOR HUNTING FOOD\n\n     CLOTHING - THIS IS ESPECIALLY IMPORTANT FOR THE COLD\n               WEATHER YOU WILL ENCOUNTER WHEN CROSSING\n               THE MOUNTAINS\n\n     MISCELLANEOUS SUPPLIES - THIS INCLUDES MEDICINE AND\n               OTHER THINGS YOU WILL NEED FOR SICKNESS\n               AND EMERGENCY REPAIRS\n\n                    PRESS RETURN TO CONTINUE');e('JSR waitreturn');e('JSR clear');p('                       INSTRUCTIONS 3/3\n\nYOU CAN SPEND ALL YOUR MONEY BEFORE YOU START YOUR TRIP -\nOR YOU CAN SAVE SOME OF YOUR CASH TO SPEND AT FORTS ALONG\nTHE WAY WHEN YOU RUN LOW. HOWEVER, ITEMS COST MORE AT\nTHE FORTS. YOU CAN ALSO GO HUNTING ALONG THE WAY TO GET\nMORE FOOD.\nWHENEVER YOU HAVE TO USE YOUR TRUSTY RIFLE ALONG THE WAY,\nYOU WILL BE TOLD TO TYPE IN A WORD (ONE THAT SOUNDS LIKE A\nGUN SHOT). THE FASTER YOU TYPE IN THAT WORD AND HIT THE\n"RETURN" KEY, THE BETTER LUCK YOU\'LL HAVE WITH YOUR GUN.\n\nAT EACH TURN, ALL ITEMS ARE SHOWN IN DOLLAR AMOUNTS\nEXCEPT BULLETS.\nWHEN ASKED TO ENTER MONEY AMOUNTS, DON\'T USE A "$".\n\nGOOD LUCK!!!\n\n                    PRESS RETURN TO BEGIN');e('JSR waitreturn');e('JSR clear');lab('choose_skill');ask('skill','\nHOW GOOD A SHOT ARE YOU WITH YOUR RIFLE?\n1. ACE MARKSMAN  2. GOOD SHOT  3. FAIR TO MIDDLIN\n4. NEED MORE PRACTICE  5. SHAKY KNEES\nTHE BETTER YOU CLAIM YOU ARE, THE FASTER YOU\'LL HAVE TO BE.\n? ',1,5)
lab('buy');setv('cash',700)
for v,s,lo,hi in [('ox','YOUR OXEN TEAM',200,300),('food','FOOD',0,700),('bullets','AMMUNITION',0,700),('clothes','CLOTHING',0,700),('misc','MISCELLANEOUS SUPPLIES',0,700)]:
 ask(v,'HOW MUCH DO YOU WANT TO SPEND ON '+s+'? ',lo,hi);lt('cash',v,'overspent');sub('cash',v)
setv('tmp','bullets');setv('bullets',0);e('LDX #50');lab('ammo_mul');add('bullets','tmp');e('DEX','BNE ammo_mul');saynum('AFTER ALL YOUR PURCHASES, YOU NOW HAVE ', 'cash',' DOLLARS LEFT.\n');
for v in ['miles','turn','doctor','passone','passtwo','ill','fortflag','injury','blizzardflag','passdisplay']:setv(v,0)
fractrunc()
jump('turnstart');lab('overspent');p('YOU OVERSPENT--YOU ONLY HAD $700 TO SPEND. BUY AGAIN.\n');jump('buy')
lab('turnstart');ge('miles',2040,'win');ge('turn',20,'winter');fractrunc();eq('doctor',0,'nodoc');lt('cash',20,'nodoctor');sub('cash',20);p("DOCTOR'S BILL IS $20.\n");setv('doctor',0);setv('injury',0);lab('nodoc');p('\n');e('LDX turn','LDA dateslo,X','PHA','LDA dateshi,X','TAX','PLA','JSR print');lt('food',13,'warnfood');jump('stock');lab('warnfood');p("YOU'D BETTER DO SOME HUNTING OR BUY FOOD AND SOON!!!!\n");lab('stock');eq('passdisplay',0,'actualmiles');p('TOTAL MILEAGE IS 950\n');setv('passdisplay',0);jump('stocks');lab('actualmiles');saynum('TOTAL MILEAGE IS ','miles');lab('stocks');showstock();eq('fortflag',0,'nofort');lab('fortchoice');ask('choice','DO YOU WANT TO (1) STOP AT THE NEXT FORT, (2) HUNT,\nOR (3) CONTINUE? ',1,3);eq('choice',1,'fort');eq('choice',2,'hunt');jump('eat');lab('nofort');ask('choice','DO YOU WANT TO (1) HUNT, OR (2) CONTINUE? ',1,2);eq('choice',1,'hunt');jump('eat')
lab('fort');p('ENTER WHAT YOU WISH TO SPEND ON THE FOLLOWING:\n');
for v,s in [('food','FOOD'),('bullets','AMMUNITION'),('clothes','CLOTHING'),('misc','MISCELLANEOUS SUPPLIES')]:
 ask('purchase',s+'? ',0,700)
 if v=='bullets':
  bad=new();done=new();lt('cash','purchase',bad);sub('cash','purchase');setv('tmp',0);e('LDX #50');l=new();lab(l);add('tmp','purchase');e('DEX','BNE '+l);e('JSR two_thirds');add(v,'tmp');jump(done);lab(bad);p('YOU DO NOT HAVE THAT MUCH--NO PURCHASE.\n');lab(done)
 else:spend(v)
setv('delay',45);jump('eatcommon')
lab('hunt');lt('bullets',40,'noammo');e('JSR shoot');setv('delay',45);ge('shot',2,'huntnormal');rand('tmp',6);add('food',52);add('food','tmp');rand('remainder',15);fracadd('food','remainder');loss('bullets',10,4);p('RIGHT BETWEEN THE EYES---YOU GOT A BIG ONE!!!!\nFULL BELLIES TONIGHT!\n');jump('eatcommon');lab('huntnormal');shotproduct(13);setv('chance','tmp');rand('tmp',100);lt('tmp','chance','miss');probok=new();cmp('tmp','chance');e('BNE '+probok);rand('tmp',15);lt('tmp','remainder','miss');lab(probok);shotproduct(2);setv('gain',48);sub('gain','tmp');add('food','gain');fracloss('food','remainder');shotloss('bullets',3,10);p('NICE SHOT--RIGHT ON TARGET--GOOD EATIN\' TONIGHT!!\n');jump('eatcommon');lab('miss');p('YOU MISSED---AND YOUR DINNER GOT AWAY.....\n');jump('eatcommon');lab('noammo');p('TOUGH---YOU NEED MORE BULLETS TO GO HUNTING.\n');eq('fortflag',0,'nofort');jump('fortchoice')
lab('eat');setv('delay',0);lab('eatcommon');lt('food',13,'starve');lab('ration');ask('ration','DO YOU WANT TO EAT (1) POORLY (2) MODERATELY\nOR (3) WELL? ',1,3);setv('tmp',8);e('LDX ration');lab('rationloop');add('tmp',5);e('DEX','BNE rationloop');lt('food','tmp','toomuchfood');sub('food','tmp');jump('travel');lab('toomuchfood');p("YOU CAN'T EAT THAT WELL.\n");jump('ration')
lab('travel');setv('blizzardflag',0);setv('prev','miles');setv('tmp','ox');e('JSR div5');add('miles',156);add('miles','tmp');fracadd('miles','remainder');rand('tmp',10);add('miles','tmp');rand('remainder',15);fracadd('miles','remainder');sub('miles','delay');
# riders probability table approximation of formula based on mileage
setv('tmp','miles');add('tmp',5);e('LDX #0');lab('riderband');lt('tmp',10,'riderprob');sub('tmp',10);e('INX','CPX #250','BCC riderband');lab('riderprob');e('LDA riderchances,X','STA chance','LDA #0','STA chance+1');rand('tmp',200);ge('tmp','chance','events');rand('friendly',10);p('RIDERS AHEAD. THEY ');lt('friendly',8,'hostileprint');setv('friendly',1);p("DON'T ");jump('hostilityshown');lab('hostileprint');setv('friendly',0);lab('hostilityshown');p('LOOK HOSTILE.\n');ask('tactic','TACTICS: (1) RUN (2) ATTACK (3) CONTINUE (4) CIRCLE WAGONS\n? ',1,4);rand('tmp',10);ge('tmp',2,'ridertruth');e('LDA friendly','EOR #1','STA friendly');lab('ridertruth');eq('friendly',1,'friend');eq('tactic',1,'run');eq('tactic',3,'rideon');e('JSR shoot');setv('costper',40);eq('tactic',2,'ridercost');loss('miles',25);setv('costper',30);lab('ridercost');shotloss('bullets','costper',80,'massacre');lt('shot',2,'goodrider');lt('shot',5,'slowrider');setv('doctor',1);setv('injury',1);p('LOUSY SHOT---YOU GOT KNIFED\nYOU HAVE TO SEE OL\' DOC BLANCHARD.\n');jump('riderdone');lab('goodrider');p('NICE SHOOTING---YOU DROVE THEM OFF.\n');jump('riderdone');lab('slowrider');p('KINDA SLOW WITH YOUR COLT .45.\n');jump('riderdone');lab('run');add('miles',20);loss('misc',15);lt('bullets',150,'massacre');loss('bullets',150);loss('ox',40);jump('riderdone');lab('rideon');rand('tmp',10);ge('tmp',8,'noattack');lt('bullets',150,'massacre');loss('bullets',150);loss('misc',15);lab('riderdone');p('RIDERS WERE HOSTILE--CHECK FOR LOSSES.\n');jump('events');lab('noattack');p('THEY DID NOT ATTACK.\n');jump('events');lab('friend');eq('tactic',1,'friendrun');eq('tactic',2,'friendattack');eq('tactic',4,'friendcircle');jump('frienddone');lab('friendrun');add('miles',15);loss('ox',10);jump('frienddone');lab('friendattack');loss('miles',5);loss('bullets',100);jump('frienddone');lab('friendcircle');loss('miles',20);lab('frienddone');p('RIDERS WERE FRIENDLY, BUT CHECK FOR POSSIBLE LOSSES.\n')
# Event selection cumulative probabilities per listing (rounded)
lab('events');rand('event',100)
for i,t in enumerate([6,11,13,15,17,22,32,35,37,42,44,54,64,69,95]):lt('event',t,'event'+str(i))
jump('event15')
ev=[('WAGON BREAKS DOWN--LOSE TIME AND SUPPLIES FIXING IT.', [('miles',15,5),('misc',8,0)]),('OX INJURES LEG---SLOWS YOU DOWN REST OF TRIP.', [('miles',25,0),('ox',20,0)]),('BAD LUCK---YOUR DAUGHTER BROKE HER ARM\nYOU HAD TO STOP AND USE SUPPLIES TO MAKE A SLING.', [('miles',5,4),('misc',2,3)]),('OX WANDERS OFF---SPEND TIME LOOKING FOR IT.', [('miles',17,0)]),('YOUR SON GETS LOST---SPEND HALF THE DAY LOOKING FOR HIM.', [('miles',10,0)]),('UNSAFE WATER--LOSE TIME LOOKING FOR CLEAN SPRING.', [('miles',2,10)]),('HEAVY RAINS--TIME AND SUPPLIES LOST.', [('food',10,0),('bullets',500,0),('misc',15,0),('miles',5,10)]),('BANDITS ATTACK!', []),('THERE WAS A FIRE IN YOUR WAGON--FOOD AND SUPPLIES DAMAGED.', [('food',40,0),('bullets',400,0),('misc',3,8),('miles',15,0)]),('LOSE YOUR WAY IN HEAVY FOG---TIME IS LOST.', [('miles',10,5)]),('YOU KILLED A POISONOUS SNAKE AFTER IT BIT YOU.', [('bullets',10,0)]),('WAGON GETS SWAMPED FORDING RIVER--LOSE FOOD AND CLOTHES.', [('food',30,0),('clothes',20,0),('miles',20,20)]),('WILD ANIMALS ATTACK!', []),('HAIL STORM--SUPPLIES DAMAGED.', [('miles',5,10),('bullets',200,0),('misc',4,3)]),('', []),('HELPFUL INDIGENOUS PEOPLE SHOW YOU WHERE TO FIND FOOD.', [])]
for i,(msg,changes) in enumerate(ev):
 lab('event'+str(i))
 if i==6:
  ge('miles',951,'cold');rain=new();lt('miles',950,rain);ge('milesfrac',1,'cold');lab(rain)
 if msg:p(msg+'\n')
 for v,b,s in changes:loss(v,b,s)
 if i==7:
  e('JSR shoot');shotloss('bullets',20,0,'banditpoor');lt('shot',2,'banditgood');jump('banditinjury');lab('banditpoor');p('YOU RAN OUT OF BULLETS---THEY GET LOTS OF CASH.\n');setv('bullets',0);setv('tmp','cash');e('JSR div3');setv('cash','tmp');lab('banditinjury');setv('doctor',1);setv('injury',1);loss('misc',5);loss('ox',20);p('YOU GOT SHOT IN THE LEG AND THEY TOOK ONE OF YOUR OXEN.\nBETTER HAVE A DOC LOOK AT YOUR WOUND.\n')
 if i==7:
  jump('mountains');lab('banditgood');p("QUICKEST DRAW OUTSIDE OF DODGE CITY!!!\nYOU GOT 'EM!\n")
 if i==10:lt('misc',5,'snake');loss('misc',5)
 if i==12:
  e('JSR shoot');lt('bullets',40,'wolves');shotloss('bullets',20);ge('shot',3,'wildslow');p('NICE SHOOTIN\' PARDNER---THEY DIDN\'T GET MUCH.\n');jump('wildloss');lab('wildslow');p('SLOW ON THE DRAW---THEY GOT AT YOUR FOOD AND CLOTHES.\n');lab('wildloss');shotloss('food',8);shotloss('clothes',4)
 if i==14:
  eq('ration',1,'illness');rand('tmp',100);eq('ration',2,'illmed');lt('tmp',50,'illness');jump('mountains');lab('illmed');lt('tmp',75,'illness')
 if i==15:add('food',14)
 jump('mountains')
lab('cold');p('COLD WEATHER---BRRRRRRR!---YOU ');rand('tmp',4);add('tmp',22);rand('remainder',15);lt('clothes','tmp','coldshort');ge('clothes','tmp','coldcompare');lab('coldcompare');e('LDA clothes+1','CMP tmp+1','BNE coldenough','LDA clothes','CMP tmp','BNE coldenough');cmp('remainder','clothesfrac');e('BCC coldenough');lab('coldshort');p("DON'T HAVE ENOUGH CLOTHING TO KEEP YOU WARM.\n");jump('illness');lab('coldenough');p('HAVE ENOUGH CLOTHING TO KEEP YOU WARM.\n');jump('mountains')
lab('illness');setv('chance',10);e('LDX ration','DEX','BEQ illchance');lab('illadd');add('chance',35);e('DEX','BNE illadd');lab('illchance');rand('tmp',100);lt('tmp','chance','mild');setv('chance',120);eq('ration',1,'illroll');setv('chance',180);eq('ration',2,'illroll');setv('chance',195);lab('illroll');rand('tmp',200);lt('tmp','chance','badill');p('SERIOUS ILLNESS---\nYOU MUST STOP FOR MEDICAL ATTENTION.\n');lt('misc',10,'nomed');sub('misc',10);setv('doctor',1);jump('illreturn');lab('mild');p('MILD ILLNESS--MEDICINE USED.\n');lt('misc',2,'nomed');loss('misc',2);loss('miles',5);jump('illreturn');lab('badill');p('BAD ILLNESS--MEDICINE USED.\n');lt('misc',5,'nomed');loss('misc',5);loss('miles',5);lab('illreturn');eq('blizzardflag',1,'passfinish');jump('mountains')
lab('mountains');lt('miles',950,'nextturn');ge('miles',951,'mountenter');eq('milesfrac',0,'nextturn');lab('mountenter');setv('tmp','miles');add('tmp',5);e('LDX #0');lab('mountband');lt('tmp',10,'mountprob');sub('tmp',10);e('INX','CPX #250','BCC mountband');lab('mountprob');e('LDA mountainchances,X','STA chance','LDA #0','STA chance+1');rand('tmp',200);ge('tmp','chance','passes');p('RUGGED MOUNTAINS.\n');rand('tmp',100);lt('tmp',10,'mountlost');rand('tmp',100);lt('tmp',11,'mountdamage');p('THE GOING GETS SLOW.\n');loss('miles',45,50);jump('passes');lab('mountlost');p('YOU GOT LOST---LOSE VALUABLE TIME TRYING TO FIND TRAIL!\n');loss('miles',60);jump('passes');lab('mountdamage');p('WAGON DAMAGED--TIME AND SUPPLIES LOST.\n');loss('misc',5);loss('bullets',200);loss('miles',20,30);lab('passes');eq('passone',1,'secondpass');setv('passone',1);rand('tmp',10);lt('tmp',8,'blizzard');p('YOU MADE IT SAFELY THROUGH SOUTH PASS--NO SNOW.\n');jump('secondpass');lab('secondpass');lt('miles',1700,'passfinish');eq('passtwo',1,'passfinish');setv('passtwo',1);rand('tmp',10);ge('tmp',7,'passfinish');lab('blizzard');setv('blizzardflag',1);p('BLIZZARD IN MOUNTAIN PASS--TIME AND SUPPLIES LOST.\n');loss('food',25);loss('misc',10);loss('bullets',300);loss('miles',30,40);rand('tmp',2);add('tmp',18);rand('remainder',15);lt('clothes','tmp','illness');e('LDA clothes+1','CMP tmp+1','BNE passfinish','LDA clothes','CMP tmp','BNE passfinish');lt('clothesfrac','remainder','illness');lab('passfinish');ge('miles',951,'nextturn');lt('miles',950,'passmarker');ge('milesfrac',1,'nextturn');lab('passmarker');setv('passdisplay',1);lab('nextturn');e('LDA fortflag','EOR #1','STA fortflag');add('turn',1);jump('turnstart')
for l,msg in [('starve','YOU RAN OUT OF FOOD AND STARVED TO DEATH.'),('winter','YOU HAVE BEEN ON THE TRAIL TOO LONG ------\nYOUR FAMILY DIES IN THE FIRST BLIZZARD OF WINTER.'),('snake','YOU DIE OF SNAKEBITE SINCE YOU HAVE NO MEDICINE.'),('wolves','YOU WERE TOO LOW ON BULLETS--\nTHE WOLVES OVERPOWERED YOU.\nYOU DIED OF INJURIES.'),('massacre','YOU RAN OUT OF BULLETS AND GOT MASSACRED BY THE RIDERS.')]:lab(l);p('\n'+msg+'\n');jump('death')
lab('nodoctor');p("YOU CAN'T AFFORD A DOCTOR.\n");setv('cash',0);jump('medicaldeath');lab('nomed');p('YOU RAN OUT OF MEDICAL SUPPLIES.\n');lab('medicaldeath');eq('injury',1,'injurydeath');p('YOU DIED OF PNEUMONIA.\n');jump('death');lab('injurydeath');p('YOU DIED OF INJURIES.\n');jump('death');lab('death');p('\nDUE TO YOUR UNFORTUNATE SITUATION, THERE ARE A FEW\nFORMALITIES WE MUST GO THROUGH.\nWOULD YOU LIKE A MINISTER? ');e('JSR inputword');p('WOULD YOU LIKE A FANCY FUNERAL? ');e('JSR inputword');p('WOULD YOU LIKE US TO INFORM YOUR NEXT OF KIN? ');e('JSR inputword','LDA wordbuf','CMP #89','BNE sadie');p('THAT WILL BE $4.50 FOR THE TELEGRAPH CHARGE.\n');jump('condolence');lab('sadie');p('BUT YOUR AUNT SADIE IN ST. LOUIS IS REALLY WORRIED ABOUT YOU.\n');lab('condolence');p("WE THANK YOU FOR THIS INFORMATION AND WE ARE SORRY YOU\nDIDN'T MAKE IT TO THE GREAT TERRITORY OF OREGON\nBETTER LUCK NEXT TIME.\n\n                         SINCERELY\n\nTHE OREGON CITY CHAMBER OF COMMERCE\n");jump('again')
lab('win');e('JSR arrival');p('\nYOU FINALLY ARRIVED AT OREGON CITY\nAFTER 2040 LONG MILES---HOORAY!!!!!\nA REAL PIONEER!\n\n');e('JSR arrivaldate');showstock();p('PRESIDENT JAMES K. POLK SENDS YOU HIS\nHEARTIEST CONGRATULATIONS\nAND WISHES YOU A PROSPEROUS LIFE AHEAD\nAT YOUR NEW HOME.\n');lab('again');p('\nPLAY AGAIN (YES/NO)? ');e('JSR inputword','LDA wordbuf','CMP #89','BEQ restart');lab('end');e('JMP $08A0')
# math / timing
lab('two_thirds');setv('quot',0);lab('thirdloop');lt('tmp',3,'thirddone');sub('tmp',3);add('quot',2);jump('thirdloop');lab('thirddone');setv('remainder',0);eq('tmp',0,'thirdfinish');setv('remainder',10);lt('tmp',2,'thirdfinish');add('quot',1);setv('remainder',5);lab('thirdfinish');setv('tmp','quot');e('RTS');lab('div5');setv('quot',0);lab('divloop');lt('tmp',5,'divdone');sub('tmp',5);add('quot',1);jump('divloop');lab('divdone');setv('remainder',0);e('LDX tmp','BEQ divfracdone');lab('divfracloop');add('remainder',3);e('DEX','BNE divfracloop');lab('divfracdone');setv('tmp','quot');e('RTS')
lab('arrival');setv('distance','miles');sub('distance','prev');setv('tmp','distance');e('JSR mul15');setv('distance','tmp');add('distance','milesfrac');setv('tmp',2040);sub('tmp','prev');e('JSR mul15');setv('left','tmp');setv('days',0);setv('tmp',0);e('LDX #14');lab('arrmul');add('tmp','left');lab('arrdiv');lt('tmp','distance','arrstep');sub('tmp','distance');add('days',1);jump('arrdiv');lab('arrstep');e('DEX','BNE arrmul');setv('tmp','turn');sub('tmp',1);e('LDX tmp','BEQ arrdate');lab('arrweek');add('days',14);e('DEX','BNE arrweek');lab('arrdate');setv('unused','distance');sub('unused','left');setv('tmp',0);setv('rationcost',8);e('LDX ration');lab('arrcost');add('rationcost',5);e('DEX','BNE arrcost');e('LDX rationcost');lab('refundmul');add('tmp','unused');lab('refunddiv');lt('tmp','distance','refundstep');sub('tmp','distance');add('food',1);jump('refunddiv');lab('refundstep');e('DEX','BNE refundmul');# include fractional food already held at victory
setv('left','tmp');setv('tmp',0);setv('quot',0);e('LDX #15');lab('refundfracloop');add('tmp','left');lt('tmp','distance','refundfracnext');sub('tmp','distance');add('quot',1);lab('refundfracnext');e('DEX','BNE refundfracloop');add('quot','foodfrac');lt('quot',15,'refundend');add('food',1);lab('refundend');setv('miles',2040);e('RTS')
lab('mul15');setv('product',0);e('LDX #15');lab('mul15loop');add('product','tmp');e('DEX','BNE mul15loop');setv('tmp','product');e('RTS')
lab('arrivaldate');setv('tmp','days');lab('weekdaymod');lt('tmp',7,'weekdayout');sub('tmp',7);jump('weekdaymod');lab('weekdayout');e('LDX tmp','LDA weekdaylo,X','PHA','LDA weekdayhi,X','TAX','PLA','JSR print');setv('tmp','days');add('tmp',28);setv('newyear',0);e('LDX #2');lab('monthloop');e('LDA monthlength,X','STA divisor2','LDA #0','STA divisor2+1');lt('tmp','divisor2','monthout');sub('tmp','divisor2');e('INX','CPX #12','BCC monthloop','LDX #0');setv('newyear',1);jump('monthloop');lab('monthout');e('LDA monthlo,X','PHA','LDA monthhi,X','TAX','PLA','JSR print');add('tmp',1);n('tmp');eq('newyear',1,'date1848');p(' 1847\n\n');e('RTS');lab('date1848');p(' 1848\n\n');e('RTS')
lab('div3');setv('quot',0);lab('div3loop');lt('tmp',3,'div3done');sub('tmp',3);add('quot',1);jump('div3loop');lab('div3done');setv('tmp','quot');e('RTS')
lab('shotmultiply');setv('tmp',0);setv('shotrem',0);e('LDX shotfactor','BEQ shotmulfrac');lab('shotmuladd');add('shotrem','shotunits');lab('shotmuldiv');lt('shotrem',300,'shotmulnext');sub('shotrem',300,False);add('tmp',1);jump('shotmuldiv');lab('shotmulnext');e('DEX','BNE shotmuladd');lab('shotmulfrac');setv('remainder',0);lab('shotfracloop');lt('shotrem',20,'shotmulend');sub('shotrem',20,False);add('remainder',1);jump('shotfracloop');lab('shotmulend');e('RTS')
# BASIC 6140-6280. RTCLOK is a 24-bit counter; read start and Return time coherently.
lab('shoot');rand('tmp',4);p('TYPE ');e('LDX tmp','LDA shootlo,X','STA expected','PHA','LDA shoothi,X','STA expected+1','TAX','PLA','JSR print');p(' ? ');e('JSR clockread','LDA clockend','STA clockstart','LDA clockend+1','STA clockstart+1','LDA clockend+2','STA clockstart+2','LDA #1','STA timingactive','JSR inputword','LDY #0');lab('matchword');e('LDA expected','STA @PTR','LDA expected+1','STA @PTR+1','LDA (PTR),Y','CMP wordbuf,Y','BNE wrongword','CMP #0','BEQ timed','INY','JMP matchword');lab('wrongword');setv('shotunits',2700);setv('shot',9);e('RTS');lab('timed');e('SEC','LDA clockend','SBC clockstart','STA elapsed','LDA clockend+1','SBC clockstart+1','STA elapsed+1','LDA clockend+2','SBC clockstart+2','STA elapsed+2');setv('tickcap',840);e('LDX #5','LDA $D014','AND #14','BNE tickrate');setv('tickcap',700);e('LDX #6');lab('tickrate');e('LDA elapsed+2','BNE capticks');lt('elapsed','tickcap','scaleticks');lab('capticks');setv('elapsed','tickcap');lab('scaleticks');setv('shotunits',0);lab('tickmul');add('shotunits','elapsed');e('DEX','BNE tickmul');e('LDX skill','DEX','BEQ shotskilldone');lab('shotskillloop');sub('shotunits',300);e('DEX','BNE shotskillloop');lab('shotskilldone');setv('shot',0);setv('tmp','shotunits');lab('shotceil');eq('tmp',0,'shotend');add('shot',1);sub('tmp',300);jump('shotceil');lab('shotend');e('RTS')
# tables
lab('mountainchances');e('.byte '+','.join(str(round(20*(9-((i/10-15)**2+72)/((i/10-15)**2+12)))) for i in range(251)))
lab('monthlength');e('.byte 31,28,31,30,31,30,31,31,30,31,30,31')
import calendar
for l,items in [('weekday',[x.upper()+' ' for x in calendar.day_name]),('month',[x.upper()+' ' for x in list(calendar.month_name)[1:]])]:
 arr=[]
 for item in items:
  strings.setdefault(item,'s'+str(len(strings)));arr.append(strings[item])
 lab(l+'lo');e('.byte '+','.join('<'+x for x in arr));lab(l+'hi');e('.byte '+','.join('>'+x for x in arr))
lab('riderchances');e('.byte '+','.join(str(round(20*(((i/10-4)**2+72)/((i/10-4)**2+12)-1))) for i in range(251)))
import datetime
for j in range(20):pstr=(datetime.date(1847,3,29)+datetime.timedelta(days=14*j)).strftime('%A %B %d %Y').upper()+'\n';strings.setdefault(pstr,'s'+str(len(strings)))
dates=[strings[(datetime.date(1847,3,29)+datetime.timedelta(days=14*j)).strftime('%A %B %d %Y').upper()+'\n'] for j in range(20)]
words=[]
for w in ['BANG','BLAM','POW','WHAM']:strings.setdefault(w,'s'+str(len(strings)));words.append(strings[w])
for l,arr in [('dates',dates),('shoot',words)]:lab(l+'lo');e('.byte '+','.join('<'+x for x in arr));lab(l+'hi');e('.byte '+','.join('>'+x for x in arr))
for v in sorted(vars):lab(v);e('.word 0')
for s,l in strings.items():lab(l);e('.text '+repr(s))
Path('game.inc').write_text('\n'.join(a)+'\n')
