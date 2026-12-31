local function status(path)
  local file, err, code = io.open(path, "rb")
  if not file then
    if code == Config.fileMissing then return "missing" end
    error(err)
  end
  local signature = "SQLite format 3\0"
  local header = file:read(#signature)
  file:close()
  return header == signature and "ok" or "invalid"
end

local function backup(day)
  -- Nie nadpisuj uszkodzonej kopii. Kolejne próby dostają osobną nazwę.
  local prefix = "cnr-" .. day
  for i = 0, 99 do
    local path = prefix .. (i == 0 and "" or "-" .. i) .. ".db"
    local state = status(path)
    if state == "ok" then return end
    if state == "missing" then
      local result = Database.Execute("VACUUM INTO ?", { path })
      assert(result and result >= 0, "VACUUM INTO: " .. tostring(result))
      assert(status(path) == "ok", "brak nagłówka SQLite")
      Console.Log("[cnr] Kopia bazy: " .. path)
      return
    end
  end
  error("Zbyt wiele uszkodzonych kopii " .. day)
end

local lastDay
CnR.every(Config.backupCheck, function()
  local day = os.date("%Y-%m-%d")
  if day == lastDay then return end
  local ok, err = pcall(backup, day)
  if ok then lastDay = day
  else Console.Log("[cnr] Błąd kopii bazy " .. day .. ": " .. tostring(err)) end
end)
