# Splits, resizes, moves, searches and closes panes, and takes a picture after each step: splits.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True)
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.3); shot(p); print(name,'exit' if app.poll() is not None else '',flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def right(x,y): to(x,y,5); button(0x111,True); button(0x111,False); time.sleep(.5)
wake()
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
_,x,y,w,h,*_=v[0]; top=y+44; mx,my=x+w/2,top+(h-44)/2
key(SHIFT); click(mx,my); typed('mkdir -p one; cd one; echo first\n')
right(mx,my); look('01-menu')
click(mx+37,my+185); typed('pwd; echo second\n'); look('02-split-right')
right(x+w*.75,my); click(x+w*.75+89,my+185); typed('echo third; seq 200\n'); look('03-split-down')
to(mx,top+100,8); btn(True); to(mx-180,top+140,10); look('04-divider'); btn(False)
for i in range(2): btn(True); btn(False)
look('05-middle-again')
to(x+w*.75,top+120,6); to(x+w*.75,top+12,8); to(x+w*.75,top+10,2); look('06-handle')
btn(True); to(x+w*.25,top+(h-44)*.85,15); look('07-carried'); btn(False); look('08-dropped')
typed('echo still has keys\n'); look('09-keys')
key(ord('t'),CTRL,SHIFT); time.sleep(.8); typed('echo other tab\n'); key(0xff09,CTRL); time.sleep(.4)
to(x+w*.75,top+120,6); to(x+w*.75,top+10,8); btn(True); to(x+520,y+22,15); time.sleep(.8); look('10-over-tab')
to(mx,top+(h-44)*.2,12); look('11-in-other-tab'); btn(False); look('12-moved-to-tab')
typed('seq 300\n'); key(ord('f'),CTRL,SHIFT); time.sleep(.3); typed('17'); look('13-search'); key(ENTER); key(ENTER); look('14-previous')
key(ESC); typed('echo after search\n'); look('15-search-closed')
typed('sleep 500\n'); key(ord('w'),CTRL,SHIFT); time.sleep(.8); look('16-question')
key(ESC); time.sleep(.5); look('17-kept')
a=cpu(); time.sleep(3); print('ticks at rest',cpu()-a,flush=True)
js("global.get_window_actors()[0].meta_window.delete(global.get_current_time());1"); time.sleep(1); look('18-window-question')
click(mx+110,my+55); time.sleep(1.5); look('19-ended')
print('exit code',app.poll(),flush=True)
app.poll() is None and app.terminate(); time.sleep(1)
