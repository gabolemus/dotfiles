local ExecTypes = {
    bin = "cargo build -q --message-format=json",
    tests = "cargo test --no-run -q --message-format=json",
}

local function runBuild(cmd)
    local lines = vim.fn.systemlist(cmd)

    if vim.v.shell_error ~= 0 then
        error(table.concat(lines, "\n"))
    end

    local executables = {}

    for _, line in ipairs(lines) do
        local ok, msg = pcall(vim.json.decode, line)

        if ok and msg.reason == "compiler-artifact" and msg.executable and msg.profile and msg.profile.test then
            table.insert(executables, {
                name = msg.target.name,
                kind = table.concat(msg.target.kind or {}, ","),
                path = msg.executable,
            })
        end
    end

    if #executables == 0 then
        error("No test executable found.")
    end

    if #executables == 1 then
        return executables[1].path
    end

    return coroutine.create(function(dap_run_co)
        vim.ui.select(executables, {
            prompt = "Select test executable:",
            format_item = function(item)
                return item.name .. " [" .. item.kind .. "]"
            end,
        }, function(choice)
            coroutine.resume(dap_run_co, choice and choice.path or nil)
        end)
    end)
end

local open_debug_ad7 = vim.fn.stdpath("data") .. "/mason/packages/cpptools/extension/debugAdapters/bin/OpenDebugAD7"

return {
    adapter = {
        id = "cppdbg",
        type = "executable",
        command = open_debug_ad7,
    },
    debugger = {
        {
            name = "Debug Binary (rust-gdb)",
            type = "cppdbg",
            request = "launch",
            program = function()
                return runBuild(ExecTypes.bin)
            end,
            cwd = "${workspaceFolder}",
            stopAtEntry = false,
            MIMode = "gdb",
            miDebuggerPath = "rust-gdb",
            setupCommands = {
                { text = "-enable-pretty-printing", ignoreFailures = true },
            },
            environment = {
                { name = "RUST_BACKTRACE", value = "1" },
            },
            externalConsole = false,
        },
        {
            name = "Debug Tests (rust-gdb)",
            type = "cppdbg",
            request = "launch",
            program = function()
                return runBuild(ExecTypes.tests)
            end,
            cwd = "${workspaceFolder}",
            stopAtEntry = false,
            MIMode = "gdb",
            miDebuggerPath = "rust-gdb",
            setupCommands = {
                { text = "-enable-pretty-printing", ignoreFailures = true },
            },
            args = { "--nocapture" },
            environment = {
                { name = "RUST_BACKTRACE", value = "1" },
            },
            externalConsole = false,
        },
    },
}
