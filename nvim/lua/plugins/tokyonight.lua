return {
	"folke/tokyonight.nvim",
	lazy = false,
	priority = 1000,
	opts = {
		transparent = true,
		styles = {
			keywords = { bold = true },
			functions = { bold = true },
			sidebars = "transparent",
			floats = "transparent",
		},
	},
	config = function(_, opts)
		require("tokyonight").setup(opts)
		vim.cmd.colorscheme("tokyonight")
		vim.api.nvim_set_hl(0, "LineNrAbove", { fg = "#00cccc", bg = "none", bold = true })
		vim.api.nvim_set_hl(0, "LineNr", { fg = "#ffffff", bg = "none", bold = true })
		vim.api.nvim_set_hl(0, "LineNrBelow", { fg = "#ff4365", bg = "none" })
		vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#ffffff", bg = "none", bold = true })
		vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
		vim.api.nvim_set_hl(0, "CursorLine", { bg = "none" })
		-- the file tree: the selected file is pink (no background, not bold), so it is easy to spot
		vim.api.nvim_set_hl(0, "NvimTreeCursorLine", { fg = "#ff4365", bg = "none" })
		vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
		vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
		vim.api.nvim_set_hl(0, "EndOfBuffer", { bg = "none" })
		vim.api.nvim_set_hl(0, "VertSplit", { bg = "none" })
		-- Terminal palette (the 16 ANSI colors of :terminal): my colors (waybar/tmux/sway), so Claude
		-- Code's "dark-ansi" theme draws in them. Index: normal, then +8 for the bright version.
		local ansi = { [1] = "#ff4365", [2] = "#9bd40b", [3] = "#ffc107", [6] = "#00cccc" } -- red=pink, green=lime, yellow, cyan
		for i, color in pairs(ansi) do
			vim.g["terminal_color_" .. i] = color
			vim.g["terminal_color_" .. (i + 8)] = color
		end
		-- diagnostics: the sign (E W I H) and the message at the end of the line are bold, with no
		-- background; each keeps tokyonight's color
		for _, sev in ipairs({ "Error", "Warn", "Info", "Hint" }) do
			local sign = vim.api.nvim_get_hl(0, { name = "DiagnosticSign" .. sev, link = false })
			vim.api.nvim_set_hl(0, "DiagnosticSign" .. sev, { fg = sign.fg, bg = "none", bold = true })
			local text = vim.api.nvim_get_hl(0, { name = "DiagnosticVirtualText" .. sev, link = false })
			vim.api.nvim_set_hl(0, "DiagnosticVirtualText" .. sev, { fg = text.fg, bg = "none", bold = true })
		end
	end,
}
