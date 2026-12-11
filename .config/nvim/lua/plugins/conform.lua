-- conform for formatting
-- https://github.com/stevearc/conform.nvim
return {
    "stevearc/conform.nvim",
    opts = {
        formatters_by_ft = {
            python = { "isort" },
            html = { "prettier" },
            css = { "prettier" },
            json = { "prettier" },
            jsonc = { "prettier" },
        },
        format_on_save = {}
    }
}
