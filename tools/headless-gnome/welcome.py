# Goes through the first start with a made-up Boxxy folder, starts again, and takes a picture after each step: FIRST=1 ./run.sh python3 welcome.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True)
old,new=home+'/.config/boxxy-terminal',home+'/.config/boxxy-mini'
os.makedirs(old+'/bookmarks'); json.dump({'interface_style':'soft','font_size':16,'api_keys':{'a':'secret'}},open(old+'/settings.json','w'))
before=open(old+'/settings.json').read()
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.6); shot(p); print(name,flush=True)
def files(): return sorted(os.listdir(new)),open(new+'/settings.json').read() if os.path.exists(new+'/settings.json') else None
def start(): a=subprocess.Popen([prog],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3); return a
wake(); app=start(); js('Main.overview.hide();1'); time.sleep(1); look('01-first'); print(files())
key(SHIFT); key(0xff09); key(0xff09); key(0xff09); key(ENTER); time.sleep(.5); look('02-glass')
click(966,586); time.sleep(.8); look('03-copied'); print(files())
key(ESC); time.sleep(.6); typed('echo typed\n'); look('04-closed')
app.terminate(); app.wait(); print(files(),'original unchanged',open(old+'/settings.json').read()==before,flush=True)
app=start(); look('05-again'); app.terminate(); app.wait()
