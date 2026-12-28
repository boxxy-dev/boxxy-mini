import os
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"drive.py")).read())
import json
log=open(os.environ['HOME']+'/wayland.log','w')
app=subprocess.Popen([sys.argv[1]],stderr=log,env=dict(os.environ,WAYLAND_DEBUG='1')); time.sleep(5)
js("Main.overview.hide()"); time.sleep(1)
def g(): v=json.loads(win()); v=json.loads(v) if isinstance(v,str) else v; return v[0]
_,x,y,W,H,*_=g(); click(x+50,y+113); click(x+50,y+113)
for r in range(2):
  for n,fx,fy in (('L',0,.5),('T',.5,0),('R',1,.5),('B',.5,1),('BR',1,1),('TL',0,0),('TR',1,0),('BL',0,1)):
    _,x,y,W,H,*_=g()
    px_=x+(2 if fx==0 else W-2 if fx==1 else W/2); py_=y+(2 if fy==0 else H-2 if fy==1 else H/2)
    dx=0 if fx==.5 else (12 if fx==1 else -12); dy=0 if fy==.5 else (12 if fy==1 else -12)
    to(px_,py_,4); time.sleep(.1); btn(True); to(px_+dx,py_+dy,5); btn(False); time.sleep(.4)
    _,a,b,c,d,*_=g(); print('T',r,n,'want',(abs(dx),abs(dy)),'got',(c-W,d-H), 'origin',(a-x,b-y))
app.kill()
