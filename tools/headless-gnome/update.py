# Installs a release, updates it to the next one through the window, goes back, and takes a picture after each step. Make both with
# tools/release/two.sh. A server on this computer takes the place of GitHub: MON=1400x1000 ./run.sh python3 update.py FOLDER
import hashlib,http.server,json,threading
from drive import *
root=os.path.realpath(os.path.dirname(__file__)+'/../..'); out=sys.argv[1]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True)
NAME='boxxy-mini-linux-x86_64.tar.gz'; NEW='bbbbbb2'; dest=home+'/.local/boxxy-mini'; asked=[]; digest=['0'*64]
data=open(f'{root}/build/update/new/{NAME}','rb').read()
class Pages(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        asked.append(self.path)
        body=data if self.path=='/archive' else json.dumps({'tag_name':'nightly','target_commitish':NEW+'0'*33,'created_at':'2026-12-24T09:00:00Z','published_at':'2026-12-24T10:00:00Z',
            'assets':[{'name':NAME,'browser_download_url':url+'/archive','digest':'sha256:'+digest[0]}]}).encode()
        self.send_response(200); self.send_header('Content-Length',str(len(body))); self.end_headers(); self.wfile.write(body)
    def log_message(self,*a): pass
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),Pages); url=f'http://127.0.0.1:{server.server_port}'
threading.Thread(target=server.serve_forever,daemon=True).start()
env=dict(os.environ,PWD=home,BOXXY_MINI_UPDATE_API=url,BOXXY_MINI_RELEASE_URL=f'file://{root}/build/update/old')
def install(*args): r=subprocess.run(['sh',root+'/tools/release/install.sh',*args],env=env,capture_output=True,text=True); print(r.stdout+r.stderr,flush=True)
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.8); shot(p); print(name,flush=True)
def at(x,y): r=json.loads(json.loads(win()))[0]; click(r[1]+x,r[2]+y); time.sleep(.8)
def state(): print({l:os.readlink(f'{dest}/{l}') for l in ['current','previous'] if os.path.islink(f'{dest}/{l}')},sorted(os.listdir(dest+'/versions')),sorted(os.listdir(dest)),'asked',asked,'runs',running(),flush=True)
def running(): return [(p,os.readlink(f'/proc/{p}/exe').replace(dest,'')) for p in os.listdir('/proc') if p.isdigit() and os.access(f'/proc/{p}/exe',os.R_OK) and os.path.realpath(f'/proc/{p}/exe').startswith(dest)]
def forget(): os.path.exists(dest+'/last-check.json') and os.remove(dest+'/last-check.json')
install(); print(open(home+'/.local/share/applications/dev.boxxy.BoxxyMini.desktop').read().split('\n')[5]); wake()
print(subprocess.run([home+'/.local/bin/boxxy-mini','+version','--json'],env=env,capture_output=True,text=True).stdout)
app=subprocess.Popen([home+'/.local/bin/boxxy-mini'],cwd=home,env=env); time.sleep(4); js('Main.overview.hide();1'); time.sleep(1); look('01-offered')
at(732,752); look('02-details'); at(739,496); time.sleep(1); look('03-wrong-checksum'); time.sleep(6); look('04-offered-again'); state()
digest[0]=hashlib.sha256(data).hexdigest(); app.terminate(); app.wait(); forget(); asked.clear()
app=subprocess.Popen([home+'/.local/bin/boxxy-mini'],cwd=home,env=env); time.sleep(4); at(732,752); at(739,496); time.sleep(5); look('05-ready'); state()
at(661,752); look('06-restart'); at(739,496); time.sleep(4); look('07-new'); print('old ended',app.poll()); state()
def cpu(p): f=open(f'/proc/{p}/stat').read().split(); return int(f[13])+int(f[14])
p=running()[0][0]; a=cpu(p); time.sleep(3); print('ticks at rest',cpu(p)-a)
key(SHIFT); typed('echo $TERM_PROGRAM; ~/.local/bin/boxxy-mini +version\n'); look('08-used')
subprocess.run(['pkill','-TERM','-f',dest]); time.sleep(1); install('--back'); state(); install('--uninstall')
print('left',subprocess.run(['find',home,'-name','*boxxy*'],capture_output=True,text=True).stdout)
