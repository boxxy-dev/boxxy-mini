# Installs the themes of the real store from a server on this computer, waits for the automatic check, updates, applies and removes
# them, and takes a picture after each step: MON=1400x1000 ./run.sh python3 store.py PROGRAM STORE FOLDER
# STORE is `dist` of the boxxy-store repository.
import hashlib,http.server,io,json,re,tarfile,threading
from drive import *
prog,store,out=sys.argv[1:4]; home=os.environ['HOME']; cfg=home+'/mini'; os.makedirs(out,exist_ok=True); os.makedirs(cfg); open(cfg+'/settings.json','w').write('{}')
sha=lambda b: hashlib.sha256(b).hexdigest()
real=json.load(open(store+'/v1/themes.json'))['items']; asked=[]; pages={}; down=[False]
def publish(version,change,only=None):
    items=[]
    for i in real:
        i=json.loads(json.dumps(i)); slug=i['slug']; data=open(f"{store}/{re.sub('^https?://[^/]*/boxxy-store/','',i['download']['tar_gz_url'])}",'rb').read()
        if version and (only is None or slug==only):
            files={}
            with tarfile.open(fileobj=io.BytesIO(data)) as t:
                for m in t:
                    if m.isfile(): files[m.name]=t.extractfile(m).read()
            files={n:change(n,b.decode(),version).encode() for n,b in files.items()}
            buf=io.BytesIO()
            with tarfile.open(fileobj=buf,mode='w:gz') as t:
                for n,b in files.items(): h=tarfile.TarInfo(n); h.size=len(b); t.addfile(h,io.BytesIO(b))
            data=buf.getvalue(); sums={n.split('/')[-1]:sha(b) for n,b in files.items()}
            i['version']=version; i['package_sha256']=sha(''.join(f'{n}\0{s}\n' for n,s in sorted(sums.items())).encode())
            i['download'].update(tar_gz_sha256=sha(data),tar_gz_size=len(data),file_sha256=sums)
        i['download']['tar_gz_url']=f'bundles/{slug}.tar.gz'; pages[f'/bundles/{slug}.tar.gz']=data; items.append(i)
    total=sha(json.dumps(items).encode())
    pages['/v1/themes.json']=json.dumps({'schema_version':1,'catalog_sha256':total,'items':items}).encode()
    pages['/v1/store.json']=json.dumps({'schema_version':1,'categories':{'themes':{'index_url':'v1/themes.json','sha256':total}}}).encode()
def other(name,text,version):
    text=re.sub(r'(?m)^version\s*=.*',f'version = "{version}"',text)
    return re.sub(r'(?m)^accent\s*=.*','accent = "#ff00ff"',text) if name.endswith('THEME.toml') else text
class Pages(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        path=self.path.split('?')[0]; asked.append(path); body=None if down[0] else pages.get(path)
        self.send_response(200 if body else 404); self.send_header('Content-Length',str(len(body or b''))); self.end_headers(); self.wfile.write(body or b'')
    def log_message(self,*a): pass
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),Pages); threading.Thread(target=server.serve_forever,daemon=True).start()
env=dict(os.environ,PWD=home,BOXXY_MINI_STORE=f'http://127.0.0.1:{server.server_port}')
def task(t): return json.loads(subprocess.run([prog,'+store-task',cfg,json.dumps(t)],env=env,capture_output=True,text=True).stdout)
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.8); shot(p); print(name,'exit' if app.poll() is not None else '','asked',len(asked),flush=True)
def at(x,y): r=json.loads(json.loads(win()))[0]; click(r[1]+x,r[2]+y); time.sleep(.6)
def themes(): return {d:json.load(open(f'{cfg}/themes/{d}/.store-receipt.json'))['installed_version'] for d in sorted(os.listdir(cfg+'/themes')) if os.path.isdir(f'{cfg}/themes/{d}')}
def settings(): s=json.load(open(cfg+'/settings.json')); print({k:s.get(k) for k in ['app_theme_id','follow_system_scheme','theme']},flush=True)
def start():
    global app
    asked.clear(); app=subprocess.Popen([prog,'--config-dir',cfg],cwd=home,env=env); time.sleep(4); js('Main.overview.hide();1'); time.sleep(1)
def stop(): app.terminate(); app.wait()
def forget(): p=cfg+'/cache/store/checks.json'; c=json.load(open(p)); c['last_check']=0; json.dump(c,open(p,'w'))
def ticks(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def rest(what): a=ticks(); time.sleep(3); print('ticks at rest,',what,ticks()-a,flush=True)

wake(); start(); time.sleep(27); print('without a theme from the store:',asked); stop()
publish('0.9.0',other); print(task({'Load':{'refresh':False}}))
for i in json.loads(pages['/v1/themes.json'])['items']: print(i['slug'],task({'Install':{'slug':i['slug'],'sum':i['package_sha256'],'replace_edits':False}}))
print(themes()); open(cfg+'/themes/bauhaus/THEME.toml','a').write('# mine\n'); open(cfg+'/themes/yaru-dark/custom.toml','w').write('[colors]\naccent = "#00ff00"\n')
publish(None,None); start(); look('01-start'); time.sleep(26); look('02-toast'); print('asked',asked)
at(679,752); time.sleep(1); look('03-review'); at(1055,722); time.sleep(1); look('04-updating'); time.sleep(12); look('05-updated'); print(themes()); print('custom.toml',os.path.exists(cfg+'/themes/yaru-dark/custom.toml')); rest('open')
DOWN,MAIN,REMOVE,FIND=0xff54,(477,472),(594,472),(630,144)
at(509,97); time.sleep(1); key(SHIFT); key(DOWN); key(DOWN); look('06-bauhaus-edited'); at(*MAIN); look('07-question'); key(ESC); time.sleep(.6); print('after no:',themes()['bauhaus'])
at(*MAIN); at(713,464); time.sleep(3); look('08-overwritten'); print('after yes:',themes()['bauhaus'])
at(*FIND); typed('breeze'); look('09-search'); at(*MAIN); look('10-applied'); settings(); at(1033,565); look('11-follow'); settings(); at(1033,627); look('12-palette'); settings()
at(*FIND); key(ESC); time.sleep(.5)
at(220,205)
for n in range(10):
    at(*MAIN); look(f'13-applied-{n}'); settings(); at(*FIND); key(DOWN)
at(*FIND)
for n in range(10): key(0xff52)
for n in range(10): at(*REMOVE); time.sleep(.5); look(f'14-remove-{n}'); at(717,452); time.sleep(.8); at(*FIND); key(DOWN)
look('14-removed'); print('left',themes()); settings()
key(ESC); key(ESC); rest('closed'); stop()
for i in json.loads(pages['/v1/themes.json'])['items'][:6]: task({'Install':{'slug':i['slug'],'sum':i['package_sha256'],'replace_edits':False}})
start(); time.sleep(26); look('15-again'); print('asked within 6 hours',asked); stop()
publish('9.0.0',other,'cotton-candy'); forget(); start(); time.sleep(26); look('16-one-update'); at(738,752); look('17-dismissed'); stop()
forget(); start(); time.sleep(26); look('18-still-quiet'); print('asked',asked); stop()
s=json.load(open(cfg+'/settings.json')); s['enable_asset_update_checks']=False; json.dump(s,open(cfg+'/settings.json','w')); forget(); start(); time.sleep(26); print('switched off, asked',asked)
down[0]=True; key(ord('p'),CTRL,SHIFT); typed('boxxy store\n'); time.sleep(1.5); look('19-refresh-failed'); server.shutdown(); server.server_close(); at(1115,97); time.sleep(2); look('20-offline'); stop()
