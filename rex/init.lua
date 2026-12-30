rex.bind("shift+super+r", "session.rename")
rex.bind("shift+super+h", "pane.focus.left")
rex.bind("shift+super+j", "pane.focus.down")
rex.bind("shift+super+k", "pane.focus.up")
rex.bind("shift+super+l", "pane.focus.right")

rex.bind("ctrl+super+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+super+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+super+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+super+l", "pane.resize", { direction = "right" })

rex.bind("alt+super+,", "client.config.reload")

rex.action({
    name = "session_rename_cwd",
    title = "Rename Session to Working Directory",
    run = function()
        local process = assert(rex.block.call("com.superlogical.terminal", "process"))
        local name = process.foreground.cwd:match("[^/]+$") or "/"
        assert(rex.session.set_label({ label = name }))
    end,
})

rex.bind("alt+super+r", "session_rename_cwd")
