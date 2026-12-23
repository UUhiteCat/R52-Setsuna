#ifndef STOCK_RECORDING_MENU_H
#define STOCK_RECORDING_MENU_H

#include "movie_size_types.h"

typedef enum {
    STOCK_HEVC_422_10, STOCK_HEVC_420_10, STOCK_AVC_420_8, STOCK_AVC_422_10,
    STOCK_RAW, STOCK_MAIN_FORMAT_COUNT,
    /* A proxy size request has its own destination. It never selects a main format. */
    STOCK_PROXY = STOCK_MAIN_FORMAT_COUNT, STOCK_FORMAT_COUNT
} StockMenuContext;

typedef enum {
    STOCK_RECORD_STANDARD, STOCK_RECORD_AUTO_SWITCH, STOCK_RECORD_MAIN_PROXY,
    STOCK_RECORD_MULTIPLE, STOCK_RECORD_FUNCTION_COUNT
} StockRecordFunction;

/* Native Record func. text resource. A zero result has no FW1.3.2 menu label. */
uint32_t stock_menu_record_function_resource(StockRecordFunction mode);

typedef struct {
    StockMenuContext format;
    uint32_t size;
} StockRecordingChoice;

enum { STOCK_NO_MATCHING_SIZE = 627 };

/* FW1.3.2 publishes the list count after copying up to 200 rows into dialog RAM. */
enum { STOCK_DIALOG_CAPACITY = 200 };
typedef struct {
    uint32_t count, reserved;
    OgSizeRow rows[STOCK_DIALOG_CAPACITY];
} StockDialogRows;

/* One catalog belongs to one native recording format and dialog context.
 * The owner refreshes generation when availability or context changes.
 * observed is the readback, even when its row is absent from this list.
 * An empty list can be painted to clear the previous choices. */
typedef struct {
    const OgSizeRow *rows;
    size_t count;
    StockRecordingChoice observed;
    uintptr_t generation;
    StockMenuContext format;
} StockCatalog;

typedef enum { STOCK_RESOLUTION, STOCK_RATE, STOCK_QUALITY, STOCK_AXIS_COUNT } StockAxis;
typedef struct {
    StockRecordingChoice original;
    uintptr_t generation;
    StockMenuContext format;
    uint32_t selected;
    /* Zero leaves the axis open. A selected stock cursor is stored as key + 1. */
    uint16_t filter_keys[STOCK_AXIS_COUNT];
    /* Visible ordinal for returning to a suspended view (catalog limit 627). */
    uint16_t focus_position;
} StockRecordingEdit;

/* Option layout used by the V6.5 pre-shooting selector on FW1.3.2. */
typedef struct {
    uint32_t value, resource;
    const char *text;
    uint32_t icon, reserved;
} StockNativeOption;

enum { STOCK_FIELD_CAPACITY = 10 }; /* Ten encoded resolutions or ten frame-rate keys. */
typedef struct {
    StockNativeOption entries[STOCK_FIELD_CAPACITY];
    StockRecordingEdit drawn;
    StockAxis axis;
    unsigned count, selected; /* UINT32_MAX when no field value is selected. */
} StockFieldOptions;

/* Each open selector owns its table until its callbacks have finished. Close or
 * refresh it on a catalog change. A successful choice consumes the table.
 * A zero count has no selectable item. */
int stock_menu_field_options(const StockCatalog *catalog, const StockRecordingEdit *edit,
                             StockAxis axis, StockFieldOptions *options);
/* The native action callback receives entries[slot].value, the stock field key.
 * An input source that already has a visible ordinal can use choose_option. */
int stock_menu_choose_value(const StockCatalog *catalog, StockRecordingEdit *edit,
                            StockFieldOptions *options, uint32_t value);
int stock_menu_choose_option(const StockCatalog *catalog, StockRecordingEdit *edit,
                            StockFieldOptions *options, unsigned slot);

enum { STOCK_PAGE_ROWS = 6 };
/* An open configuration selector owns the labels referenced by its entries.
 * Keep this object at a stable address until that widget has closed. */
enum { STOCK_ROW_TEXT_BYTES = sizeof("Full HD Fine, 239.76p, Intra-Standard") };
typedef struct {
    StockNativeOption entries[STOCK_PAGE_ROWS];
    char labels[STOCK_PAGE_ROWS][STOCK_ROW_TEXT_BYTES];
    StockRecordingEdit drawn;
    size_t first;
    unsigned count, selected;
    int has_next;
} StockRowOptions;
/* One list is on screen at a time. Retire its binding and finish its renderer
 * before reusing this storage for the next list. */
typedef union {
    StockFieldOptions field;
    StockRowOptions rows;
} StockWidgetOptions;
int stock_menu_row_label(StockMenuContext format, const OgSizeRow *row,
                         char text[STOCK_ROW_TEXT_BYTES]);
/* SIZE_MAX opens the page containing the selection, or the first page when unmatched. */
int stock_menu_row_options(const StockCatalog *catalog, const StockRecordingEdit *edit,
                           size_t offset, StockRowOptions *options);
int stock_menu_confirm_row(const StockCatalog *catalog, StockRecordingEdit *edit,
                           StockRowOptions *options, unsigned slot, uint32_t size, StockRecordingChoice *target);

/* One queue of widget input belongs to the dialog. Initialize once to zero.
 * Close the binding before changing its option table. After a successful
 * render, including a rendered empty list, capture the returned serial with
 * each input from that presentation. An empty list accepts Cancel only.
 * A failed build or paint must leave the binding closed. */
typedef enum { STOCK_WIDGET_FIELD, STOCK_WIDGET_ROWS } StockWidgetKind;
typedef struct {
    uintptr_t serial;
    StockWidgetOptions *table;
    StockWidgetKind kind;
} StockWidgetBinding;
/* Storage for one live menu. Initialize the binding once for its event queue. */
typedef struct {
    StockCatalog catalog;
    StockRecordingEdit edit;
    StockWidgetBinding binding;
    StockWidgetOptions options;
    /* The main draft and its visible cursor survive a round trip through Proxy.
     * Both views share the same option storage and input serial. */
    StockRecordingEdit main_edit;
} StockRecordingDialog;
uintptr_t stock_menu_bind_widget(StockWidgetBinding *binding, StockWidgetKind kind, StockWidgetOptions *table);
static inline void stock_menu_unbind_widget(StockWidgetBinding *binding)
{
    binding->table = NULL;
}
typedef enum { STOCK_WIDGET_ACTIVATE, STOCK_WIDGET_CANCEL } StockWidgetAction;
/* Both SET and touch pass the ordinal and the value captured from the widget.
 * Only activating a complete row produces a target. A field choice keeps the draft open. */
int stock_menu_widget_input(StockWidgetBinding *binding, uintptr_t serial, const StockCatalog *catalog,
                            StockRecordingEdit *edit, unsigned slot, uint32_t value, StockRecordingChoice *target,
                            StockWidgetAction action);
/* Half-open bounds in the display owner's coordinate system. */
typedef struct { int16_t left, top, right, bottom; } StockMenuRect;
enum { STOCK_FOCUS = 1, STOCK_SELECTED = 2, STOCK_APPLIED = 4 };
/* An empty slot has NULL row and icons. Clear it before reporting success. */
typedef int (*StockPaintRow)(void *context, unsigned slot, const StockMenuRect *bounds,
                             const OgSizeRow *row, const uint32_t *icons, unsigned flags);
typedef struct {
    StockRecordingEdit drawn;
    OgSizeRow rows[STOCK_PAGE_ROWS];
    uint32_t icons[STOCK_PAGE_ROWS][STOCK_AXIS_COUNT];
    unsigned count;
    int has_next;
    StockMenuRect bounds;
    size_t first;
    unsigned focus;
    unsigned pressed;
    int painted;
} StockRecordingPage;

/* Return NULL for a choice with no established display label. */
const char *stock_menu_format_name(StockMenuContext format);
const char *stock_menu_label(StockMenuContext format, StockAxis axis, uint32_t key);
/* Resource for a field in Canon's recording summary. Detailed views distinguish Fine.
 * Zero means that the key has no verified icon in this format. */
uint32_t stock_menu_icon(StockMenuContext format, StockAxis axis, uint32_t key, int detailed);
/* Supply the current main catalog on Back. Retire the proxy binding and
 * return whether the main draft and its visible focus can be restored. */
int stock_menu_resume_main(StockRecordingDialog *dialog);
int stock_menu_open(const StockCatalog *catalog, StockRecordingEdit *edit);
/* Borrow the published list during this GUI generation. A rebuild or dialog
 * close invalidates the generation before any further input is processed. */
int stock_menu_open_dialog(const StockDialogRows *published, StockRecordingChoice observed,
                           uintptr_t generation, StockCatalog *catalog, StockRecordingEdit *edit);
/* Open a published list on its owning dialog. Opening or rejecting a list
 * retires previous input even when the readback and generation repeat. */
int stock_menu_begin_view(StockRecordingDialog *dialog, const StockDialogRows *published,
                          StockRecordingChoice observed, uintptr_t generation);
int stock_menu_matches(const StockRecordingEdit *edit, const OgSizeRow *row);
int stock_menu_filter(const StockCatalog *catalog, StockRecordingEdit *edit,
                      StockAxis axis, uint32_t value);
int stock_menu_select(const StockCatalog *catalog, StockRecordingEdit *edit, uint32_t id);
int stock_menu_page(const StockCatalog *catalog, const StockRecordingEdit *edit,
                    size_t offset, StockRecordingPage *page);
int stock_menu_selected_position(const StockCatalog *catalog, const StockRecordingEdit *edit,
                                 size_t *position);
/* SET and touch both identify a slot in the last rendered page. */
int stock_menu_activate_row(const StockCatalog *catalog, StockRecordingEdit *edit,
                            const StockRecordingPage *page, unsigned slot);
int stock_menu_paint_rows(StockRecordingPage *page, const StockMenuRect *bounds,
                          unsigned focus, StockPaintRow paint, void *context);
/* A dial or directional key moves one visible row. Return its absolute filtered
 * index for redraw, or SIZE_MAX at an edge or for a stale page. */
size_t stock_menu_move_focus(const StockCatalog *catalog, const StockRecordingEdit *edit,
                            StockRecordingPage *page, int forward);
/* Confirm the painted focus in a single SET event and consume a successful edit. */
int stock_menu_confirm(const StockCatalog *catalog, StockRecordingEdit *edit,
                       const StockRecordingPage *focus_page, StockRecordingChoice *target);
static inline int stock_menu_set(const StockCatalog *catalog, StockRecordingEdit *edit,
                                 const StockRecordingPage *page, StockRecordingChoice *target)
{
    return page && stock_menu_confirm(catalog,edit,page,target);
}
/* A new page, resized list, failed paint or release outside the pressed row discards the press. */
int stock_menu_touch_down(StockRecordingPage *page, int x, int y);
int stock_menu_touch_up(const StockCatalog *catalog, StockRecordingEdit *edit,
                        StockRecordingPage *page, int x, int y);
/* Consume the edit and return the requested format/size pair. The owner reads
 * both back after applying. A format change alone can leave size unmatched. */
static inline int stock_menu_apply(const StockCatalog *catalog, StockRecordingEdit *edit,
                                   StockRecordingChoice *target)
{
    return stock_menu_confirm(catalog,edit,NULL,target);
}
/* Resolve the confirmed size in the refreshed destination list. The owner
 * uses its three cursor keys when handing confirmation back to the dialog. */
const OgSizeRow *stock_menu_destination_row(const StockCatalog *catalog, StockRecordingChoice target);
static inline int stock_menu_size_available(const StockCatalog *catalog, StockRecordingChoice target)
{
    return stock_menu_destination_row(catalog,target) != NULL;
}
void stock_menu_cancel(StockRecordingEdit *edit);
#endif
