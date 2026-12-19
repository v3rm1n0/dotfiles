local FZF = "fzf --height=100%% --layout=reverse --prompt='%s> '"

local function quote(s)
  return "'" .. s:gsub("'", "'\\''") .. "'"
end

local function run(cmd)
  local status, out = vis:pipe(cmd, true)
  vis:redraw()
  if status ~= 0 or not out or out == "" then
    return nil
  end
  return (out:gsub("\n$", ""))
end

local function edit(path, line)
  vis:command("e " .. path:gsub("[\\\t \"']", "\\%0"))
  if line then
    vis:command(tostring(line))
  end
end

local function find_files()
  local path = run("fd --type f --hidden --exclude .git | " .. FZF:format("files"))
  if path then
    edit(path)
  end
end

-- fzf with search disabled so ripgrep does the matching on every keystroke
local function grep_content()
  local rg = "rg --line-number --column --no-heading --color=never --smart-case --hidden --glob '!.git' "
  local sel = run(
    "true | fzf --disabled --height=100% --layout=reverse --prompt='grep> ' --delimiter : "
      .. "--bind "
      .. quote("change:reload:" .. rg .. "-- {q} || true")
  )
  if not sel then
    return
  end
  local path, line = sel:match("^([^:]+):(%d+):")
  if path then
    edit(path, tonumber(line))
  end
end

local function notes_by_title()
  local sel = run(
    [[zk list --quiet --sort modified- --format '{{abs-path}}\t{{title}}' | ]]
      .. FZF:format("notes")
      .. [[ --delimiter '\t' --with-nth 2]]
  )
  if sel then
    edit(sel:match("^[^\t]+"))
  end
end

local function zk_new(argv, _, _)
  local title = table.concat(argv, " ")
  local cmd = "zk new --no-input --print-path"
  if title ~= "" then
    cmd = cmd .. " --title " .. quote(title)
  end
  local path = run(cmd)
  if path then
    edit(path)
  end
  return true
end

local function zk_daily()
  local path = run([[zk new --no-input --print-path "$ZK_NOTEBOOK_DIR/journal/daily"]])
  if path then
    edit(path)
  end
end

vis:command_register("zk-new", zk_new, "create a zk note with the given title")

local function leader(keys, fn)
  vis:map(vis.modes.NORMAL, " " .. keys, function()
    fn()
    return 0
  end)
end

leader("ff", find_files)
leader("fg", grep_content)
leader("zs", notes_by_title)
leader("zd", zk_daily)
vis:map(vis.modes.NORMAL, " zn", function()
  vis:feedkeys(":zk-new ")
  return 0
end)
