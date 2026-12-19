local modes = vis.modes

vis:map(modes.NORMAL, ";", ":")

-- insert-mode jk waits for the next key before inserting a literal j
vis:map(modes.INSERT, "jk", "<Escape>")

local function save()
  vis:command("w")
  return 0
end
for _, mode in ipairs({ modes.NORMAL, modes.INSERT, modes.VISUAL }) do
  vis:map(mode, "<C-s>", save)
end
