from pathlib import Path
# Original dialogue written for the A8 adaptation. Place IDs are not route order.
lines=[
('Independence', ['Buy food and spare parts here. The trading posts farther west charge more.', 'Start in spring. Too early means cold rain; too late means snow in the mountains.', 'Oxen need grass and rest. A team of four or more can pull a loaded wagon.']),
('Kansas River', ['Rain upstream may raise the river even when the sky here is clear.', 'Ford only shallow water. A ferry costs money and may require a wait.', 'Tie your possessions down before crossing. A tipped wagon can lose much of its load.']),
('Big Blue River', ['There is no ferry here. Check the water before choosing how to cross.', 'A wagon sealed for floating can still overturn in a strong current.', 'A day spent waiting is cheaper than losing your supplies to the river.']),
('Fort Kearny', ['Soldiers keep watch here. Many emigrants stop to repair their wagons.', 'The Platte valley stretches westward. Keep to the river when water is scarce.', 'Buy a spare tongue if you have none. A broken one can stop your wagon.']),
('Chimney Rock', ['That stone tower has guided travelers for years. You can see it from far away.', 'The grass is short in places. Give your team time to graze before moving on.', 'Some families write letters here, hoping a returning traveler will carry them east.']),
('Fort Laramie', ['The old trading post is a welcome sight after the plains.', 'The trail ahead climbs into higher country. Do not expect the same daily mileage.', 'Mend your wagon and replenish food while you have the chance.']),
('Independence Rock', ['Names cover the great rock. Some emigrants hope to reach it by July Fourth.', 'The Sweetwater leads west toward the Continental Divide.', 'Cold nights can follow warm days in this country. Keep a blanket close.']),
('South Pass', ['The gap is broad and gentle, but you are high in the mountains now.', 'Green River is the shorter route. Fort Bridger offers a place to buy supplies.', 'Choose the route that fits your provisions. A shortcut is little help if you run out of food.']),
('Fort Bridger', ['Jim Bridger built a trading post in this valley to serve the western trails.', 'The detour brings you to a store, but costs time and food.', 'The trail joins again at Soda Springs. Rest your oxen before leaving.']),
('Green River', ['This river is deep and swift. A ferry may save your wagon.', 'Water from mountain snow can keep the current strong well into summer.', 'If the crossing looks unsafe, wait and see whether the water falls.']),
('Soda Springs', ['Bubbles rise from springs here. The water tastes unlike any back east.', 'The emigrants from the two routes meet again near these springs.', 'The Snake River country lies ahead. Keep your food bag and water keg full.']),
('Fort Hall', ['This trading post stands beside the Snake River. The road west is long.', 'Goods cost more here than at the Missouri River. Buy only what you need.', 'Watch for illness in camp. A few days of rest can be worth the time.']),
('Snake River', ['The current can be dangerous. A local guide knows a better crossing.', 'Clothing is valuable in trade. Keep some sets for the cold nights ahead.', 'A safe crossing is worth more than a day of progress. Study the river carefully.']),
('Fort Boise', ['The fort is near the mouth of the Boise River, where travelers obtain supplies.', 'Dry country lies behind you, but the Blue Mountains still stand ahead.', 'Keep spare parts for the climb. The rough trail can be hard on wheels.']),
('Blue Mountains', ['The grades are steep. Rest a tired team before tackling the descent.', 'Walla Walla is a detour with supplies. The direct trail saves fifty miles.', 'Snow may arrive early in the high country. Keep warm clothing handy.']),
('The Dalles', ['The Columbia rapids are dangerous. A raft must steer clear of rocks.', 'The Barlow Road goes around Mount Hood. You must pay a toll to use it.', 'Oregon is near, but the last stretch is no place to risk an exhausted party.']),
('Willamette Valley', ['The soil in this valley is rich. Many emigrants hope to farm here.', 'Rain falls often in the valley. Prepare shelter before the winter.', 'You have reached Oregon. Take time to rest after the long road.']),
('Fort Walla Walla', ['This post trades with travelers near the meeting of the Walla Walla and Columbia rivers.', 'You can replenish food and repair the wagon before the last stretch west.', 'The Dalles is still one hundred and twenty miles away. Do not leave without provisions.'])]
import textwrap
out=bytearray()
for i,(loc,talks) in enumerate(lines):
 for j,t in enumerate(talks):
  text='A traveler tells you:\n\n'+'\n'.join(textwrap.wrap(t,width=36))+'\n\n'
  b=text.encode('ascii')+b'\0';assert len(b)<=128,(loc,len(b));out.extend(b.ljust(128,b'\0'))
Path('dialogue.bin').write_bytes(out)
