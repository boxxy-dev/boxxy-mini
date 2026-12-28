# Starts the program again while it runs, with folders, commands and names, clicks a notification, and takes a picture after each step: launches.py PROGRAM FOLDER
import json
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']; os.makedirs(out,exist_ok=True)
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(.6); shot(p); print(name,'exit' if app.poll() is not None else '',flush=True)
def cpu(): f=open(f'/proc/{app.pid}/stat').read().split(); return int(f[13])+int(f[14])
def parsed(t): v=json.loads(t); return json.loads(v) if isinstance(v,str) else v
def windows(): return parsed(js("JSON.stringify(global.get_window_actors().map(a=>[a.meta_window.title,a.meta_window.has_focus()]))"))
def token(): return js("let c=global.create_app_launch_context(0,-1);let i=imports.gi.Gio.AppInfo.create_from_commandline('true','x',2);c.get_startup_notify_id(i,[])").strip('"')
def again(*args,cwd=home,tok=''):
    t=time.time(); r=subprocess.run([prog,'--dev',*args],cwd=cwd,env=dict(os.environ,PWD=cwd,XDG_ACTIVATION_TOKEN=tok),capture_output=True,text=True)
    took=round((time.time()-t)*1000); time.sleep(1.2); print(args,'code',r.returncode,'ms',took,r.stderr.strip(),windows(),flush=True)
def notes(): return parsed(js("JSON.stringify(Main.messageTray.getSources().flatMap(s=>s.notifications.map(n=>[s.title,n.title,n.body])))"))
os.makedirs(home+'/work/deep',exist_ok=True); open(home+'/work/file.txt','w').close()
wake()
app=subprocess.Popen([prog,'--dev','work/deep'],cwd=home,env=dict(os.environ,PWD=home,XDG_ACTIVATION_TOKEN=token())); time.sleep(3); print(windows(),flush=True)
wake(); key(SHIFT); typed('pwd; ls -l /proc/self/fd | grep -c launch\n'); look('01-folder')
again('--tab','-e','sh','-c','pwd; echo $TERM_PROGRAM; sleep 100',cwd=home+'/work'); look('02-command')
again('--tab','--hold','--title','Listing','work/file.txt','-e','ls','-la'); look('03-held')
again('--tab','--hold','-e','no-such-program'); look('04-missing')
again('--tab','-e','true'); look('05-gone')
again('--new-window',home+'/work',tok=token()); look('06-window')
again(tok=token()); look('07-same-folder')
again('--present'); print('front stays',windows(),flush=True)
js("global.get_window_actors()[0].meta_window.activate(global.get_current_time());1"); time.sleep(.6); print('first in front',windows(),flush=True)
key(ord("t"),CTRL,SHIFT); time.sleep(1.5); typed("clear; sh -c 'sleep 4; printf \"\\\\033]777;notify;Build <b>;It is & done\\\\a\"'\n"); key(ord('t'),CTRL,SHIFT); time.sleep(1)
js("global.get_window_actors()[1].meta_window.activate(global.get_current_time());1"); time.sleep(3.5); print('before',windows(),notes(),flush=True); look('08-notification')
click(650,90); time.sleep(1); print('after the click',windows(),notes(),flush=True); look('09-clicked')
a=cpu(); time.sleep(3); print('ticks at rest',cpu()-a,flush=True)
run=os.environ['XDG_RUNTIME_DIR']+'/boxxy-mini-dev'; print(os.listdir(run),flush=True)
app.kill(); app.wait(); print('after a crash',os.listdir(run),flush=True)
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3); print(windows(),flush=True)
again('--tab'); app.terminate(); app.wait(); print('ended',app.returncode,os.listdir(run),flush=True)
