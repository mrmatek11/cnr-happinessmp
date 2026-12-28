-- SQLite dopuszcza zapis do pustego pliku, więc sprawdzamy też takie kopie.
local function backup(path)
  local file, err, code = io.open(path, "rb")
  if file then
    file:close()
    return
  end
  if code ~= Config.fileMissing then error(err) end

  local result = Database.Execute("VACUUM INTO ?", { path })
  assert(result and result >= 0, "VACUUM INTO: " .. tostring(result))
  local copy = assert(io.open(path, "rb"))
  local signature = "SQLite format 3\0"
  local header = copy:read(#signature)
  copy:close()
  assert(header == signature, "brak nagłówka SQLite")
  Console.Log("[cnr] Kopia bazy: " .. path)
end

local lastDay
CnR.every(Config.backupCheck, function()
  local day = os.date("%Y-%m-%d")
  if day == lastDay then return end
  lastDay = day
  local path = "cnr-" .. day .. ".db"
  local ok, err = pcall(backup, path)
  if not ok then Console.Log("[cnr] Błąd kopii bazy " .. path .. ": " .. tostring(err)) end
end)
