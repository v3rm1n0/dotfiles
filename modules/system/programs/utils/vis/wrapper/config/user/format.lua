local formatters = {
  nix = "nixfmt",
  lua = "stylua --indent-type Spaces --indent-width 2 -",
}

vis.events.subscribe(vis.events.FILE_SAVE_PRE, function(file, path)
  local ext = path and path:match("%.(%w+)$")
  local cmd = formatters[ext]
  if not cmd then
    return true
  end

  local win = vis.win
  local line, col
  if win and win.file == file then
    line, col = win.selection.line, win.selection.col
  end

  local status, out = vis:pipe(file, { start = 0, finish = file.size }, cmd)
  if status == 0 and out and #out > 0 then
    file:delete(0, file.size)
    file:insert(0, out)
    if line then
      win.selection:to(line, col)
    end
  end
  return true
end)
