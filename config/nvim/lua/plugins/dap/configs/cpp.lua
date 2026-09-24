return {
    debugger = {
        {
            name = "Debug binary (CodeLLDB)",
            type = "codelldb",
            request = "launch",
            program = function()
                -- Resolve this at launch time, from the buffer invoking DAP.
                local source = vim.api.nvim_buf_get_name(0)
                local cwd = vim.fn.getcwd()
                local directory = source ~= "" and vim.fn.fnamemodify(source, ":p:h") or cwd
                local relative_directory = vim.fs.relpath(cwd, directory) or directory
                local path = vim.fn.input({
                    prompt = "Path to binary (with debug symbols): ",
                    default = relative_directory .. "/",
                    completion = "file",
                    cancelreturn = "",
                })
                if path == "" then
                    return require("dap").ABORT
                end

                path = vim.fn.expand(path)
                if not vim.startswith(path, "/") then
                    path = cwd .. "/" .. path
                end
                return vim.fs.normalize(path)
            end,
            args = function()
                local input = vim.fn.input({
                    prompt = "Program arguments (blank for none): ",
                    cancelreturn = "\027",
                })
                if input == "\027" then
                    return require("dap").ABORT
                end
                -- Preserve quoted arguments, such as --input "data/my file.txt".
                return require("dap.utils").splitstr(input)
            end,
            cwd = "${workspaceFolder}",
            -- Send stdout/stderr to the DAP REPL instead of a separate terminal.
            terminal = "console",
            stopOnEntry = false,
            showDisassembly = "never",
        },
    },
}
