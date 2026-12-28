// Reads the desktop's settings through its settings portal, hears when they change, and lets the user
// pick a file. It also has the connection that `notify.c` uses. No call waits, except for the replies at the start, and those only as long as the
// caller allows.
#include "bus.h"
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define PORTAL "org.freedesktop.portal.Desktop"
#define PATH "/org/freedesktop/portal/desktop"
#define SETTINGS "org.freedesktop.portal.Settings"
#define CHOOSER "org.freedesktop.portal.FileChooser"
#define REQUEST "org.freedesktop.portal.Request"

DBusConnection *bx_settings_bus;
#define bus bx_settings_bus

// The dialog that is open: its object, and the call that asked for it.
static char dialog[256];
static dbus_uint32_t dialog_call;

static void close_bus(void) {
    if (!bus) return;
    dialog[0] = 0;
    dialog_call = 0;
    bx_notify_forget();
    dbus_connection_close(bus);
    dbus_connection_unref(bus);
    bus = NULL;
}

// Connects, and returns the file to wait for changes on, or -1.
int32_t bx_settings_open(void) {
    if (bus) return -1;
    DBusError error = DBUS_ERROR_INIT;
    bus = dbus_bus_get_private(DBUS_BUS_SESSION, &error);
    dbus_error_free(&error);
    if (!bus) return -1;
    dbus_connection_set_exit_on_disconnect(bus, FALSE);
    bx_notify_listen();
    dbus_bus_add_match(bus, "type='signal',sender='" PORTAL "',path='" PATH "',interface='" SETTINGS "',member='SettingChanged'", NULL);
    dbus_connection_flush(bus);
    int fd = -1;
    if (!dbus_connection_get_unix_fd(bus, &fd)) close_bus();
    return fd;
}

void bx_settings_close(void) { close_bus(); }

// Writes the value inside of any number of variants as text. Returns its length, or -1.
static int64_t write_value(DBusMessageIter *from, uint8_t *out, size_t room) {
    DBusMessageIter it = *from, inner;
    while (dbus_message_iter_get_arg_type(&it) == DBUS_TYPE_VARIANT) {
        dbus_message_iter_recurse(&it, &inner);
        it = inner;
    }
    char text[40];
    const char *value = text;
    switch (dbus_message_iter_get_arg_type(&it)) {
    case DBUS_TYPE_STRING: dbus_message_iter_get_basic(&it, &value); break;
    case DBUS_TYPE_UINT32: {
        dbus_uint32_t n;
        dbus_message_iter_get_basic(&it, &n);
        snprintf(text, sizeof text, "%u", n);
        break;
    }
    case DBUS_TYPE_DOUBLE: {
        // In thousandths, because a decimal point depends on the language.
        double n;
        dbus_message_iter_get_basic(&it, &n);
        if (!(n > 0 && n < 1000)) return -1;
        snprintf(text, sizeof text, "%d", (int)(n * 1000 + 0.5));
        break;
    }
    default: return -1;
    }
    size_t len = strlen(value);
    if (len > room) return -1;
    memcpy(out, value, len);
    return (int64_t)len;
}

// Reads one setting. `space` and `key` end with a zero byte. Returns the length of its value, or -1.
int64_t bx_settings_read(const uint8_t *space, const uint8_t *key, int32_t wait_ms, uint8_t *out, size_t room) {
    if (!bus) return -1;
    // The older `Read` is also there where `ReadOne` is not.
    DBusMessage *ask = dbus_message_new_method_call(PORTAL, PATH, SETTINGS, "Read");
    if (!ask) return -1;
    int64_t len = -1;
    if (dbus_message_append_args(ask, DBUS_TYPE_STRING, &space, DBUS_TYPE_STRING, &key, DBUS_TYPE_INVALID)) {
        DBusError error = DBUS_ERROR_INIT;
        DBusMessage *reply = dbus_connection_send_with_reply_and_block(bus, ask, wait_ms, &error);
        dbus_error_free(&error);
        if (reply) {
            DBusMessageIter it;
            if (dbus_message_iter_init(reply, &it)) len = write_value(&it, out, room);
            dbus_message_unref(reply);
        }
    }
    dbus_message_unref(ask);
    return len;
}

static dbus_bool_t add_option(DBusMessageIter *options, const char *key, const char *type, const char *text, dbus_bool_t yes) {
    DBusMessageIter entry, value;
    dbus_bool_t ok = dbus_message_iter_open_container(options, DBUS_TYPE_DICT_ENTRY, NULL, &entry);
    ok = ok && dbus_message_iter_append_basic(&entry, DBUS_TYPE_STRING, &key);
    ok = ok && dbus_message_iter_open_container(&entry, DBUS_TYPE_VARIANT, type, &value);
    ok = ok && (text ? dbus_message_iter_append_basic(&value, DBUS_TYPE_STRING, &text) : dbus_message_iter_append_basic(&value, DBUS_TYPE_BOOLEAN, &yes));
    ok = ok && dbus_message_iter_close_container(&entry, &value);
    return ok && dbus_message_iter_close_container(options, &entry);
}

// One filter: `name`, for the file patterns in `globs`, which have spaces between them.
static dbus_bool_t add_filter(DBusMessageIter *options, const char *name, const char *globs) {
    DBusMessageIter entry, value, list, filter, rules, rule;
    const char *key = "filters";
    dbus_uint32_t is_glob = 0;
    dbus_bool_t ok = dbus_message_iter_open_container(options, DBUS_TYPE_DICT_ENTRY, NULL, &entry);
    ok = ok && dbus_message_iter_append_basic(&entry, DBUS_TYPE_STRING, &key);
    ok = ok && dbus_message_iter_open_container(&entry, DBUS_TYPE_VARIANT, "a(sa(us))", &value);
    ok = ok && dbus_message_iter_open_container(&value, DBUS_TYPE_ARRAY, "(sa(us))", &list);
    ok = ok && dbus_message_iter_open_container(&list, DBUS_TYPE_STRUCT, NULL, &filter);
    ok = ok && dbus_message_iter_append_basic(&filter, DBUS_TYPE_STRING, &name);
    ok = ok && dbus_message_iter_open_container(&filter, DBUS_TYPE_ARRAY, "(us)", &rules);
    for (const char *at = globs; ok && *at;) {
        char glob[32];
        const char *part = glob;
        size_t n = strcspn(at, " ");
        if (n >= sizeof glob) return FALSE;
        memcpy(glob, at, n);
        glob[n] = 0;
        ok = dbus_message_iter_open_container(&rules, DBUS_TYPE_STRUCT, NULL, &rule);
        ok = ok && dbus_message_iter_append_basic(&rule, DBUS_TYPE_UINT32, &is_glob);
        ok = ok && dbus_message_iter_append_basic(&rule, DBUS_TYPE_STRING, &part);
        ok = ok && dbus_message_iter_close_container(&rules, &rule);
        at += n + (at[n] == ' ');
    }
    ok = ok && dbus_message_iter_close_container(&filter, &rules);
    ok = ok && dbus_message_iter_close_container(&list, &filter);
    ok = ok && dbus_message_iter_close_container(&value, &list);
    ok = ok && dbus_message_iter_close_container(&entry, &value);
    return ok && dbus_message_iter_close_container(options, &entry);
}

// Opens the desktop's file dialog. All three texts end with a zero byte. The answer comes from
// `bx_settings_next`. Returns 1 if the desktop was asked, or 0.
int32_t bx_settings_pick(const uint8_t *title, const uint8_t *name, const uint8_t *globs) {
    if (!bus) return 0;
    static uint32_t count;
    char token[32];
    snprintf(token, sizeof token, "pick%u", ++count);
    // The name of its object follows from ours, so the answer can't come before we know it.
    const char *own = dbus_bus_get_unique_name(bus);
    if (!own || snprintf(dialog, sizeof dialog, PATH "/request/%s/%s", own + 1, token) >= (int)sizeof dialog) return 0;
    for (char *c = dialog + sizeof PATH; *c; c++) if (*c == '.') *c = '_';
    dbus_bus_add_match(bus, "type='signal',sender='" PORTAL "',interface='" REQUEST "',member='Response'", NULL);
    DBusMessage *ask = dbus_message_new_method_call(PORTAL, PATH, CHOOSER, "OpenFile");
    if (!ask) return 0;
    DBusMessageIter it, options;
    const char *parent = "";
    dbus_message_iter_init_append(ask, &it);
    dbus_bool_t ok = dbus_message_iter_append_basic(&it, DBUS_TYPE_STRING, &parent);
    ok = ok && dbus_message_iter_append_basic(&it, DBUS_TYPE_STRING, &title);
    ok = ok && dbus_message_iter_open_container(&it, DBUS_TYPE_ARRAY, "{sv}", &options);
    ok = ok && add_option(&options, "handle_token", "s", token, FALSE);
    ok = ok && add_option(&options, "modal", "b", NULL, TRUE);
    ok = ok && add_filter(&options, (const char *)name, (const char *)globs);
    ok = ok && dbus_message_iter_close_container(&it, &options);
    ok = ok && dbus_connection_send(bus, ask, &dialog_call);
    dbus_message_unref(ask);
    if (!ok) dialog[0] = 0;
    dbus_connection_flush(bus);
    return ok;
}

// Writes the address of the first file in the answer of the dialog. Returns its length, which is 0
// when the user picked none.
static size_t write_file(DBusMessage *m, uint8_t *out, size_t room) {
    DBusMessageIter it, all, entry, value, list;
    dbus_uint32_t how = 1;
    if (!dbus_message_has_signature(m, "ua{sv}") || !dbus_message_iter_init(m, &it)) return 0;
    dbus_message_iter_get_basic(&it, &how);
    if (how != 0) return 0;
    dbus_message_iter_next(&it);
    for (dbus_message_iter_recurse(&it, &all); dbus_message_iter_get_arg_type(&all) == DBUS_TYPE_DICT_ENTRY; dbus_message_iter_next(&all)) {
        const char *key, *file;
        dbus_message_iter_recurse(&all, &entry);
        dbus_message_iter_get_basic(&entry, &key);
        dbus_message_iter_next(&entry);
        dbus_message_iter_recurse(&entry, &value);
        if (strcmp(key, "uris") != 0 || dbus_message_iter_get_arg_type(&value) != DBUS_TYPE_ARRAY) continue;
        dbus_message_iter_recurse(&value, &list);
        if (dbus_message_iter_get_arg_type(&list) != DBUS_TYPE_STRING) return 0;
        dbus_message_iter_get_basic(&list, &file);
        size_t len = strlen(file);
        if (len > room) return 0;
        memcpy(out, file, len);
        return len;
    }
    return 0;
}

// Whether `m` ends the file dialog. If so, `len` is the length of `picker`, `ok` or `failed`, and the
// address, with zero bytes between them.
static int is_answer(DBusMessage *m, uint8_t *out, size_t room, int64_t *len) {
    if (!dialog[0]) return 0;
    int failed = dbus_message_get_type(m) == DBUS_MESSAGE_TYPE_ERROR && dbus_message_get_reply_serial(m) == dialog_call;
    if (!failed && !(dbus_message_is_signal(m, REQUEST, "Response") && dbus_message_has_path(m, dialog))) return 0;
    dialog[0] = 0;
    static const char bad[] = "picker\0failed", good[] = "picker\0ok";
    size_t n = failed ? sizeof bad : sizeof good;
    if (n > room) return 0;
    memcpy(out, failed ? bad : good, n);
    *len = (int64_t)(n + (failed ? 0 : write_file(m, out + n, room - n)));
    return 1;
}

// Takes the next change as `namespace key value` with zero bytes between them. Returns the length, 0
// when there is none for now, or -1 when the connection is gone. The answer of the file dialog and
// clicks on notifications come in the same way.
int64_t bx_settings_next(uint8_t *out, size_t room) {
    if (!bus) return -1;
    dbus_connection_read_write(bus, 0);
    DBusMessage *m;
    while ((m = dbus_connection_pop_message(bus))) {
        DBusMessageIter it;
        const char *part[2];
        size_t at = 0;
        int64_t len = -1;
        if (is_answer(m, out, room, &len) || bx_notify_is_click(m, out, room, &len)) {
            dbus_message_unref(m);
            return len;
        }
        if (dbus_message_is_signal(m, SETTINGS, "SettingChanged") && dbus_message_has_signature(m, "ssv") && dbus_message_iter_init(m, &it)) {
            for (int i = 0; i < 2; i++) {
                dbus_message_iter_get_basic(&it, &part[i]);
                dbus_message_iter_next(&it);
                size_t n = strlen(part[i]) + 1;
                if (at + n > room) { at = room; break; }
                memcpy(out + at, part[i], n);
                at += n;
            }
            if (at < room) len = write_value(&it, out + at, room - at);
        }
        dbus_message_unref(m);
        if (len >= 0) return (int64_t)at + len;
    }
    if (dbus_connection_get_is_connected(bus)) return 0;
    close_bus();
    return -1;
}
