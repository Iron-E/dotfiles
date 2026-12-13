if vim.g.loaded_iron_e_multicursor then
	return
end

vim.g.loaded_iron_e_multicursor = true

---------------------------------------------------------

for _, action in ipairs({ "add", "del" }) do
	vim.api.nvim_set_keymap("n", "<Plug>(iron-e.multicursor.motion_" .. action .. ")", "", {
		callback = function()
			require("plugins.multicursor").motion_set(action)
		end,
	})
end

vim.api.nvim_set_keymap("n", "<Plug>(iron-e.multicursor.set_all)", "", {
	callback = function()
		require("plugins.multicursor").set_all()
	end,
})

vim.api.nvim_set_keymap("n", "<Plug>(iron-e.multicursor.wrap_vertical)", "", {
	callback = function()
		require("plugins.multicursor").wrap_vertical()
	end,
})
