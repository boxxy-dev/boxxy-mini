# Opens and closes the sidebar and takes pictures as fast as it can meanwhile: sidebar.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']
for i in range(3): js('Main.overview.hide(); global.stage.set_key_focus(null); 1'); time.sleep(1)
click(600,500)
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v
_,x,y,w,h,*_=v[0]
click(x+w/2,y+h/2); time.sleep(1.5); js('Main.overview.hide(); 1'); time.sleep(1)
def film(name):
    btn(True); t=time.time(); s.NotifyPointerButton(0x110,False)
    for i in range(14):
        p=f'{out}/{name}-{i:02}.png'
        if os.path.exists(p): os.remove(p)
        shot(p); print(name,i,round((time.time()-t)*1000),flush=True)
to(x+30,y+22,4); film('open')
time.sleep(1); to(x+430,y+22,4); film('close')
app.terminate()
