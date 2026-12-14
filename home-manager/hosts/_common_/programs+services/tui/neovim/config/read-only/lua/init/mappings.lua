--[[
 __  __                   _
|  \/  |                 (_)
| \  / | __ _ _ __  _ __  _ _ __   __ _ ___
| |\/| |/ _` | '_ \| '_ \| | '_ \ / _` / __|
| |  | | (_| | |_) | |_) | | | | | (_| \__ \
|_|  |_|\__,_| .__/| .__/|_|_| |_|\__, |___/
             | |   | |             __/ |
             |_|   |_|            |___/
--]]
vim.g.mapLeader = "\\"

local no_opts = {}
local noremap = { noremap = true }

--[[
   __  ____
  /  |/  (_)__ ____
 / /|_/ / (_-</ __/
/_/  /_/_/___/\__/
--]]

-- Do not jump snippets on tab
vim.api.nvim_set_keymap("i", "<Tab>", "<Tab>", noremap)
vim.api.nvim_set_keymap("s", "<Tab>", "<Tab>", noremap)

vim.api.nvim_set_keymap("i", "<C-S-i>", "<Cmd>!zcw fzu<CR>", noremap)

-- Make `p` in visual mode not overwrite the unnamed register by default. `P` now does that.
vim.api.nvim_set_keymap("x", "p", "P", noremap)
vim.api.nvim_set_keymap("x", "P", "p", noremap)

-- Sort selected text
vim.api.nvim_set_keymap("x", "<Leader>s", ":sort iu<CR>", no_opts)

-- Enter exmode
vim.api.nvim_set_keymap("n", "gQ", "<Cmd>exmode<CR>", noremap)

--- Restore nvim 0.12 default
vim.keymap.set("n", "<C-L>", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", {
	desc = ":help CTRL-L-default",
})

--[[
   __  ___
  /  |/  /__ ____________  ___
 / /|_/ / _ `/ __/ __/ _ \(_-<
/_/  /_/\_,_/\__/_/  \___/___/
--]]

vim.keymap.set("n", "<Leader>q", "q", noremap)

vim.keymap.set("n", "Q", function()
	local reg = vim.fn.reg_recorded()
	return reg == "" and "" or ("@" .. reg)
end, {
	desc = "Replay last macro",
	expr = true,
})

vim.keymap.set("x", "Q", function()
	if vim.fn.mode() == "V" then
		return ":normal! @" .. vim.fn.reg_recorded() .. "<CR>"
	end
	return "Q"
end, {
	desc = "Replay last macro",
	silent = true,
	expr = true,
})

--[[
   __  ___     ____  _
  /  |/  /_ __/ / /_(_)_____ _________ ___  ____
 / /|_/ / // / / __/ / __/ // / __(_-</ _ \/ __/
/_/  /_/\_,_/_/\__/_/\__/\_,_/_/ /___/\___/_/
--]]

-- NOTE: all the g@ in this section can go away once oneshot_cmdatom is gone

-- Free the "q" namespace, but restore some
vim.api.nvim_set_keymap("", "q", "<Nop>", noremap)
vim.api.nvim_set_keymap("n", "q:", "q:", noremap)
vim.api.nvim_set_keymap("n", "q/", "q/", noremap)
vim.api.nvim_set_keymap("n", "q?", "q?", noremap)

-- Toggle cursor
vim.api.nvim_set_keymap("n", "qq", "Q", noremap)
vim.api.nvim_set_keymap("v", "qq", "Q", noremap)

-- Set cursors
vim.api.nvim_set_keymap("n", "qg", [[<Cmd>lua require("plugins.multicursor").set_all()<CR>g@]], noremap)
vim.api.nvim_set_keymap("n", "qG", "zq", noremap)
vim.api.nvim_set_keymap("n", "zq", "<Nop>", noremap)

vim.api.nvim_set_keymap("v", "qg", "zq", noremap)
vim.api.nvim_set_keymap("v", "zq", "<Nop>", noremap)

vim.api.nvim_set_keymap("n", "qm", [[<Cmd>lua require("plugins.multicursor").motion_set("add")<CR>g@]], noremap)
vim.api.nvim_set_keymap("n", "qM", [[<Cmd>lua require("plugins.multicursor").motion_set("del")<CR>g@]], noremap)

vim.api.nvim_set_keymap("n", "qj", "qmj", no_opts)
vim.api.nvim_set_keymap("n", "qk", "qmk", no_opts)
vim.api.nvim_set_keymap("n", "qJ", "qMj", no_opts)
vim.api.nvim_set_keymap("n", "qK", "qMk", no_opts)

-- Navigate cursors
vim.api.nvim_set_keymap("n", "qn", "]C", noremap)
vim.api.nvim_set_keymap("n", "]C", "<Nop>", noremap)

vim.api.nvim_set_keymap("n", "qN", "[C", noremap)
vim.api.nvim_set_keymap("n", "[C", "<Nop>", noremap)

vim.api.nvim_set_keymap("n", "qo", [[<Cmd>lua require("plugins.multicursor").wrap_vertical()<CR>g@]], noremap)

-- Toggle follow mode
vim.api.nvim_set_keymap("n", "qf", "q=", noremap)
vim.api.nvim_set_keymap("n", "q=", "<Nop>", noremap)

-- Clear cursors
vim.api.nvim_set_keymap("n", "<Esc>", "", {
	desc = "Clear cursors",
	callback = function()
		local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
		vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
	end,
})

-- Restore cursors
vim.api.nvim_set_keymap("n", "gQ", "<Nop>", noremap)
vim.api.nvim_set_keymap("n", "gq", "gQ", noremap)

--[[
   ____              _
  / __/__  ___ _____(_)__  ___ _
 _\ \/ _ \/ _ `/ __/ / _ \/ _ `/
/___/ .__/\_,_/\__/_/_//_/\_, /
   /_/                   /___/
--]]

vim.api.nvim_set_keymap("n", "<Leader><C-v>", "<Cmd>TogglePaste<CR>", {})

-- Reset kerning
vim.api.nvim_set_keymap("", "<Leader>rk", "kJi<C-m><Esc>", noremap)

-- Copy to clipboard
vim.api.nvim_set_keymap("n", "<Leader>%", "<Cmd>%y+<CR>", noremap)
vim.api.nvim_set_keymap("n", "<Leader>Y", '"+y$', noremap)
vim.keymap.set({ "x", "n" }, "<Leader>y", '"+y')

-- Move lines visually rather than logically
vim.api.nvim_set_keymap("", "<C-j>", "gj", noremap)
vim.api.nvim_set_keymap("", "<C-k>", "gk", noremap)

-- insert with space before
vim.api.nvim_set_keymap("n", "<A-S-i>", "", {
	callback = function()
		vim.api.nvim_input("I<Space><Left>")
	end,
})

vim.api.nvim_set_keymap("n", "<A-i>", "", {
	callback = function()
		vim.api.nvim_input("i<Space><Left>")
	end,
})

-- Toggle concealing
vim.api.nvim_set_keymap("n", "<Leader>c", "<Cmd>ToggleWinConcealLevel<CR>", {})

--[[
  ____       __  _
 / __ \___  / /_(_)__  ___  ___
/ /_/ / _ \/ __/ / _ \/ _ \(_-<
\____/ .__/\__/_/\___/_//_/___/
    /_/
--]]

-- Toggle linewrap
vim.api.nvim_set_keymap("n", "<Leader>l", "<Cmd>ToggleWinWrap<CR>", {})

-- Toggle Spellcheck
vim.api.nvim_set_keymap("n", "<Leader>s", "<Cmd>ToggleWinSpell<CR>", {})

--[[
 _      ___         __
| | /| / (_)__  ___/ /__ _    _____
| |/ |/ / / _ \/ _  / _ \ |/|/ (_-<
|__/|__/_/_//_/\_,_/\___/__,__/___/
--]]

-- close window
vim.api.nvim_set_keymap("n", "<A-q>", "<Cmd>quit<CR>", no_opts)

-- Location list
vim.api.nvim_set_keymap("n", "<A-w>l", "<Cmd>lwindow<CR>", no_opts)

-- Quickfix Window
vim.api.nvim_set_keymap("n", "<A-w>q", "<Cmd>cwindow<CR>", no_opts)

-- switch between windows, preserving size
vim.api.nvim_set_keymap("n", "<A-h>", "<C-w><Left>", noremap)
vim.api.nvim_set_keymap("n", "<A-l>", "<C-w><Right>", noremap)
vim.api.nvim_set_keymap("n", "<A-k>", "<C-w><Up>", noremap)
vim.api.nvim_set_keymap("n", "<A-j>", "<C-w><Down>", noremap)

-- switch between windows, maximizing them
vim.api.nvim_set_keymap("n", "<Leader><A-h>", "<C-w><Left><Cmd>vertical resize<CR>", noremap)
vim.api.nvim_set_keymap("n", "<Leader><A-j>", "<C-w><Down><Cmd>horizontal resize<CR>", noremap)
vim.api.nvim_set_keymap("n", "<Leader><A-k>", "<C-w><Up><Cmd>horizontal resize<CR>", noremap)
vim.api.nvim_set_keymap("n", "<Leader><A-l>", "<C-w><Right><Cmd>vertical resize<CR>", noremap)

-- reset split size
vim.api.nvim_set_keymap("n", "<A-0>", "<C-w>=", noremap)

-- Buffers
vim.api.nvim_set_keymap("n", "[B", "<Cmd>bfirst<CR>", no_opts)
vim.api.nvim_set_keymap("n", "[b", "<Cmd>bprevious<CR>", no_opts)
vim.api.nvim_set_keymap("n", "]b", "<Cmd>bnext<CR>", no_opts)
vim.api.nvim_set_keymap("n", "]B", "<Cmd>blast<CR>", no_opts)

-- Tabs
vim.api.nvim_set_keymap("n", "[T", "<Cmd>tabfirst<CR>", no_opts)
vim.api.nvim_set_keymap("n", "[t", "<Cmd>tabprevious<CR>", no_opts)
vim.api.nvim_set_keymap("n", "]T", "<Cmd>tablast<CR>:", no_opts)
vim.api.nvim_set_keymap("n", "]t", "<Cmd>tabnext<CR>", no_opts)

-- Viewport
do
	local center = "zszH"
	vim.api.nvim_set_keymap("n", "<Leader>zm", center, noremap)
	vim.api.nvim_set_keymap("n", "<Leader>zz", "zz" .. center, noremap)
end

-- Conflict markers

do
	local pattern = [[\v^[<|>]{7}\s.*$]]

	local modes = { "n", "x", "o" }

	vim.keymap.set(modes, "[X", "<Cmd>Jfirst " .. pattern .. "<CR>")
	vim.keymap.set(modes, "[x", "<Cmd>Jprevious " .. pattern .. "<CR>")
	vim.keymap.set(modes, "]x", "<Cmd>Jnext " .. pattern .. "<CR>")
	vim.keymap.set(modes, "]X", "<Cmd>Jlast " .. pattern .. "<CR>")

	vim.keymap.set(modes, "<A-w>x", "<Cmd>Jqflist " .. pattern .. "<CR>")
	vim.keymap.set(modes, "<A-w><A-x>", "<Cmd>Jloclist " .. pattern .. "<CR>")
end

-- I hate how de/indenting up moves my cursor

do
	local group = vim.api.nvim_create_augroup("config.indent_helper", { clear = true })

	---handle an indent operator, and then restore the cursor to it's old position
	---@param char '<'|'>'
	local function handle_indent(char)
		local view = vim.fn.winsaveview()

		local buf = vim.api.nvim_get_current_buf()
		local win = vim.api.nvim_get_current_win()

		vim.api.nvim_feedkeys(char, "nt", false)
		vim.api.nvim_create_autocmd("ModeChanged", {
			desc = "Restore cursor position after de/indent",
			group = group,
			buffer = buf,
			callback = function(ev)
				if not ev.match:find(":n$") then
					return
				end

				-- reset the window view
				vim.fn.winrestview(view)

				-- move the cursor by the amount of the offset
				-- the offset amount depends on whether tabs are used
				local offset = 1
				if vim.api.nvim_get_option_value("expandtab", { buf = buf }) then
					offset = vim.api.nvim_get_option_value("shiftwidth", { buf = buf })
					if offset == 0 then -- the 'shiftwidth' option equals tabstop when 0
						offset = vim.api.nvim_get_option_value("tabstop", { buf = buf })
					end
				end

				local cursor = vim.api.nvim_win_get_cursor(win)
				if char == "<" then -- de-indent
					cursor[2] = math.max(0, cursor[2] - offset)
				else -- indent
					cursor[2] = cursor[2] + offset
				end

				-- offset cursor
				vim.api.nvim_win_set_cursor(win, cursor)

				return true
			end,
		})
	end

	-- vim.api.nvim_create_autocmd("CmdAtom", {
	-- })

	vim.api.nvim_set_keymap("n", "<", "", {
		desc = "Wrap built-in '<' to restore cursor position",
		callback = function()
			handle_indent("<")
		end,
	})

	vim.api.nvim_set_keymap("n", ">", "", {
		desc = "Wrap built-in '>' to restore cursor position",
		callback = function()
			handle_indent(">")
		end,
	})
end
