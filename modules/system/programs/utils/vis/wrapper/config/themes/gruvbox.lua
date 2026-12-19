-- Gruvbox dark; STYLE_DEFAULT has no back colour so the terminal background shows through
local lexers = vis.lexers

local fg, red, green, yellow = "#ebdbb2", "#fb4934", "#b8bb26", "#fabd2f"
local blue, purple, aqua, orange = "#83a598", "#d3869b", "#8ec07c", "#fe8019"
local gray, bg1, bg2 = "#928374", "#3c3836", "#504945"

lexers.STYLE_DEFAULT = "fore:" .. fg
lexers.STYLE_NOTHING = ""
lexers.STYLE_ATTRIBUTE = "fore:" .. yellow
lexers.STYLE_CLASS = "fore:" .. yellow
lexers.STYLE_COMMENT = "fore:" .. gray .. ",italics"
lexers.STYLE_CONSTANT = "fore:" .. purple
lexers.STYLE_DEFINITION = "fore:" .. aqua
lexers.STYLE_ERROR = "fore:" .. red
lexers.STYLE_FUNCTION = "fore:" .. green
lexers.STYLE_HEADING = "fore:" .. yellow .. ",bold"
lexers.STYLE_KEYWORD = "fore:" .. red
lexers.STYLE_LABEL = "fore:" .. aqua
lexers.STYLE_NUMBER = "fore:" .. purple
lexers.STYLE_OPERATOR = "fore:" .. orange
lexers.STYLE_REGEX = "fore:" .. green
lexers.STYLE_STRING = "fore:" .. green
lexers.STYLE_PREPROCESSOR = "fore:" .. aqua
lexers.STYLE_TAG = "fore:" .. aqua
lexers.STYLE_TYPE = "fore:" .. yellow
lexers.STYLE_VARIABLE = "fore:" .. blue
lexers.STYLE_WHITESPACE = ""
lexers.STYLE_EMBEDDED = "fore:" .. aqua
lexers.STYLE_IDENTIFIER = "fore:" .. fg

lexers.STYLE_LINENUMBER = "fore:" .. gray
lexers.STYLE_LINENUMBER_CURSOR = "fore:" .. yellow
lexers.STYLE_CURSOR = "back:" .. fg .. ",fore:#282828"
lexers.STYLE_CURSOR_PRIMARY = "back:" .. yellow .. ",fore:#282828"
lexers.STYLE_CURSOR_LINE = "back:" .. bg1
lexers.STYLE_COLOR_COLUMN = "back:" .. bg1
lexers.STYLE_SELECTION = "back:" .. bg2
lexers.STYLE_STATUS = "back:" .. bg2 .. ",fore:" .. fg
lexers.STYLE_STATUS_FOCUSED = "back:" .. yellow .. ",fore:#282828"
lexers.STYLE_SEPARATOR = "fore:" .. gray
lexers.STYLE_INFO = "fore:" .. aqua
lexers.STYLE_EOF = "fore:" .. bg2
