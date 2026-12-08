from pathlib import Path
from reportlab.pdfgen import canvas
from reportlab.lib.pagesizes import letter
from reportlab.lib.colors import HexColor, white
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import Paragraph
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.utils import ImageReader
from PIL import Image
R=Path(__file__).resolve().parent
OUT=R.parent/'Oregon_Trail_A8_v100_Player_Manual.pdf'
for n,f in [('Body','DejaVuSans.ttf'),('Bold','DejaVuSans-Bold.ttf'),('Display','DejaVuSerif-Bold.ttf'),('Mono','DejaVuSansMono.ttf')]:pdfmetrics.registerFont(TTFont(n,'/usr/share/fonts/truetype/dejavu/'+f))
pdfmetrics.registerFontFamily('Body',normal='Body',bold='Bold',italic='Body',boldItalic='Bold')
W,H=letter; c=canvas.Canvas(str(OUT),pagesize=letter); c.setTitle('The Oregon Trail A8 — Player Manual v1.0'); c.setAuthor('The Oregon Trail A8 adaptation project')
ink='#302820'; brown='#77492B'; cream='#FAF5E9'; muted='#6A6155'; green='#315846'; rule='#D8C9B3'; y=0; page=0
styles={k:ParagraphStyle(k,fontName='Body',fontSize=sz,leading=ld,textColor=HexColor(col),spaceAfter=0) for k,sz,ld,col in [('body',10.5,15,ink),('small',9,13,muted),('table',10,14,ink),('white',10.5,15,'#F5EAD6')]}
def para(t,kind='body',x=54,w=504,gap=10):
 global y
 p=Paragraph(t,styles[kind]); _,h=p.wrap(w,600); assert y-h>43,(page,t,y,h);p.drawOn(c,x,y-h);y-=h+gap

def start(k,title,sub=None):
 global y,page
 page+=1;c.setFillColor(HexColor(cream));c.rect(0,0,W,H,fill=1,stroke=0);c.setFillColor(HexColor(green));c.rect(0,H-10,W,10,fill=1,stroke=0)
 c.setFont('Bold',9);c.setFillColor(HexColor(brown));c.drawString(54,750,k.upper());c.setFont('Display',26);c.setFillColor(HexColor(ink));c.drawString(54,711,title);y=687
 if sub:para(sub,'small',gap=18)

def end():
 c.setStrokeColor(HexColor(rule));c.line(54,45,558,45);c.setFont('Body',8);c.setFillColor(HexColor(muted));c.drawString(54,29,'THE OREGON TRAIL A8  /  PLAYER MANUAL  /  v1.0');c.drawRightString(558,29,str(page));c.showPage()
def h(t):
 global y
 c.setFont('Bold',12);c.setFillColor(HexColor(green));c.drawString(54,y-13,t);y-=24

def rows(items,left=155):
 global y
 for i,(a,b) in enumerate(items):
  p=Paragraph(b,styles['table']);_,hh=p.wrap(504-left-18,600);height=max(hh,14)+14;assert y-height>48,(page,a,y,height)
  if i%2==0:c.setFillColor(HexColor('#F0E7D6'));c.rect(54,y-height,504,height,stroke=0,fill=1)
  c.setFont('Bold',10);c.setFillColor(HexColor(ink));c.drawString(62,y-15,a);p.drawOn(c,54+left,y-7-hh);y-=height
 y-=12

def art(path,cap,w=504,maxh=245):
 global y
 im=Image.open(path);ww,hh=im.size;scale=min(w/ww,maxh/hh);ww*=scale;hh*=scale;assert y-hh>75
 c.drawImage(ImageReader(im),54+(504-ww)/2,y-hh,ww,hh,mask='auto');y-=hh+8;para(cap,'small',gap=13)
def call(t):
 global y
 p=Paragraph(t,styles['body']);_,hh=p.wrap(480,600);c.setFillColor(HexColor('#E6EDDF'));c.roundRect(54,y-hh-20,504,hh+20,5,stroke=0,fill=1);p.drawOn(c,66,y-hh-10);y-=hh+30
# 1 Cover
page=1;c.setFillColor(HexColor('#221E18'));c.rect(0,0,W,H,fill=1,stroke=0);c.setFillColor(HexColor('#C9A76C'));c.rect(54,735,504,3,fill=1,stroke=0);c.setFont('Bold',11);c.drawString(54,711,'ATARI 8-BIT  /  CARTRIDGE EDITION  /  VERSION 1.0');c.setFillColor(HexColor('#FFF0D1'));c.setFont('Display',36);c.drawString(54,645,'The Oregon Trail');c.setFont('Body',18);c.drawString(56,610,'Player manual');c.drawImage(str(R/'victory_preview.png'),54,321,504,252);c.setFillColor(HexColor('#C9A76C'));c.setFont('Bold',10);c.drawString(54,300,'WILLAMETTE VALLEY  •  NATIVE GAME ART PREVIEW');y=275
para('Two journeys west. One cartridge. Revisit the text-based 1978 mainframe game, or lead a wagon party in a recreation of the 1985 graphical edition. Explore the history of the game in a seven-chapter article.','white',gap=18)
para('December 2026  |  1 MiB MaxFlash  |  64K Atari XL/XE target','white');c.setStrokeColor(HexColor('#C9A76C'));c.line(54,66,558,66);c.setFont('Body',9);c.drawString(54,47,'Independent Atari adaptation • Not an official MECC product');c.showPage()
# 2 Setup
start('01 / Getting started','Choose your cartridge','No disk drive or separate save disk is needed for this release.')
rows([('Original MaxFlash','Oregon_Trail_A8_v100.car — CAR type 42.'),('New MaxFlash','Oregon_Trail_A8_v100_MaxFlash_New.car — CAR type 75.'),('Target computer','Atari XL/XE with at least 64 KB RAM; disable BASIC. Keyboard required, joystick in port 1 recommended.'),('Video','NTSC and PAL timing paths are included; actual hardware timing and flash compatibility remain to be verified.')])
h('Altirra');para('Configure an XL/XE with 64K or more and BASIC disabled. Attach the appropriate CAR image as a cartridge (not as a disk), then cold boot. The CAR header identifies its cartridge type. Use a writable copy if you want to keep scores.')
h('Physical Atari');para('Use a compatible reprogrammable 1 MiB MaxFlash cartridge and the programming tools for your exact hardware revision. Follow the cartridge maker’s instructions for accepting or converting CAR images. Keep a backup of the existing flash contents; do not program a valuable cartridge without a verified recovery copy.')
h('Choose a mode');rows([('1','1985 Graphical Edition'),('2','1978 Mainframe Edition'),('3','A History of the Video Game')])
call('Start with the graphical edition if you want illustrations, named party members and joystick hunting. Choose the mainframe edition for a keyboard-only, turn-based experience.')
end()
# 3 graph
start('02 / Graphical edition','Outfit your wagon','Independence, Missouri • 1848 • A party of five pioneers')
rows([('Banker','$1,600 starting cash; score ×1.'),('Carpenter','$800 starting cash; score ×2.'),('Farmer','$400 starting cash; score ×3.')])
para('Enter a name for each party member (up to eight letters); RETURN keeps the default. Choose a departure month from March through July. April or May is a sensible starting choice: departing too early risks poor grass, and too late risks mountain winter.')
h('Matt’s General Store');para('Purchase oxen in yokes of two, food by the pound, clothing sets, ammunition in boxes of 20, and spare wheels, axles and tongues. The store shows quantities, unit prices and running bill. Choose 6 to pay and leave; confirm the bill. You need oxen to travel.')
call('Matt recommends three yokes of oxen, at least 200 pounds of food per person and two sets of clothes per person. Adjust the order to your budget; keep some cash for later forts.')
h('On the trail');para('Travel automatically advances when you continue. SPACE resumes or acknowledges a travel message. RETURN pauses to size up the situation. Watch the date, health, weather, food and miles to the next landmark.')
art(R/'walla_preview.png','Fort Walla Walla — an optional supply stop on the later route. Native artwork preview.',maxh=176)
end()
# 4 graph controls
start('03 / Graphical edition','Manage the journey','Use the numbered trail menu to control your party.')
rows([('1 / Continue','Resume travel. SPACE continues from travel messages; RETURN pauses.'),('2 / Supplies','Review party health, food, oxen, clothing, ammunition, wagon parts and cash.'),('3 / Map','Review the route and current location.'),('4 / Pace','Steady, strenuous or grueling. Faster travel increases risk. Option 5 toggles music.'),('5 / Rations','Bare bones (1 lb), meager (2 lb) or filling (3 lb) per person per day.'),('6 / Rest','Recover health at the cost of time and food.'),('7 / Trade','Read the offered item first, then the requested payment. Y accepts, N declines.'),('8 / Context','Hunt for food between landmarks; look around at a landmark.'),('9 / Buy','Buy supplies when available at a trading post or fort.'),('0 / Talk','Talk to people at landmarks.'),('Q / Abandon','Leave the current journey after confirmation.')])
h('Barter example');call('A fellow traveller offers<br/><b>1 ox for 3 outfits...</b><br/>Y/N<br/><br/>Accepting gives you one ox and costs three outfits. The offer is always phrased from the traveller’s point of view.')
para('If illness, bad weather or a wagon breakdown interrupts travel, read the message and decide whether to rest, repair or replenish supplies.','small')
end()
# 5 crossings
start('04 / Graphical edition','Rivers and the final fork','Water, weather and mountain passes can make or break a journey.')
h('Crossing rivers');para('Check the displayed width and depth before deciding. Ford a shallow river, caulk the wagon and float, or use a ferry or guide when available. Waiting one day lets conditions change, but costs time and food. Ferry service may charge $5 and require a wait; a guide may request two clothing sets. An overturn can cost supplies and health.')
h('Hunting for food');para('Between landmarks choose Hunt, then SPACE. Move with joystick 1; hold FIRE to aim and release to move. SPACE also fires. ESC ends the hunt. Each shot costs one bullet, and a hunt costs one day. Trees and other obstacles block shots.')
rows([('Rabbit / deer','20 lb / 60 lb'),('Bison or bear','200 lb gross meat'),('Carry limit','100 lb per hunt; no more than the remaining wagon food capacity (2,000 lb total).')])
h('Blue Mountains and The Dalles');para('At the Blue Mountains choose the direct route or the Fort Walla Walla detour, which adds 50 miles but offers supplies. At The Dalles, raft the Columbia River or take the Barlow Toll Road. The toll is $5 plus $0.50 per ox; the road adds 100 miles of travel.')
h('Rafting');para('Use arrow keys or joystick 1. LEFT/RIGHT steer across the river; UP drifts back and slows down, DOWN drifts ahead and speeds up. Avoid rocks and riverbanks. After the third sign, steer toward the winding path on the right bank. Crashes can cost supplies and lives.')
end()
# 6 mainframe
start('05 / Mainframe edition','A terminal journey','1847 • 2,040 miles • Five family members')
art(R/'manual_mainframe_title.png','Mainframe title screen rendered from the final cartridge bitmap (amber palette approximation).',maxh=225)
para('Press RETURN to begin. Answer Y for the three instruction pages (RETURN advances each page) or N to skip. Choose marksmanship 1–5. Type numbers or words followed by RETURN; ESC returns to the cartridge menu.')
h('Initial purchases');para('You have $700 after buying a $200 wagon. Spend $200–$300 on oxen and allocate the balance to food, ammunition, clothing and miscellaneous supplies. Ammunition costs $1 per 50 bullets. Keep cash for fort purchases and doctor bills.')
h('Every two weeks');para('Choose hunt, continue, or stop at a fort when offered. Hunting or a fort stop costs 45 miles. Choose poor, moderate or good rations (13, 18 or 23 food units per turn). The ox team affects travel distance; illness, riders and weather can alter the outcome. A doctor costs $20 when required.')
end()
# 7 shooting
start('06 / Mainframe edition','Quick on the draw','Type the word shown on screen and press RETURN as quickly as you can.')
call('TYPE BANG<br/><br/>Other possible words: BLAM, POW, WHAM. Correct spelling matters.')
para('The timer measures the interval from the completed prompt until RETURN, and subtracts the allowance for your chosen shooting ability. A poor shot can waste ammunition, reduce your food yield or cause injury. A wrong word is treated as a nine-second response.')
rows([('1 / Ace marksman','No extra time'),('2 / Good shot','1 second allowance'),('3 / Fair to middling','2 seconds allowance'),('4 / More practice','3 seconds allowance'),('5 / Shaky knees','4 seconds allowance')])
h('Winning and losing');para('Reach Oregon City after 2,040 miles. The ending displays the final date and remaining resources; if the journey fails, answer the funeral questions. Choose whether to play again, or return to the cartridge menu. ESC also exits the Mainframe Edition.')
h('Historical fidelity');para('The 1978 edition follows the January 1, 1978 BASIC listing, with Atari-specific fixed-point arithmetic, nominal PAL/NTSC timing, a 14-second raw response cap, integer purchases and adjusted calendar dates. Some probability curves and fractional values are approximated; it is an adaptation, not an exact CDC simulator. The mainframe mode does not write the graphical high-score table.')
end()
# 8 score
start('07 / Records and history','Your legacy on the trail','Scores and tombstones belong to the graphical edition.')
h('Scoring');rows([('Surviving people','200–500 points each depending on the party health band.'),('Wagon and oxen','50 for arriving with a surviving party and wagon; 4 per ox.'),('Remaining supplies','2 per clothing set or spare part; 1 per 25 lb food and 1 per 50 bullets.'),('Remaining cash','1 per $5.'),('Occupation','Multiply the combined total by 1, 2 or 3 for banker, carpenter or farmer.')])
para('Press H in the graphical occupation menu to view the Oregon Top Ten. Ratings: Greenhorn below 3,000; Adventurer from 3,000 to 5,999; Trail guide at 6,000 and above. The leading three names are engraved at Independence Rock. If everyone dies, choose an epitaph; a later party can encounter the latest saved grave on the matching route.')
h('Saving records');para('The game writes qualifying scores and graves to a reserved flash journal. No disk is required. Read-only adapters, emulator restrictions, flash incompatibility or an exhausted journal can prevent persistence. Avoid resetting during a save. In Altirra, use the emulator’s save-cartridge-image feature to retain modified flash across sessions; reopen the saved copy to verify.')
call('<b>Back up before updating.</b> Fresh v1.0 images have empty journals. Old scores and graves are not automatically imported when you replace or reflash an image.')
end()
# 9 history support
start('08 / Reference','History and credits','Read the story of the software from the cartridge’s third menu option.')
rows([('SPACE / FIRE','Next page'),('BACKSPACE','Previous page'),('SELECT','Return to the chapter menu'),('ESC','Return to the main menu')])
h('Seven chapters');para('Mainframe roots; arrival on the Apple II; the 1985 reinvention; struggles and compromises; the 1990s PC era; place in gaming; sources. The article includes its own historical references.')
h('Historical acknowledgements');para('The original OREGON was created in 1971 by Don Rawitsch, Bill Heinemann and Paul Dillenberger. The January 1, 1978 BASIC version was published in <i>Creative Computing</i>, May/June 1978, pp. 137–139. The 1985 MECC redesign was led by R. Philip Bouchard with John Krenz, Charolyn Kapplinger, Shirley Keran and Bob Granvin. This independent Atari adaptation was developed iteratively with player-directed testing and ChatGPT assistance.')
h('Release notes');para('Version 1.0 changes only the release candidate’s version label. Both editions were played through by the project tester before the final barter wording update. The final build passed modeled CPU entry and mode-switching tests for both CAR types. Physical flash writes and cycle-accurate timing have not been independently verified. The disk edition is a future release.')
para('This is not an official MECC product. Original names, software and artwork may be protected by their respective rights holders. Check permissions before public redistribution. No third-party rights are granted by this release. See the source guide for building and maintenance.','small')
end();c.save();print(OUT)
