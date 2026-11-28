term.clear()
term.setCursorPos(1, 1)

local FHS = {
    "/bin",
    "/lib",
    "/etc",
    "/home"
}

for _, path in ipairs(FHS) do
    if not fs.exists(path) then
        fs.makeDir(path)
    end
end

shell.setPath(shell.path() .. ":/bin")

shell.run("cd", "/home")
