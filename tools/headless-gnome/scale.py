# Shows a program at several scales of the screen: scale.py PROGRAM FOLDER [ARGS]
from drive import *
prog,out,*args=sys.argv[1:]
js("const G=imports.gi.Gio; new G.Settings({schema_id:'org.gnome.mutter'}).set_strv('experimental-features',['scale-monitor-framebuffer']);1")
D='org.gnome.Mutter.DisplayConfig'; dc=dbus.Interface(bus.get_object(D,'/org/gnome/Mutter/DisplayConfig'),D)
for i in range(3): js('Main.overview.hide(); global.stage.set_key_focus(null); 1'); time.sleep(1)
app=subprocess.Popen([prog,*args],cwd=os.environ['HOME'],env=dict(os.environ,PWD=os.environ['HOME'])); time.sleep(3)
for n,want in enumerate([1,1.25,1.5,2],1):
    serial,mons,_,_=dc.GetCurrentState(); (spec,modes,_)=mons[0]; mode=modes[0]
    scale=min(mode[5],key=lambda s:abs(s-want))
    dc.ApplyMonitorsConfig(serial,1,[(0,0,scale,0,True,[(spec[0],mode[0],{})])],{}); time.sleep(2)
    p=f'{out}/{n}-{want}.png'
    if os.path.exists(p): os.remove(p)
    shot(p); print(want,float(scale),win(),flush=True)
app.terminate()
