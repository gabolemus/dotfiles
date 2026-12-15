dofile(vim.fn.stdpath("config") .. "/after/ftplugin/default.lua")

vim.opt_local.shiftwidth = 2
vim.opt_local.tabstop = 2
vim.opt_local.softtabstop = 2
vim.opt_local.expandtab = true
vim.opt_local.autoindent = true
vim.opt_local.commentstring = "; %s"

local function run_command(command)
    vim.cmd.write()

    local file = vim.fn.shellescape(vim.api.nvim_buf_get_name(0))

    vim.cmd("botright 12split")
    vim.cmd("terminal " .. command .. " " .. file)
end

-- Run current program
vim.keymap.set("n", "<localleader>r", function()
    run_command("racket")
end, {
    buffer = true,
    desc = "Run Racket program",
})

-- Run tests
vim.keymap.set("n", "<localleader>t", function()
    run_command("raco test")
end, {
    buffer = true,
    desc = "Run Racket tests",
})

-- Run with errortrace
vim.keymap.set("n", "<localleader>d", function()
    run_command("racket -l errortrace -t")
end, {
    buffer = true,
    desc = "Run Racket with errortrace",
})

-- Open in DrRacket
vim.keymap.set("n", "<localleader>s", function()
    vim.cmd.write()

    vim.fn.jobstart({
        "drracket",
        vim.api.nvim_buf_get_name(0),
    }, {
        detach = true,
    })
end, {
    buffer = true,
    desc = "Open in DrRacket",
})
