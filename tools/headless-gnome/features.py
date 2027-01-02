# Uses the command palette, the Colors page and the bookmarks, and takes a picture after each step: features.py PROGRAM FOLDER
import json,glob
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True)
UP,DOWN,TAB,SPACE=0xff52,0xff54,0xff09,0x20
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.4); shot(p); print(name,'exit' if app.poll() is not None else '',flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def saved():
    for p in glob.glob(home+'/.config/*/settings.json'): return json.load(open(p)).get('theme')
wake()
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
_,x,y,w,h,*_=v[0]; mx=x+w/2; my=y+h/2; print(v,flush=True)
key(SHIFT); click(mx,my); typed('ls --color /\n')
key(ord('p'),CTRL,SHIFT); look('01-palette'); typed('colors'); look('02-found'); key(ENTER); look('03-colors')
a=cpu(); t=time.time()
for i in range(20): key(DOWN)
time.sleep(.3); print('20 steps: ticks',cpu()-a,'seconds',round(time.time()-t,2),'saved',saved(),flush=True); look('04-stepped')
s.NotifyKeyboardKeysym(DOWN,True); time.sleep(1.5); print('while held',saved(),flush=True); s.NotifyKeyboardKeysym(DOWN,False); time.sleep(.3); print('let go',saved(),flush=True); look('05-held')
typed('gruv'); look('06-search'); key(ESC); key(ESC); time.sleep(.3); typed('echo back\n'); look('07-left')
a=cpu(); time.sleep(3); print('ticks at rest',cpu()-a,flush=True)
click(x+322,y+22); look('08-bookmarks'); click(x+200,y+479); time.sleep(.6); look('09-new')
typed('Greet'); key(TAB); typed('echo "hello {{{who}}}"\nfor i in 1 2; do\n    echo $i {{{what}}}\ndone\n'); look('10-typed')
key(ord('a'),CTRL); key(ord('c'),CTRL); key(DOWN); key(ord('v'),CTRL); look('11-pasted'); key(ord('z'),CTRL); look('12-undone')
click(x+942,y+657); time.sleep(.6); look('13-saved')
for f in glob.glob(home+'/.config/*/bookmarks/*'): print(f.replace(home,'~'),repr(open(f).read()),flush=True)
time.sleep(3); click(x+150,y+110); time.sleep(.5); look('14-form'); typed('world'); key(TAB); typed('again'); look('15-filled')
key(ENTER); time.sleep(1); look('16-ran'); typed('echo after\n'); look('17-keys-back')
click(x+w-200,y+h/2); key(ord('p'),CTRL,SHIFT); typed('greet'); key(ENTER); time.sleep(.5); look('18-from-palette'); key(ESC)
app.terminate(); time.sleep(1)
