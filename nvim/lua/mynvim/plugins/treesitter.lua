return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		config = function()
			-- The new API to ensure your parsers are installed
			require("nvim-treesitter").install({
				"lua", "vim", "vimdoc", "query", 
				"javascript", "typescript", "tsx", 
				"html", "css", "json", "gitignore", "go"
			})

			-- Keep your original buffer-start autocommand exactly as it was
			local group = vim.api.nvim_create_augroup("ThePrimeagenTreesitter", { clear = true })
			vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
				group = group,
				callback = function()
					if vim.bo.buftype ~= "" then
						return
					end
					pcall(vim.treesitter.start, 0)
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		lazy = false,
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = {
					enable = true,
					lookahead = true,
					keymaps = {
						["af"] = "@function.outer",
						["if"] = "@function.inner",
					},
				},
			})
		end,
    },
}

