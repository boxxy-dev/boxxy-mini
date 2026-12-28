# Uses the preferences: a font, a theme, a style, a shortcut, a background image, and takes a picture after each step. It also starts the program again: prefs.py PROGRAM FOLDER PICTURE
import json,glob
from drive import *
prog,out,picture=sys.argv[1:4]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True)
UP,DOWN,TAB=0xff52,0xff54,0xff09
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.5); shot(p); print(name,'exit' if app.poll() is not None else '',flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def rest(what): time.sleep(1); a=cpu(); time.sleep(3); print('ticks at rest,',what,cpu()-a,flush=True)
def file(name): return glob.glob(home+'/.config/*/'+name)
def settings(*keys):
    s=json.load(open(file('settings.json')[0])) if file('settings.json') else {}
    print({k:s.get(k) for k in keys} if keys else s,flush=True)
def start():
    global app,x,y,w,h
    app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
    v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
    _,x,y,w,h,*_=v[0]; print(v,flush=True)
def at(a,b): click(x+a,y+b)
wake(); start(); js('Main.overview.hide(); global.stage.set_key_focus(null); 1'); time.sleep(1); key(SHIFT); at(600,700); typed('ls --color /\n'); look('01-start')
key(ord(','),CTRL); look('02-open'); rest('open')
at(950,194); time.sleep(1); look('03-fonts'); rest('fonts loaded')
typed('mono'); key(DOWN); key(DOWN); look('04-picked'); key(ENTER); time.sleep(.5); look('05-font'); settings('font_name','font_size')
at(1000,365); time.sleep(.5); look('06-frosted'); settings('frosted_glass','opacity'); at(1000,365); time.sleep(.3)
at(160,174); at(700,300); look('07-light'); settings('app_theme_id')
at(990,440); look('08-glass'); at(990,440); at(825,598); look('09-accent'); settings('interface_style','custom_accent_color')
at(925,598); look('10-own-accent'); key(ESC); look('11-popup-closed')
at(230,92); typed('new tab short'); look('12-search'); at(700,190); look('13-recorder')
key(ord('n'),CTRL,SHIFT); look('14-conflict'); key(ord('k'),CTRL,SHIFT); look('15-free'); key(ENTER); look('16-recorded')
for f in file('keybindings.toml'): print(open(f).read()[-60:],flush=True)
key(ESC); time.sleep(.5); look('17-closed'); typed('echo back\n'); key(ord('k'),CTRL,SHIFT); time.sleep(.6); look('18-new-tab'); rest('closed')
p=file('settings.json')[0]; s=json.load(open(p)); s['background_image_path']=picture; s['opacity']=.6; json.dump(s,open(p,'w'))
js('Main.overview.show();1'); time.sleep(1.5); js('Main.overview.hide();1'); time.sleep(1.5); look('19-picture-from-file')
app.terminate(); app.wait(); start(); look('20-again'); settings()
app.terminate(); time.sleep(1)
