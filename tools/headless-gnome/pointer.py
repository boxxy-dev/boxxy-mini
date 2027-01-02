# Counts how often the pointer over the terminal changes its shape, and whether typing hides it: pointer.py PROGRAM
import collections,re
from drive import *
prog=sys.argv[1]; home=os.environ['HOME']; log=home+'/wayland.log'
open(home+'/.config/boxxy-mini-dev/settings.json','w').write('{"mouse_autohide":true}')
wake()
app=subprocess.Popen([prog,'--dev'],cwd=home,stderr=open(log,'w'),env=dict(os.environ,PWD=home,WAYLAND_DEBUG='1')); time.sleep(3)
key(SHIFT); click(700,400); time.sleep(1)
def part(name,do,most):
    start=os.path.getsize(log); do(); time.sleep(.5)
    with open(log,errors='replace') as f: f.seek(start); said=f.read()
    shapes=len(re.findall(r'set_shape\(',said)); hidden=len(re.findall(r'wl_pointer[#@]\d+\.set_cursor\(',said))
    print(name,'shapes',shapes,'hidden',hidden,'' if shapes<=most else 'TOO MANY',flush=True)
part('move',lambda:to(900,500,30),0)
part('output',lambda:(typed('for i in (seq 20); echo $i; sleep 0.05; end\n'),time.sleep(2)),0)
part('move again',lambda:to(700,400,10),1)
part('typing',lambda:[(typed(c),time.sleep(.05)) for c in 'echo hello there'],0)
part('header and back',lambda:(to(700,54,10),to(700,400,10)),3)
app.terminate()
