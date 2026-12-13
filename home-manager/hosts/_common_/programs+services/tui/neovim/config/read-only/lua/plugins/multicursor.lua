local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")

---@param win integer
---@return vim.Pos pos
---@return integer virtcol
---@return integer virtcolwant
local function getcurpos(win, buf)
	local _, lnum, col, _, virtcolwant = unpack(vim.fn.getcurpos(win))
	local virtcol = vim.fn.virtcol(".") ---@cast virtcol integer

	if virtcolwant == 2147483647 then
		local v = vim.fn.virtcol({ lnum, "$" }) ---@cast v integer
		virtcolwant = v
	end

	return vim.pos(buf, lnum - 1, col - 1), virtcol, virtcolwant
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
	vim.api.nvim_feedkeys(k, mode, true)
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

---@class iron-e.Multicursor
local Multicursor = {}

--- TODO: custom operator???
---@param action 'add'|'del'
---@param motion string
function Multicursor.motion_set(action, motion)
	local win, buf = get_ctx()

	local action_fn
	if action == "add" then
		action_fn = Cursor.add_at
	else
		---@param pos vim.Pos
		function action_fn(pos)
			Cursor.del_in(vim.range(pos, pos))
		end
	end

	with_follow(false, function()
		local pos, virtcol, virtcolwant = getcurpos(win, buf)

		local count = vim.api.nvim_get_vvar("count1")
		for _ = 1, count do
			local has_mark = Cursor.exists_at(pos)
			if has_mark then -- add a mark where we move
				normal(motion)
				pos, virtcol, virtcolwant = getcurpos(win, buf)

				if virtcol == virtcolwant then
					action_fn(pos)
				end
			else -- add a mark and then move
				if virtcol == virtcolwant then
					action_fn(pos)
				end

				normal(motion)
				pos, virtcol, virtcolwant = getcurpos(win, buf)
			end
		end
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

return Multicursor
