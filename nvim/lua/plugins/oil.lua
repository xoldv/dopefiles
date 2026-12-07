vim.pack.add({
	{ src = "https://github.com/stevearc/oil.nvim" },
})

-- directory nvim was started in, used by the "g." mapping
local start_dir = vim.fn.getcwd()

-- winbar (used only by oil) looks like the float title: same color, not bold
vim.api.nvim_set_hl(0, "WinBar", { link = "FloatTitle" })
vim.api.nvim_set_hl(0, "WinBarNC", { link = "FloatTitle" })

local oil = require("oil")
oil.setup({
	default_file_explorer = true,
	columns = {},
	win_options = {
		winbar = " %{fnamemodify(v:lua.require'oil'.get_current_dir(), ':~')}",
	},
	delete_to_trash = true,
	watch_for_changes = true,
	view_options = {
		is_hidden_file = function(name)
			return vim.startswith(name, ".") or name == "node_modules"
		end,
		is_always_hidden = function(name)
			return name == ".DS_Store" or name == ".."
		end,
	},
	float = {
		border = "single",
	},
	confirmation = {
		border = "single",
	},
	keymaps = {
		-- ranger-like navigation
		["<BS>"] = { "actions.parent", mode = "n" },
		["H"] = { "actions.toggle_hidden", mode = "n" },
		["."] = { "actions.cd", mode = "n" },
		["g."] = {
			desc = "Reset root to start dir",
			mode = "n",
			callback = function()
				vim.cmd.cd(vim.fn.fnameescape(start_dir))
				oil.open(start_dir)
			end,
		},
		-- same as the global fzf maps, but scoped to the current oil directory
		["<leader>ff"] = {
			desc = "FZF Files (oil dir)",
			mode = "n",
			callback = function()
				require("fzf-lua").files({ cwd = oil.get_current_dir() })
			end,
		},
		["<leader>fw"] = {
			desc = "FZF Live Grep (oil dir)",
			mode = "n",
			callback = function()
				require("fzf-lua").live_grep({ cwd = oil.get_current_dir() })
			end,
		},
		-- keep tmux-navigator / window movement
		["<C-h>"] = false,
		["<C-l>"] = false,
		["q"] = { "actions.close", mode = "n" },
	},
})

vim.keymap.set("n", "<leader>e", function()
	if vim.bo.filetype == "oil" then
		oil.close()
	else
		oil.open()
	end
end, { desc = "Toggle file explorer (oil)" })
