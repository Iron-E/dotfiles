if vim.g.loaded_iron_e_multicursor then
	return
end

vim.g.loaded_iron_e_multicursor = true

---------------------------------------------------------

for _, action in ipairs({ "add", "del" }) do
	for direction, motion in pairs({ down = "j", up = "k" }) do
		vim.api.nvim_set_keymap("n", "<Plug>(iron-e.multicursor." .. action .. "_" .. direction .. ")", "", {
			callback = function()
				require("plugins.multicursor").motion_set(action, motion)
			end,
		})
	end
end

vim.api.nvim_set_keymap("n", "<Plug>(iron-e.multicursor.wrap_vertical)", "", {
	callback = function()
		require("plugins.multicursor").wrap_vertical()
	end,
})
