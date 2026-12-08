from test import CPU,L
from video_test import check
import hashlib
c=CPU();c.run();hashes=[hashlib.sha256(check(c)).hexdigest()]
c.press('\rY\r')
for i in range(3):
 hashes.append(hashlib.sha256(check(c)).hexdigest());c.press('\r')
hashes.append(hashlib.sha256(b''.join(bytes(c.mem[L['glyph'+str(i)]:L['glyph'+str(i)]+8]) for i in range(64))).hexdigest())
print('PRESENTATION',*hashes)
