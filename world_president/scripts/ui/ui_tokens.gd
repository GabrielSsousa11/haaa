class_name UiTokens
extends RefCounted
## Design tokens of Presidential Experience 2.0 (single source of sizes).
## Units are logical pixels of the 420-wide portrait reference viewport,
## which map to roughly 1 dp on common Android phones.

# --- Typography -----------------------------------------------------------------
const DISPLAY := 30          # main title (26-32)
const PAGE_TITLE := 24       # page title (22-26)
const CARD_TITLE := 19       # card title (18-20)
const BODY := 17             # body text (16-18)
const SECONDARY := 15        # secondary text (14-16)
const MIN_TEXT := 14         # nothing relevant below this
const METRIC_MAIN := 32      # main indicators (28-36)
const METRIC_SECONDARY := 23 # secondary indicators (20-26)

# --- Touch and buttons ------------------------------------------------------------
const MIN_TOUCH := 48        # minimum touch area
const BUTTON_H := 56         # regular buttons (56-64)
const BUTTON_PRIMARY_H := 64 # primary buttons (60-72)
const ICON := 26             # icons (24-32)
const ICON_LARGE := 30
const GAP := 10              # space between buttons (8-12)

# --- Cards and layout -----------------------------------------------------------
const CARD_PADDING := 16     # internal padding (16-20)
const PAGE_MARGIN := 16
const RADIUS := 14
const RADIUS_SMALL := 10
const BOTTOM_NAV_H := 68
const HEADER_H := 64
## Width below which layouts switch to the one-column (phone portrait) form.
const COMPACT_WIDTH := 600.0
## Maximum readable width of page content on wide screens (landscape/tablet).
const CONTENT_MAX_W := 760.0

# --- Motion (ms) ------------------------------------------------------------------
const ANIM_FAST := 0.12
const ANIM_NORMAL := 0.18
const ANIM_SLOW := 0.25

## Interface scale presets (section 13): compact .. extra large.
const UI_SCALES := {"compact": 0.9, "default": 1.0, "comfortable": 1.15, "large": 1.3, "extra_large": 1.5}
