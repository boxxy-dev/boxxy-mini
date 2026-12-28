# Goes through the first start, and looks at what the program tells a server on this computer, and when: FIRST=1 ./run.sh python3 usage.py PROGRAM FOLDER
import http.server,json,threading
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True); own=home+'/.config/boxxy-mini-dev'; asked=[]; status=[202]
class Server(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        points=json.loads(self.rfile.read(int(self.headers['Content-Length'])))['resourceMetrics'][0]['scopeMetrics'][0]['metrics'][0]['sum']['dataPoints']
        asked.extend({a['key']:a['value']['stringValue'] for a in p['attributes']}|{'status':status[0]} for p in points)
        self.send_response(status[0]); self.send_header('Content-Length','0'); self.end_headers()
    def log_message(self,*a): pass
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),Server); threading.Thread(target=server.serve_forever,daemon=True).start()
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.6); shot(p); print(name,flush=True)
def kept(): p=own+'/telemetry.json'; return json.load(open(p)) if os.path.exists(p) else None
def start():
    global app
    app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home,BOXXY_MINI_TELEMETRY=f'http://127.0.0.1:{server.server_port}/in')); time.sleep(3)
def stop(): app.terminate(); app.wait()
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def check(what,ok): print('ok ' if ok else 'BAD',what,flush=True)
wake(); start(); js('Main.overview.hide();1'); time.sleep(4); look('01-welcome'); check('nothing while the welcome page is open',not asked and kept() is None)
key(SHIFT); key(ESC); time.sleep(3); look("01-closed"); check('one message once it is closed',len(asked)==1 and kept()['unsent']==[]); first=kept()['install_id']
a=cpu(); time.sleep(3); print('ticks at rest',cpu()-a,flush=True)
click(640,500); key(ord('n'),CTRL,SHIFT); time.sleep(2); check('no message for another window',len(asked)==1); stop()
status[0]=500; start(); time.sleep(11); check('it stays when the server fails',len(kept()['unsent'])==1); stop()
status[0]=202; asked.clear(); start(); time.sleep(3); check('and goes with the next start',len(asked)==2 and len({a['event_id'] for a in asked})==2 and {a['install_id'] for a in asked}=={first} and kept()['unsent']==[])
def flip(): key(ord(','),CTRL); time.sleep(1); typed('usage data'); time.sleep(.5); look('02-switch'); [key(0xff09) for _ in range(int(os.environ.get('TABS','5')))]; key(ENTER); time.sleep(1); look('03-flipped'); key(ESC); key(ESC); time.sleep(1)
asked.clear(); flip(); print(open(own+'/settings.json').read()); check('switched off, everything is gone at once',kept() is None and not asked); stop()
start(); time.sleep(4); check('and a start says nothing',kept() is None and not asked)
flip(); time.sleep(1); check('switched on, this start is told under a new id',len(asked)==1 and asked[0]['install_id']!=first and kept()['unsent']==[]); stop()
