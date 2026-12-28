// The installed font families, from Fontconfig.
#include <fontconfig/fontconfig.h>
#include <stdint.h>
#include <string.h>

// Writes `m` for a monospaced family or `-`, its name and a zero byte for each font. A family comes once
// for each of its fonts. Returns the length, or -1. What doesn't fit is left out.
int64_t bx_fonts_list(uint8_t *out, size_t room) {
    FcPattern *all = FcPatternCreate();
    FcObjectSet *what = FcObjectSetBuild(FC_FAMILY, FC_SPACING, (char *)NULL);
    FcFontSet *found = all && what ? FcFontList(NULL, all, what) : NULL;
    size_t at = 0;
    for (int i = 0; found && i < found->nfont; i++) {
        FcChar8 *name;
        int spacing = FC_PROPORTIONAL;
        // The first name is the English one or the one the font prefers.
        if (FcPatternGetString(found->fonts[i], FC_FAMILY, 0, &name) != FcResultMatch) continue;
        FcPatternGetInteger(found->fonts[i], FC_SPACING, 0, &spacing);
        size_t n = strlen((const char *)name) + 1;
        if (n < 2 || at + 1 + n > room) continue;
        out[at++] = spacing >= FC_DUAL ? 'm' : '-';
        memcpy(out + at, name, n);
        at += n;
    }
    int64_t len = found ? (int64_t)at : -1;
    if (found) FcFontSetDestroy(found);
    if (what) FcObjectSetDestroy(what);
    if (all) FcPatternDestroy(all);
    return len;
}
