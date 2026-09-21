return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
        "nvim-treesitter/nvim-treesitter-textobjects",
    },
    config = function()
        -- The main branch no longer enables highlighting through setup().
        -- Starting the highlighter also drives rainbow-delimiters' tree updates.
        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("UserTreesitterHighlight", { clear = true }),
            desc = "Start Tree-sitter highlighting when a parser is available",
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if lang and vim.treesitter.language.add(lang) then
                    vim.treesitter.start(args.buf, lang)
                end
            end,
        })

        require("nvim-treesitter").install({
            "c",
            "lua",
            "vim",
            "vimdoc",
            "query",
            "rust",
            "gitignore",
            "python",
            "markdown",
            "markdown_inline",
            "json",
            "javascript",
            "typescript",
            "tsx",
            "html",
            "css",
            "scss",
        })

        require("nvim-treesitter.config").setup({
            sync_install = false,
            auto_install = true,
            indent = { enable = true },
            autotag = {
                enable = true,
            },
            incremental_selection = {
                enable = true,
            },
            textobjects = {
                select = {
                    enable = true,
                    lookahead = true, -- Automatically jump forward to textobj, similar to targets.vim
                    keymaps = {
                        ["af"] = "@function.outer",
                        ["if"] = "@function.inner",
                        ["ac"] = "@class.outer",
                        ["ic"] = { query = "@class.inner", desc = "Select inner part of a class region" },
                        ["as"] = { query = "@local.scope", query_group = "locals", desc = "Select language scope" },
                    },
                    selection_modes = {
                        ["@parameter.outer"] = "v", -- charwise
                        ["@function.outer"] = "V", -- linewise
                        ["@class.outer"] = "<c-v>", -- blockwise
                    },
                    include_surrounding_whitespace = true,
                },
            },
        })
    end,
    keys = {
        {
            "<leader>ss",
            function()
                require("nvim-treesitter.incremental_selection").init_selection()
            end,
            mode = "n",
            desc = "Init TreeSitter Selection",
        },
        {
            "<leader>si",
            function()
                require("nvim-treesitter.incremental_selection").node_incremental()
            end,
            mode = "v",
            desc = "Increment Node Selection",
        },
        {
            "<leader>sc",
            function()
                require("nvim-treesitter.incremental_selection").scope_incremental()
            end,
            mode = "v",
            desc = "Increment Scope Selection",
        },
        {
            "<leader>sd",
            function()
                require("nvim-treesitter.incremental_selection").node_decremental()
            end,
            mode = "v",
            desc = "Decrement Node Selection",
        },
    },
}
