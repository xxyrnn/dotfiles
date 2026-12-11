-- autopairs for parentheses and quotation marks pairing
-- https://github.com/windwp/nvim-autopairs
return {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = true,
    opts = {
        enable_check_bracket_line = false,
        ignored_next_char = "[%w%.]"
    }
}
