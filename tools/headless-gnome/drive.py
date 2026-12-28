import dbus,subprocess,time,sys,os
bus=dbus.SessionBus()
RD='org.gnome.Mutter.RemoteDesktop'; SC='org.gnome.Mutter.ScreenCast'
rd=dbus.Interface(bus.get_object(RD,'/org/gnome/Mutter/RemoteDesktop'),RD)
sp=rd.CreateSession(); so=bus.get_object(RD,sp); s=dbus.Interface(so,RD+'.Session')
s.Start()
shell=bus.get_object('org.gnome.Shell','/org/gnome/Shell')
def js(c):
    ok,r=dbus.Interface(shell,'org.gnome.Shell').Eval(c); return r if ok else 'ERR '+str(r)
def shot(p):
    dbus.Interface(bus.get_object('org.gnome.Shell.Screenshot','/org/gnome/Shell/Screenshot'),'org.gnome.Shell.Screenshot').Screenshot(True,False,p)
def win(): return js("JSON.stringify(global.get_window_actors().map(a=>{let w=a.meta_window,r=w.get_frame_rect();return [w.title,r.x,r.y,r.width,r.height,w.is_maximized?w.is_maximized():w.maximized_horizontally,w.minimized]}))")
def to(x,y,steps=1):
    global px,py
    for i in range(steps):
        cx,cy=eval(js("JSON.stringify(global.get_pointer().slice(0,2))").strip('"'))
        k=steps-i
        s.NotifyPointerMotionRelative((x-cx)/k,(y-cy)/k); time.sleep(.03)
def btn(d): js("String(global.stage.get_actor_at_pos(0,...global.get_pointer().slice(0,2)))"); s.NotifyPointerButton(0x110,d); time.sleep(.06)
def click(x,y): to(x,y,3); btn(True); btn(False); time.sleep(.3)
CTRL,SHIFT,ALT,ESC,ENTER=0xffe3,0xffe1,0xffe9,0xff1b,0xff0d
def key(k,*mods):
    for m in mods: s.NotifyKeyboardKeysym(m,True)
    s.NotifyKeyboardKeysym(k,True); s.NotifyKeyboardKeysym(k,False)
    for m in reversed(mods): s.NotifyKeyboardKeysym(m,False)
    time.sleep(.05)
def typed(t):
    for c in t: key(ord(c)) if c!='\n' else key(ENTER)
    time.sleep(.5)
def button(b,d): s.NotifyPointerButton(b,d); time.sleep(.06)
def wake():
    for i in range(3): js('Main.overview.hide(); global.stage.set_key_focus(null); 1'); time.sleep(1)
    click(600,500)
