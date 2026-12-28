// Shows messages through the desktop's notification service, and hears when the user clicks one.
#include "bus.h"
#include <stdio.h>
#include <string.h>

#define NOTIFICATIONS "org.freedesktop.Notifications"
#define NOTIFICATIONS_PATH "/org/freedesktop/Notifications"
#define MOST 32

// The messages that the user may still click. `call` is set until the service has given an `id`.
static struct Note {
    uint64_t key;
    dbus_uint32_t call, id;
    char token[256];
} notes[MOST];
static unsigned next_note;

void bx_notify_forget(void) { memset(notes, 0, sizeof notes); }

void bx_notify_listen(void) {
    dbus_bus_add_match(bx_settings_bus, "type='signal',sender='" NOTIFICATIONS "',path='" NOTIFICATIONS_PATH "',interface='" NOTIFICATIONS "'", NULL);
}

static struct Note *note_with_key(uint64_t key) {
    for (int i = 0; i < MOST; i++) if (notes[i].key == key && (notes[i].id || notes[i].call)) return &notes[i];
    return NULL;
}

static struct Note *note_with_id(dbus_uint32_t id) {
    for (int i = 0; id && i < MOST; i++) if (notes[i].id == id) return &notes[i];
    return NULL;
}

static dbus_bool_t add_hint(DBusMessageIter *hints, const char *key, const char *text) {
    DBusMessageIter entry, value;
    dbus_bool_t ok = dbus_message_iter_open_container(hints, DBUS_TYPE_DICT_ENTRY, NULL, &entry);
    ok = ok && dbus_message_iter_append_basic(&entry, DBUS_TYPE_STRING, &key);
    ok = ok && dbus_message_iter_open_container(&entry, DBUS_TYPE_VARIANT, "s", &value);
    ok = ok && dbus_message_iter_append_basic(&value, DBUS_TYPE_STRING, &text);
    ok = ok && dbus_message_iter_close_container(&entry, &value);
    return ok && dbus_message_iter_close_container(hints, &entry);
}

// Shows a message, or replaces the one with the same `key`. All texts end with a zero byte, and
// `text` may have simple markup. Returns 1 if the desktop was asked, or 0.
int32_t bx_notify_send(const uint8_t *app, const uint8_t *app_id, uint64_t key, const uint8_t *title, const uint8_t *text) {
    if (!bx_settings_bus) return 0;
    DBusMessage *ask = dbus_message_new_method_call(NOTIFICATIONS, NOTIFICATIONS_PATH, NOTIFICATIONS, "Notify");
    if (!ask) return 0;
    struct Note *note = note_with_key(key);
    dbus_uint32_t replaces = note ? note->id : 0, call = 0;
    if (!note) note = &notes[next_note++ % MOST];
    const char *action = "default", *label = "Show";
    dbus_int32_t timeout = -1;
    DBusMessageIter it, list;
    dbus_message_iter_init_append(ask, &it);
    dbus_bool_t ok = dbus_message_iter_append_basic(&it, DBUS_TYPE_STRING, &app);
    ok = ok && dbus_message_iter_append_basic(&it, DBUS_TYPE_UINT32, &replaces);
    ok = ok && dbus_message_iter_append_basic(&it, DBUS_TYPE_STRING, &app_id);
    ok = ok && dbus_message_iter_append_basic(&it, DBUS_TYPE_STRING, &title);
    ok = ok && dbus_message_iter_append_basic(&it, DBUS_TYPE_STRING, &text);
    ok = ok && dbus_message_iter_open_container(&it, DBUS_TYPE_ARRAY, "s", &list);
    ok = ok && dbus_message_iter_append_basic(&list, DBUS_TYPE_STRING, &action);
    ok = ok && dbus_message_iter_append_basic(&list, DBUS_TYPE_STRING, &label);
    ok = ok && dbus_message_iter_close_container(&it, &list);
    ok = ok && dbus_message_iter_open_container(&it, DBUS_TYPE_ARRAY, "{sv}", &list);
    ok = ok && add_hint(&list, "desktop-entry", (const char *)app_id);
    ok = ok && dbus_message_iter_close_container(&it, &list);
    ok = ok && dbus_message_iter_append_basic(&it, DBUS_TYPE_INT32, &timeout);
    ok = ok && dbus_connection_send(bx_settings_bus, ask, &call);
    dbus_message_unref(ask);
    dbus_connection_flush(bx_settings_bus);
    if (!ok) return 0;
    *note = (struct Note){ .key = key, .call = call, .id = replaces };
    return 1;
}

int bx_notify_is_click(DBusMessage *m, uint8_t *out, size_t room, int64_t *len) {
    dbus_uint32_t id = 0, reply = dbus_message_get_reply_serial(m);
    const char *text = "";
    if (reply) {
        for (int i = 0; i < MOST; i++) {
            if (notes[i].call != reply) continue;
            notes[i].call = 0;
            if (!dbus_message_get_args(m, NULL, DBUS_TYPE_UINT32, &notes[i].id, DBUS_TYPE_INVALID)) memset(&notes[i], 0, sizeof notes[i]);
        }
        return 0;
    }
    if (dbus_message_is_signal(m, NOTIFICATIONS, "NotificationClosed")) {
        dbus_uint32_t why = 0;
        // Of those that have only timed out, the desktop's list still has a copy to click.
        if (dbus_message_get_args(m, NULL, DBUS_TYPE_UINT32, &id, DBUS_TYPE_UINT32, &why, DBUS_TYPE_INVALID) && why != 1) {
            struct Note *gone = note_with_id(id);
            if (gone) memset(gone, 0, sizeof *gone);
        }
        return 0;
    }
    if (!dbus_message_has_signature(m, "us") || !dbus_message_get_args(m, NULL, DBUS_TYPE_UINT32, &id, DBUS_TYPE_STRING, &text, DBUS_TYPE_INVALID)) return 0;
    struct Note *note = note_with_id(id);
    if (!note) return 0;
    if (dbus_message_is_signal(m, NOTIFICATIONS, "ActivationToken")) {
        // It comes right before the click.
        snprintf(note->token, sizeof note->token, "%s", text);
        return 0;
    }
    if (!dbus_message_is_signal(m, NOTIFICATIONS, "ActionInvoked")) return 0;
    int n = snprintf((char *)out, room, "notice%c%llu%c%s", 0, (unsigned long long)note->key, 0, note->token);
    if (n < 0 || (size_t)n >= room) return 0;
    note->token[0] = 0;
    *len = n;
    return 1;
}
