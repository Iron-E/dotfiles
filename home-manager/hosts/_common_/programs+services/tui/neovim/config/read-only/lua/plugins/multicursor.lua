local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
local augroup = vim.api.nvim_create_augroup("config.multicursor")

---@param win integer
---@return vim.Pos pos
---@return boolean truncated
local function getcurpos(win, buf)
	local _, lnum, col, _, virtcolwant = unpack(vim.fn.getcurpos(win))
	local virtcol = vim.fn.virtcol(".") ---@cast virtcol integer

	if virtcolwant == 2147483647 then
		local v = vim.fn.virtcol({ lnum, "$" }) ---@cast v integer
		virtcolwant = v
	end

	return vim.pos(buf, lnum - 1, col - 1), virtcol ~= virtcolwant
end

---@param value boolean
---@param fn fun()
local function with_follow(value, fn)
	local follow = vim.api.nvim_get_option_value("follow", {})
	vim.api.nvim_set_option_value("follow", value, {})

	local ok, err = pcall(fn)
	if not ok then
		vim.notify(err, vim.log.levels.ERROR, {})
	end

	vim.api.nvim_set_option_value("follow", follow, {})
end

---@param keys string
---@param flush? boolean
local function normal(keys, flush)
	local mode = "nx"
	if flush == false then
		mode = "n"
	end

	local k = vim.api.nvim_replace_termcodes(keys, true, false, true)
	vim.api.nvim_feedkeys(k, mode, false)
end

---@param data {keys: string}|{lhs: string}
local function replay(data, flush)
	local keys, mode = data.keys, "n"
	if data.keys == nil then
		keys, mode = data.lhs, "m"
	end

	if flush ~= false then
		mode = mode .. "x"
	end

	vim.api.nvim_feedkeys(keys, mode, false)
end

---@class iron-e.multicursor.Cursor
local Cursor = {}

---@param range vim.Range
---@param limit? integer
---@return vim.api.keyset.get_extmark_item[]
function Cursor.all_in(range, limit)
	local start_row, start_col, end_row, end_col = range:to_extmark()
	return vim.api.nvim_buf_get_extmarks(
		range.buf,
		mc_ns,
		{ start_row, start_col },
		{ end_row, end_col },
		{ limit = limit }
	)
end

---@param pos vim.Pos
---@return boolean
function Cursor.exists_at(pos)
	return #Cursor.all_in(vim.range(pos, pos), 1) ~= 0
end

---@param pos vim.Pos
function Cursor.add_at(pos)
	local row, col = pos:to_extmark()
	vim.api.nvim_buf_set_extmark(pos.buf, mc_ns, row, col, {})
end

---@param range vim.Range
---@return boolean
function Cursor.del_in(range)
	local marks = Cursor.all_in(range)
	for _, mark in ipairs(marks) do
		vim.api.nvim_buf_del_extmark(range.buf, mc_ns, mark[1])
	end

	return #marks ~= 0
end

--------------------------------------------------------------------------------

---@return integer win
---@return integer buf
local function get_ctx()
	local win = vim.api.nvim_get_current_win()
	local buf = vim.api.nvim_win_get_buf(win)
	return win, buf
end

---Hack to ensure the next cmdatom event is always for the key pressed after a mapping.
---Should be unnecessary after v:motion is added.
---@param buf any
---@param desc any
---@param cb any
local function register_cmdatom(buf, desc, cb)
	local ignored_mapping = false

	--- @param ev vim.api.keyset.create_autocmd.callback_args
	local function real_cb(ev)
		local data = ev.data --- @type vim.event.cmdatom.data
		if data.lhs == "\27" then -- cut early if user presses esc
			return true
		elseif data.type == "mapping" and not ignored_mapping then -- ignore the mapping that the user used to invoke this fn
			ignored_mapping = true
			return
		end

		local motion = data.moved or ev.match == "motion"
		if motion and not data.changed then
			local ok, err = pcall(cb, ev)
			if not ok then
				vim.notify(err, vim.log.levels.ERROR, {})
			end
		end

		return true
	end

	vim.api.nvim_create_autocmd("CmdAtom", {
		group = augroup,
		desc = desc,
		buffer = buf,
		callback = real_cb,
	})
end

---@class iron-e.Multicursor
local Multicursor = {}

--- TODO: custom operator???
---@param action 'add'|'del'
Multicursor.motion_set = function(action)
	local win, buf = get_ctx()
	local count = vim.api.nvim_get_vvar("count1")
	vim.notify(vim.inspect({ count = count }), vim.log.levels.INFO)

	local action_fn
	if action == "add" then
		action_fn = Cursor.add_at
	else
		---@param pos vim.Pos
		function action_fn(pos)
			Cursor.del_in(vim.range(pos, pos))
		end
	end

	local pos_before, truncated_before = getcurpos(win, buf)

	register_cmdatom(buf, "Determine motion", function(ev)
		local data = ev.data --- @type vim.event.cmdatom.data
		with_follow(false, function()
			local pos, truncated = getcurpos(win, buf)

			-- Step 1. we just moved due to the motion that the user pressed, so we have to determine
			--         whether we have to add anything to where they came from or where we are
			local had_mark = Cursor.exists_at(pos_before)
			if not truncated_before then
				if had_mark and not truncated then
					action_fn(pos)
				else
					action_fn(pos_before)
				end
			end

			--- Step 2. repeat step 1 N times
			for _ = 2, count do
				local has_mark = Cursor.exists_at(pos)
				if has_mark then -- add a mark where we move
					replay(data)
					pos, truncated = getcurpos(win, buf)

					if not truncated then
						action_fn(pos)
					end
				else -- add a mark and then move
					if not truncated then
						action_fn(pos)
					end

					replay(data)
					pos, truncated = getcurpos(win, buf)
				end
			end
		end)
	end)
end

function Multicursor.wrap_vertical()
	local win, buf = get_ctx()

	local range = vim.range.extmark(buf, 0, 0, -1, -1)
	local marks = Cursor.all_in(range, 1)
	if #marks == 0 then
		return
	end

	local _, mcursor_row, mcursor_col, _ = unpack(marks[1])

	local cursor_row, cursor_col = unpack(vim.api.nvim_win_get_cursor(win))
	cursor_row = cursor_row - 1

	if mcursor_row == cursor_row and mcursor_col == cursor_col then
		range = vim.range.extmark(buf, -1, -1, 0, 0)
		marks = Cursor.all_in(range, 1)
		if #marks == 0 then
			return
		end

		_, mcursor_row, mcursor_col, _ = unpack(marks[1])
	end

	cursor_row, cursor_col = mcursor_row + 1, mcursor_col

	vim.api.nvim_win_set_cursor(win, { cursor_row, cursor_col })
end

function Multicursor.set_all()
	local win, buf = get_ctx()
	local view = vim.fn.winsaveview()

	register_cmdatom(buf, "Determine action", function(ev)
		local data = ev.data --- @type vim.event.cmdatom.data
		-- A naive approach is to simply move the cursor to the top of the buffer,
		-- and then replay the motion. This will produce unexpected results for e.g. `*`,
		-- since the word that the cursor is on at (1,0) is different than before.
		--
		-- Instead, we can do something clever: temporarily copy the line we're on to
		-- the top of the buffer, run the motion from there, erase it, and then restore
		-- the win view. This causes a little jitter, but is closer to what we want.

		local line = vim.api.nvim_buf_get_lines(buf, view.lnum - 1, view.lnum, true)
		vim.api.nvim_buf_set_lines(buf, 0, 0, true, line)
		vim.api.nvim_win_set_cursor(win, { 1, view.col })

		normal("zq", false)
		replay(data)

		Cursor.del_in(vim.range(buf, 0, 0, 0, -1))
		vim.api.nvim_buf_set_lines(buf, 0, 1, true, "")
		vim.fn.winrestview(view)
	end)
end

return Multicursor
