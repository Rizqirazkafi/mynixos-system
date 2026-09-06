local on_attach = function(_, bufnr)
	local builtin = require("telescope.builtin")
	local bufmap = function(keys, func)
		vim.keymap.set("n", keys, func, { buffer = bufnr })
	end

	bufmap("<leader>r", vim.lsp.buf.rename)
	bufmap("<leader>a", vim.lsp.buf.code_action)

	bufmap("gd", vim.lsp.buf.definition)
	bufmap("gD", vim.lsp.buf.declaration)
	bufmap("gI", vim.lsp.buf.implementation)
	bufmap("<leader>D", vim.lsp.buf.type_definition)

	bufmap("gr", builtin.lsp_references)
	bufmap("<leader>s", builtin.lsp_document_symbols)
	bufmap("<leader>S", builtin.lsp_dynamic_workspace_symbols)
	bufmap("<leader>ff", builtin.find_files, {})
	bufmap("<leader>gf", builtin.git_files, {})
	bufmap("<leader>fg", builtin.live_grep, {})
	bufmap("<leader>fb", builtin.buffers, {})
	bufmap("<leader>fh", builtin.help_tags, {})

	bufmap("K", vim.lsp.buf.hover)
	bufmap("E", vim.diagnostic.open_float)
end
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

require("neodev").setup()

vim.lsp.config("lua_ls", {
	on_attach = on_attach,
	capabilities = capabilities,
	root_dir = function()
		return vim.loop.cwd()
	end,
	cmd = { "lua-lsp" },
	settings = {
		Lua = {
			diagnostics = {
				globals = { "vim" },
			},
			workspace = {
				library = { vim.api.nvim_get_runtime_file("", true) },
				checkThirdParty = false,
			},
			telemetry = { enable = false },
		},
	},
})
vim.lsp.config("texlab", {
	on_attach = on_attach,
	capabilities = capabilities,
	settings = {
		texlab = {
			build = {
				args = { "-pdf", "-bibtex", "-interaction=nonstopmode", "--shell-escape", "-synctex=1", "%f" },
				executable = "latexmk",
				onSave = true,
			},
			completion = { matcher = "fuzzy" },
			diagnostics = {
				ignoredPatterns = { "Underfull.*", "Overfull.*" },
			},
			chktex = {
				onEdit = false,
				onOpenAndSave = true,
			},
			diagnosticsDelay = 300,
			formatterLineLength = 80,
			latexFormatter = "latexindent",
			latexindent = {
				modifyLineBreaks = true,
			},
		},
	},
})
vim.lsp.config("marksman", {
	single_file_support = true,
})
vim.lsp.config("html", {
	capabilities = capabilities,
	filetypes = { "html", "css", "javascript", "php" },
})
vim.lsp.config("css", {
	capabilities = capabilities,
})
vim.lsp.enable({ "lua_ls", "nil_ls", "texlab", "marksman", "intelephense", "html", "css", "asm_lsp" })
