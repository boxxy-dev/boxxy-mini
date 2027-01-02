# Drags files and text from another program into panes, and takes a picture after each step: drops.py PROGRAM FOLDER. Needs MON=1600x1000
from drive import *
prog,out=sys.argv[1:3]; home=os.environ['HOME']
# The other program: its upper half gives two files, its lower half a line of text.
SOURCE='''
import gi,sys
gi.require_version('Gtk','4.0')
from gi.repository import Gtk,Gdk,Gio,GLib
def give(text,content):
    l=Gtk.Label(label=text,vexpand=True); s=Gtk.DragSource(actions=Gdk.DragAction.COPY|Gdk.DragAction.MOVE)
    s.connect('prepare',lambda *a: content())
    s.connect('drag-end',lambda s,d,moved: print('source: done, asked to delete:',moved,flush=True))
    s.connect('drag-cancel',lambda s,d,why: print('source: given up',flush=True) or False)
    l.add_controller(s); return l
Gtk.init()
b=Gtk.Box(orientation=Gtk.Orientation.VERTICAL)
files=Gdk.FileList.new_from_list([Gio.File.new_for_path(p) for p in sys.argv[1:]])
b.append(give('files',lambda: Gdk.ContentProvider.new_for_value(files)))
b.append(give('text',lambda: Gdk.ContentProvider.new_for_value('dropped text')))
Gtk.Window(title='source',child=b,default_width=300,default_height=300).present()
GLib.MainLoop().run()
'''
def look(name):
    p=f'{out}/{name}.png'
    if os.path.exists(p): os.remove(p)
    shot(p)
def place(title,x,y,w,h): js(f'global.get_window_actors().map(a=>a.meta_window).filter(w=>(w.title=="source")=={title})[0].move_resize_frame(true,{x},{y},{w},{h});1'); time.sleep(.6)
def drag(a,b,name):
    to(*a,4); btn(True); to(a[0]+30,a[1]+10,5); to(*b,10); time.sleep(.5); look(name+'-held'); btn(False); time.sleep(1)
def check(name,want):
    got=open(home+'/got').read() if os.path.exists(home+'/got') else None
    print('ok ' if got==want else 'BAD',name,repr(got),flush=True)
    if os.path.exists(home+'/got'): os.remove(home+'/got')
wake()
paths=[home+"/it's a file.txt",home+'/plain.txt']
for p in paths: open(p,'w').write('x')
open(home+'/source.py','w').write(SOURCE)
cfg=home+'/.config/boxxy-mini-dev'; os.makedirs(cfg,exist_ok=True)
open(cfg+'/state.json','w').write('{"window_width":800,"window_height":600}')
app=subprocess.Popen([prog,'--dev'],cwd=home,env=dict(os.environ,PWD=home)); time.sleep(3)
place('false',20,40,800,600)
key(SHIFT); click(400,400); key(ord('o'),CTRL,SHIFT); time.sleep(1); look('1-window')
other=subprocess.Popen([sys.executable,home+'/source.py',*paths]); time.sleep(2)
place('true',900,60,300,300)
files,text=(1050,140),(1050,290); left,right=(200,400),(620,400)
def into(pane,a,name,want):
    click(*pane); typed("printf '%s\\n' "); drag(a,pane,name); click(*pane); typed(' >~/got\n'); check(name,want)
into(left,files,'2-files-left','\n'.join(paths)+'\n')
into(right,files,'3-files-right','\n'.join(paths)+'\n')
into(left,text,'4-text','dropped\ntext\n')
# The pane that gets the drop is the one that has the keyboard afterwards.
click(*right); typed('echo right'); drag(files,left,'5-other-pane'); look('5-other-pane')
# Nothing takes it on the header bar, nor after Escape.
drag(files,(400,62),'6-header'); to(*files,4); btn(True); to(*left,10); key(ESC); btn(False); time.sleep(.5); look('7-given-up')
a=open(f'/proc/{app.pid}/stat').read().split(); time.sleep(3); b=open(f'/proc/{app.pid}/stat').read().split()
print('ticks at rest',int(b[13])+int(b[14])-int(a[13])-int(a[14]),'code',app.poll(),flush=True)
print('files still there',all(os.path.exists(p) for p in paths),flush=True)
other.terminate(); app.terminate(); time.sleep(1)
