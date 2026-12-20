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

-- g, and g; should work like , and ;
vim.api.nvim_set_keymap("n", "g,", "g;", noremap)
vim.api.nvim_set_keymap("n", "g;", "g,", noremap)

-- Make `p` in visual mode not overwrite the unnamed register by default. `P` now does that.
vim.api.nvim_set_keymap("x", "p", "P", noremap)
vim.api.nvim_set_keymap("x", "P", "p", noremap)

-- Sort selected text
vim.api.nvim_set_keymap("x", "<Leader>s", ":sort iu<CR>", no_opts)

-- Enter exmode
vim.api.nvim_set_keymap("n", "gQ", "<Cmd>exmode<CR>", noremap)

--- Restore nvim 0.12 default
vim.api.nvim_set_keymap("n", "<C-L>", "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>", {
	desc = ":help CTRL-L-default",
	noremap = true,
})

vim.api.nvim_set_keymap("n", "<C-i>", "<Tab>", noremap)

vim.api.nvim_set_keymap("n", "<Leader>%", "", {
	callback = function()
		local win = vim.api.nvim_get_current_win()
		local buf = vim.api.nvim_win_get_buf(win)

		local row, col = unpack(vim.api.nvim_win_get_cursor(win))
		row = row - 1

		local text = vim.api.nvim_buf_get_text(buf, row, col, row, col + 1)[1]

		local replacement
		if text == "" then
			return
		elseif text == "%" then
			text = vim.api.nvim_buf_get_text(buf, row, col, row, col + 3)[1]
			replacement = PctDec(text)
		else
			replacement = PctEnc(text)
		end

		vim.api.nvim_buf_set_text(buf, row, col, row, col + vim.api.nvim_strwidth(text), replacement)
	end,
})

--[[
   __  ___
  /  |/  /__ ____________  ___
 / /|_/ / _ `/ __/ __/ _ \(_-<
/_/  /_/\_,_/\__/_/  \___/___/
--]]

vim.api.nvim_set_keymap("n", "<Leader>q", "q", noremap)

vim.api.nvim_set_keymap("n", "Q", "", {
	desc = "Replay last macro",
	expr = true,
	callback = function()
		local reg = vim.fn.reg_recorded()
		return reg == "" and "" or ("@" .. reg)
	end,
})

vim.api.nvim_set_keymap("x", "Q", "", {
	desc = "Replay last macro",
	silent = true,
	expr = true,
	callback = function()
		if vim.fn.mode() == "V" then
			return ":normal! @" .. vim.fn.reg_recorded() .. "<CR>"
		end
		return "Q"
	end,
})

do
	---@param last vim.event.cmdatom.data?
	local function replay_count(last)
		local count = vim.api.nvim_get_vvar("count1")
		vim.schedule(function() -- CmdAtom is deferred
			if last then
				for _ = 1, count do
					require("plugins.multicursor").replay(last, false)
				end
			end
		end)
	end

	do
		local keybind = "<C-.>"
		local keycode = vim.api.nvim_replace_termcodes(keybind, true, true, true)

		local last --- @type vim.event.cmdatom.data?
		vim.api.nvim_create_autocmd("CmdAtom", {
			pattern = { "excmd", "mapping", "normal", "operator", "visual" },
			callback = function(ev)
				-- Skip this mapping itself, and cmdwin edits.
				local data = ev.data ---@type vim.event.cmdatom.data
				local undoseq = data.undoseq or 0
				local maxseq = vim.b[ev.buf].maxseq or 0
				local is_redo_or_undo = data.changed and undoseq <= maxseq
				vim.api.nvim_buf_set_var(0, "maxseq", math.max(maxseq, undoseq))

				if
					data.changed
					or is_redo_or_undo
					or data.lhs == keycode
					or data.lhs == "."
					or vim.fn.getcmdwintype() ~= ""
				then
					return
				end

				last = data
			end,
		})

		vim.api.nvim_set_keymap("n", keybind, "", {
			callback = function()
				replay_count(last)
			end,
		})
	end

	do -- repeat any motion!!
		local mapping_lhs = "<Tab>"

		local last ---@type vim.event.cmdatom.data?
		vim.api.nvim_create_autocmd("CmdAtom", {
			callback = function(ev)
				local motion = ev.data.moved or ev.match == "motion"
				if motion and not (ev.data.changed or ev.data.lhs == mapping_lhs) then
					last = ev.data
				end
			end,
		})

		vim.api.nvim_set_keymap("n", mapping_lhs, "", {
			callback = function()
				replay_count(last)
			end,
		})

		vim.api.nvim_set_keymap("o", mapping_lhs, "", {
			expr = true,
			callback = function()
				-- CmdAtom is deferred; schedule the replay, in case "," follows a motion.
				vim.schedule(function()
					if not last then
						return
					end

					local operator = vim.keycode(vim.api.nvim_get_vvar("operator"))
					local prevcount = vim.api.nvim_get_vvar("prevcount")
					if prevcount > 0 then
						operator = prevcount .. operator
					end

					local register = vim.api.nvim_get_vvar("register")
					if register ~= '"' then
						operator = '"' .. register .. operator
					end

					vim.api.nvim_feedkeys(operator, "n", false)
					require("plugins.multicursor").replay(last, false)
				end)

				return "<Nop>"
			end,
		})
	end
end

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
vim.api.nvim_set_keymap("x", "qq", "Q", noremap)

-- Set cursors
vim.api.nvim_set_keymap("n", "qg", [[<Cmd>lua require("plugins.multicursor").set_all()<CR>g@]], noremap)
vim.api.nvim_set_keymap("n", "qG", "zq", noremap)
vim.api.nvim_set_keymap("n", "zq", "<Nop>", noremap)

vim.api.nvim_set_keymap("x", "qg", "zq", noremap)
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

vim.api.nvim_set_keymap("n", "qo", [[<Cmd>lua require("plugins.multicursor").wrap_vertical()<CR>]], noremap)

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

--[[
   __  ___     __  _
  /  |/  /__  / /_(_)__  ___  ___
 / /|_/ / _ \/ __/ / _ \/ _ \(_-<
/_/  /_/\___/\__/_/\___/_//_/___/
--]]

local nxo = { "n", "x", "o" }

do -- Conflict markers
	local pattern = [[\v^[<|>]{7}\s.*$]]

	for _, mode in ipairs(nxo) do
		vim.api.nvim_set_keymap(mode, "[X", "<Cmd>Jfirst " .. pattern .. "<CR>")
		vim.api.nvim_set_keymap(mode, "[x", "<Cmd>Jprevious " .. pattern .. "<CR>")
		vim.api.nvim_set_keymap(mode, "]x", "<Cmd>Jnext " .. pattern .. "<CR>")
		vim.api.nvim_set_keymap(mode, "]X", "<Cmd>Jlast " .. pattern .. "<CR>")

		vim.api.nvim_set_keymap(mode, "<A-w>x", "<Cmd>Jqflist " .. pattern .. "<CR>")
		vim.api.nvim_set_keymap(mode, "<A-w><A-x>", "<Cmd>Jloclist " .. pattern .. "<CR>")
	end
end

do
	local rhs = [[v:count == 0 ? "$" : "\<Esc>" . v:operator . (v:count + 1) . "$"]]
	vim.api.nvim_set_keymap("o", "$", rhs, { expr = true, noremap = true })
end

for _, mode in ipairs({ "n", "x" }) do
	vim.api.nvim_set_keymap(mode, "$", [[v:count == 0 ? "$" : "j$"]], { expr = true, noremap = true })
end

vim.api.nvim_set_keymap("", "_", [[v:count == 0 ? "_" : "+"]], { expr = true, noremap = true })

--[[
 ______              _           __
/_  __/__ ______ _  (_)__  ___ _/ /
 / / / -_) __/  ' \/ / _ \/ _ `/ /
/_/  \__/_/ /_/_/_/_/_//_/\_,_/_/
--]]

vim.api.nvim_set_keymap("t", "<C-Esc>", "<C-Bslash><C-n>", noremap)
