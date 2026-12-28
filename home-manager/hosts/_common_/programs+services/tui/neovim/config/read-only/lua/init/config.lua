--[[
 __  __ _             _____             __ _
|  \/  (_)           / ____|           / _(_)
| \  / |_ ___  ___  | |     ___  _ __ | |_ _  __ _
| |\/| | / __|/ __| | |    / _ \| '_ \|  _| |/ _` |
| |  | | \__ \ (__  | |___| (_) | | | | | | | (_| |
|_|  |_|_|___/\___|  \_____\___/|_| |_|_| |_|\__, |
                                              __/ |
                                             |___/
--]]

--- @type vim.api.keyset.option
local append = { operation = "append" }

--- @type vim.api.keyset.option
local remove = { operation = "remove" }

vim.api.nvim_set_option_value("background", "dark") -- Use a dark background
vim.api.nvim_set_option_value("breakindent", true) -- Preserve tabs when wrapping lines.
vim.api.nvim_set_option_value("cindent", true) -- More intelligent 'autoindent'
vim.api.nvim_set_option_value("cinkeys", { "0#" }, remove) -- NOTE: add this back to fts that need it
vim.api.nvim_set_option_value("cinoptions", { "#-1", "(s", ")1000", "C1", "i0", "j1", "J1", "l1", "L1", "m1" })
vim.api.nvim_set_option_value("completeopt", { "menuone", "noinsert", "noselect" }) -- Completion visual settings
vim.api.nvim_set_option_value("concealcursor", "nc") -- Don't unconceal in normal or command mode
vim.api.nvim_set_option_value("cursorline", true) -- Highlight current line
vim.api.nvim_set_option_value("diffopt", { "algorithm:histogram" }, append) -- better algorithm
vim.api.nvim_set_option_value("exrc", true) -- Allow project-local config
vim.api.nvim_set_option_value("fillchars", { fold = " ", msgsep = "▔" }, append) -- Set folds to not trail dots
vim.api.nvim_set_option_value("foldlevelstart", 99) -- starting fold level
vim.api.nvim_set_option_value("foldmethod", "indent") -- Set folding to occur from a marker
vim.api.nvim_set_option_value("foldtext", NeatFoldText) -- Set text of folds
vim.api.nvim_set_option_value("formatoptions", "ro", append)
vim.api.nvim_set_option_value("ignorecase", true) -- Case insensitive search by default
vim.api.nvim_set_option_value("inccommand", "split") -- Show regular expression previews in a split
vim.api.nvim_set_option_value("laststatus", 3) -- Only show a statusline at the bottom of the screen
vim.api.nvim_set_option_value("lazyredraw", true) -- Redraw screen less often
vim.api.nvim_set_option_value("linebreak", true) -- Break lines at whole words
vim.api.nvim_set_option_value("modeline", false) -- TODO: re-enable once :trust is added for modelines
vim.api.nvim_set_option_value("number", true) -- Show the current line number
vim.api.nvim_set_option_value("pumborder", "rounded") -- Use rounded borders
vim.api.nvim_set_option_value("relativenumber", true) -- Line numbers relative to current line
vim.api.nvim_set_option_value("shiftwidth", 0) -- Use tabstop
vim.api.nvim_set_option_value("showmode", false) -- Don't show the mode name under the statusline
vim.api.nvim_set_option_value("showtabline", 0) -- Don't show the tabline until tabline plugins load
vim.api.nvim_set_option_value("smartcase", true) -- Case sensitive when a capital is provided
vim.api.nvim_set_option_value("smoothscroll", true) -- Scroll virtual lines, not logical lines
vim.api.nvim_set_option_value("softtabstop", -1) -- Use shiftwidth
vim.api.nvim_set_option_value("spell", true) -- Check spelling
vim.api.nvim_set_option_value("splitbelow", true) -- Splits open below
vim.api.nvim_set_option_value("splitright", true) -- Splits open to the right
vim.api.nvim_set_option_value("tabstop", 3) -- How many spaces a tab is worth
vim.api.nvim_set_option_value("termguicolors", true) -- Set color mode
vim.api.nvim_set_option_value("undodir", vim.fn.stdpath("state") .. "/undodir") -- Put undo history in the state dir
vim.api.nvim_set_option_value("undofile", true) -- Persist undo history
vim.api.nvim_set_option_value("visualbell", true) -- Disable beeping
vim.api.nvim_set_option_value(
	"wildignore",
	{ "*.bak", "*.cache", "*/.git/**/*", "*.min.*", "*/node_modules/**/*", "*.pyc", "*.swp" }
)
vim.api.nvim_set_option_value("wildignorecase", true) -- Ignore case for command completions
vim.api.nvim_set_option_value("wildmode", { "longest:full", "full" }) -- Command completion mode
vim.api.nvim_set_option_value("winborder", "rounded") -- Use rounded borders

-- yes, this is an autocmd. no, it is not in the autocmds file.
-- i think this is an autocmd about applying my config, so it's probably best to keep it here
local group = vim.api.nvim_create_augroup("config.options", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
	desc = "Prevent ftplugins from overwriting 'iskeyword'",
	group = group,
	command = [[set iskeyword=@,48-57,_,192-255]],
})

-- WARN: Providers (MUST be `0`, not `false`)
vim.api.nvim_set_var("loaded_node_provider", 0) -- disable JavaScript
vim.api.nvim_set_var("loaded_perl_provider", 0) -- disable Perl
vim.api.nvim_set_var("loaded_python3_provider", 0) -- disable Python 3
vim.api.nvim_set_var("loaded_ruby_provider", 0) -- disable Ruby

vim.api.nvim_set_var("markdown_recommended_style", 0) -- disable markdown ftplugin screw
