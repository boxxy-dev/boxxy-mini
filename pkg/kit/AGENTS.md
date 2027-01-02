# kit

Boxxy's widgets: buttons, linked strips, lists, switches, fields, dropdowns, sliders, color picker, menus, dialogs, toasts and scroll bars.

- **Layer:** `look`. May use: `base`, `logic`, and `icons`.
- **State:** built, with an editor for scripts (`Kit.code`, state in `Code`), and what settings are made of (`settings.blood`), and small pictures of a theme (`miniature.blood`). `keys.blood` turns Blood's keys into those of `keys` and back.

## Rules
- Take colors, outlines, shadows and sizes from `theme`. Never check which style is on.
- Every widget has a gallery scene in all three styles, dark and light.
- Usable with the keyboard alone.
- No settings, files or feature logic.
- Widgets are methods of `Kit`. Those with state have a struct, an event enum and `update`, and hand their events to the app through a closure.

## Traps
- `Kit.mono` is bold only if the app gives `Fonts.mono_bold` a font of its own.
- Declare popups and dialogs last in the root of the window, which has to be a stack. Declare a dialog also while it is closed, or it can't move out.
- A dialog is never quite invisible while it opens, and takes no input while it closes. Otherwise fields in it, or below it, don't get the keyboard.
- `Code` reaches the clipboard only in `Code.work`, which the app calls after each turn of its loop. The gallery doesn't.
- A dropdown with a search field needs the id of its popup: `Dropdown.new(search_in)`.
- Functions that take a `body` closure need `@inline`, or Blood reports "borrowed view" where they are used.
- Blood drops the last line of wrapped text when its box is half a point too low. Let text be as high as it wants.
- The caret is as high as a line of the font, but never higher than the text field without its padding, see `field_pad`.
- One step of a mouse wheel is `NOTCH` points, and Blood has changed that before. Never write the number elsewhere.

## Port from
In Boxxy's `crates/`. Read the tests there first.
- `core_widgets/src/`
- `core_widgets/AGENTS.md`
