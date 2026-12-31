Mock.load("shared/config", "shared/util", "shared/locale", "server/core")
Database.Execute("CREATE TABLE accounts (money INTEGER)", {})
Database.Execute("INSERT INTO accounts VALUES (?)", { 100 })
local day = "2026-01-01"
os.date = function() return day end
local execute, attempts = Database.Execute, 0
Database.Execute = function(sql, params)
  attempts = attempts + 1
  if day == "2026-01-04" then error("brak miejsca") end
  return execute(sql, params)
end
Mock.load("server/backup")
Mock.run(50)
assert(attempts == 1 and Mock.log:find("Kopia bazy"), Mock.log)
execute("UPDATE accounts SET money = ?", { 200 })
Mock.run(Config.backupCheck)
assert(attempts == 1)
Mock.threads = {} -- restart tego samego dnia
Mock.load("server/backup")
Mock.run(50)
assert(attempts == 1)
day = "2026-01-02"
Mock.run(Config.backupCheck)
assert(attempts == 2)
assert(io.open("cnr-2026-01-03.db", "wb")):close()
day = "2026-01-03"
Mock.run(Config.backupCheck)
assert(attempts == 3)
day = "2026-01-04"
Mock.run(Config.backupCheck)
assert(Mock.log:find("Błąd kopii") and Mock.log:find("brak miejsca"))
Mock.run(Config.backupCheck)
assert(attempts == 5, "ponowienie tego samego dnia")
day = "2026-01-05"
Mock.run(Config.backupCheck)
assert(attempts == 6)
