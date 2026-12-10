local autocmd = vim.api.nvim_create_autocmd

---------- AUTOCOMMANDS ----------

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Open help window to the right
autocmd("BufWinEnter", {
	group = vim.api.nvim_create_augroup("help_window_right", {}),
	pattern = { "*.txt" },
	callback = function()
		if vim.o.filetype == "help" then
			vim.cmd.wincmd("L")
		end
	end,
})

-- [[ Filetype Autocommands ]]
--  See `:help lua-guide-filetype`

-- Fix indentation for scss files
autocmd("FileType", {
	pattern = "scss",
	callback = function()
		vim.opt_local.expandtab = false
		vim.opt_local.shiftwidth = 4
		vim.opt_local.tabstop = 4
		vim.opt_local.softtabstop = 4
	end,
})

-- Fix comments for Templ
autocmd("FileType", {
	pattern = "templ",
	callback = function()
		vim.bo.commentstring = "// %s"
	end,
})

-- Avalonia LSP
autocmd({ "BufEnter", "BufWinEnter" }, {
	pattern = { "*.axaml" },
	callback = function()
		vim.lsp.start({
			name = "avalonia",
			cmd = { "avalonia-ls" },
			root_dir = vim.fn.getcwd(),
		})
	end,
})

-- Always set cwd to git repo root on buffer enter
vim.api.nvim_create_autocmd("BufEnter", {
	callback = function()
		local git = vim.fs.find(".git", { path = vim.fn.expand("%:p:h"), upward = true })[1]
		if git then
			vim.fn.chdir(vim.fs.dirname(git))
		end
	end,
})
