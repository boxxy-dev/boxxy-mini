# Opens, uses, drags and closes tabs, and takes a picture after each step: tabs.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    shot(p); print(name,win(),flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
wake()
def start(): return subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home))
app=start(); time.sleep(3)
v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
_,x,y,w,h,*_=v[0]
# The first key only wakes the simulated keyboard.
key(SHIFT); click(x+w/2,y+h/2); typed('mkdir -p one two; cd one\n'); look('1-typed')
key(ord('t'),CTRL,SHIFT); time.sleep(.7); typed('pwd; cd ../two; sleep 6\n'); look('2-second-tab')
key(ord('t'),CTRL,SHIFT); time.sleep(.7); typed('echo third\n'); look('3-third-tab')
time.sleep(6.5); look('4-bell')
to(x+180,y+22,5); btn(True); to(x+520,y+22,12); look('5-dragging'); btn(False); time.sleep(.6); look('6-dropped')
typed('echo focus\n'); look('7-focus-kept')
to(x+180,y+22,5); button(0x111,True); button(0x111,False); time.sleep(.4); look('8-menu')
click(x+211,y+138); typed('named\n'); look('9-renamed')
click(x+30,y+22); time.sleep(.6); look('10-sidebar')
typed('exit\n'); time.sleep(1); look('11-ended'); typed('echo next\n'); look('12-next-has-keys')
a=cpu(); time.sleep(3); print('ticks at rest',cpu()-a,flush=True)
for i in range(6): key(0x3d,CTRL)
time.sleep(.5); look('13-larger')
to(x+w-160,y+22,4); btn(True); to(x+w-120,y+62,6); btn(False); time.sleep(.5); look('14-moved')
for i in range(2): btn(True); btn(False)
time.sleep(1.5); look('15-maximized')
key(ord('w'),CTRL,SHIFT); key(ord('w'),CTRL,SHIFT); time.sleep(2); print('exit code',app.poll(),flush=True)
print(open(home+'/.config/boxxy-mini-dev/state.json').read(),open(home+'/.config/boxxy-mini-dev/settings.json').read(),flush=True)
app=start(); time.sleep(3); look('16-again')
app.terminate(); time.sleep(1)
