# Opens the tab overview, searches, picks and closes tabs in it, uses Vi mode, and films
# the flight: overview.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    shot(p); print(name,flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def rest(what): time.sleep(1); a=cpu(); time.sleep(3); print('ticks at rest',what,cpu()-a,flush=True)
wake()
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
_,x,y,w,h,*_=v[0]
key(SHIFT); click(x+w/2,y+h/2); typed('mkdir -p red green blue; cd red; ls -la /usr\n')
for d in 'green','blue': key(ord('t'),CTRL,SHIFT); time.sleep(.7); typed(f'cd ../{d}; echo {d}\n')
key(ord('g'),CTRL,SHIFT)
for i in range(6): look(f'1-opens-{i}')
time.sleep(.6); look('2-open'); rest('in the overview')
typed('gre'); time.sleep(.4); look('3-search'); key(ENTER)
for i in range(6): look(f'4-chosen-{i}')
time.sleep(.6); typed('echo has keys\n'); look('5-chosen')
key(ord('g'),CTRL,SHIFT); time.sleep(.8); key(0xff51); key(ENTER); time.sleep(.8); look('6-arrow')
key(ord('g'),CTRL,SHIFT); time.sleep(.8); key(ESC); time.sleep(.8); typed('echo escaped\n'); look('7-escaped')
key(0x20,CTRL,SHIFT); time.sleep(.3); look('8-vi'); typed('kkvll'); look('9-vi-marked'); key(ESC); key(ESC); time.sleep(.3); look('10-vi-left')
rest('in the terminal')
app.terminate(); time.sleep(1)
