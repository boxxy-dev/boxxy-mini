# Opens several windows and moves tabs between them, and takes a picture after each step: windows.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']
def wins():
    v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
    return v
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    shot(p); print(name,wins(),flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def shells(): return len(subprocess.run(['ps','--ppid',str(app.pid),'-o','pid='],capture_output=True,text=True).stdout.split())
def place(i,x,y): js(f'global.get_window_actors().map(a=>a.meta_window).sort((a,b)=>a.get_stable_sequence()-b.get_stable_sequence())[{i}].move_resize_frame(true,{x},{y},700,480);1'); time.sleep(.6)
wake()
cfg=home+'/.config/boxxy-mini-dev'; os.makedirs(cfg,exist_ok=True)
open(cfg+'/state.json','w').write('{"window_width":700,"window_height":480}')
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
place(0,20,40)
key(SHIFT); click(300,300); typed('echo first; sleep 500 &\n')
key(ord('t'),CTRL,SHIFT); time.sleep(.7); typed('echo second\n'); look('1-two-tabs')
key(ord('n'),CTRL,SHIFT); time.sleep(1.5); place(1,860,480); click(1100,800); typed('echo other window\n'); look('2-second-window')
print('shells',shells(),flush=True)
# The first tab, over the desktop, the other window and its tabs.
to(200,62,5); btn(True); to(260,62,4); to(400,300,8); time.sleep(.4); look('3-torn')
to(1100,800,8); time.sleep(.4); look('4-over-the-other')
to(1010,502,6); time.sleep(.5); look('5-over-its-tabs')
btn(False); time.sleep(1.2); look('6-dropped'); click(1100,800); typed('echo moved\n'); look('7-has-keys')
print('shells',shells(),flush=True)
# Escape gives it back.
to(1010,502,3); btn(True); to(1060,502,4); to(1100,700,6); time.sleep(.3); key(ESC); time.sleep(.6); btn(False); look('8-given-up')
# Over the desktop, it gets its own window.
to(1010,502,3); btn(True); to(1060,502,4); to(1300,200,8); time.sleep(.3); look('9-over-nothing'); btn(False); time.sleep(1.8); look('10-own-window')
print('shells',shells(),flush=True)
# The only tab of a window, onto the first one, whose window closes then.
place(2,860,20); to(1000,42,4); btn(True); to(1060,42,4); to(900,300,5); to(420,62,8); time.sleep(.4); look('11-only-tab'); btn(False); time.sleep(1.2); look('12-window-gone')
print('shells',shells(),flush=True)
a=cpu(); time.sleep(3); print('ticks at rest',cpu()-a,flush=True)
click(1100,800); typed('exit\n'); time.sleep(1.5); look('13-first-stays'); print('shells',shells(),'code',app.poll(),flush=True)
app.terminate(); time.sleep(1)
