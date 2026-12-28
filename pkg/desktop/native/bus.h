// What the parts of this folder share: one connection to the session bus, opened by `settings.c`.
#pragma once
#include <dbus/dbus.h>
#include <stddef.h>
#include <stdint.h>

extern DBusConnection *bx_settings_bus;

void bx_notify_listen(void);
void bx_notify_forget(void);
// Whether `m` is about a notification of ours that was clicked. If so, `len` is the length of
// `notice`, its key and its activation token, with zero bytes between them.
int bx_notify_is_click(DBusMessage *m, uint8_t *out, size_t room, int64_t *len);
