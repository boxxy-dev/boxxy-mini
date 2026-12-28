# Uses the program from a clean system, for tools/systems/windows.sh: clean.py COMMAND..., with PICTURES as the start of the file names.
from drive import *
out=os.environ['PICTURES']; run=os.environ['XDG_RUNTIME_DIR']; bus_at=os.environ['DBUS_SESSION_BUS_ADDRESS'].split('path=')[1].split(',')[0]
env=dict(os.environ,HOME=os.path.expanduser('~'+os.environ['USER']),BIND=os.environ['BIND']+f' {run}:/run/user/1000 {bus_at}:{bus_at}',
    PASS=f'WAYLAND_DISPLAY=test-0 XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path={bus_at} XDG_CURRENT_DESKTOP=GNOME')
def look(name):
    p=f'{out}-{name}.png'
    if os.path.exists(p): os.remove(p)
    time.sleep(1); shot(p)
wake(); app=subprocess.Popen(sys.argv[1:],env=env,stdin=subprocess.DEVNULL)
for i in range(120):
    time.sleep(1)
    if win()!='"[]"': break
time.sleep(2); js('Main.overview.hide();1'); time.sleep(1); look('1-first'); key(SHIFT); time.sleep(.5); key(ESC); time.sleep(1)
typed('echo "from $TERM_PROGRAM"; grep PRETTY /etc/os-release\n'); key(ord('t'),CTRL,SHIFT); time.sleep(1.5); typed('ls -la --color /etc | head -20\n'); look('2-used'); typed('.local/bin/boxxy-mini --title Second\n'); time.sleep(1.5)
print('windows',win(),js("String(global.display.focus_window?.title)+' '+String(global.stage.key_focus)")); js("Main.messageTray.getSources().length;1"); app.terminate(); app.wait(); print('ended',flush=True)
