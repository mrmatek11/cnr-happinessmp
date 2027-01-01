-- Trzy uruchomienia nad jedną bazą: awaria, wypłata po starcie, brak duplikatu.
Mock.load("shared/config", "shared/util", "shared/locale", "shared/text_data", "server/core", "server/data")
if #Database.Select("SELECT id FROM accounts", {}) > 0 then
  Mock.run(16000)
  assert(Database.Select("SELECT money FROM accounts", {})[1].money == 600)
  assert(#Database.Select("SELECT * FROM pending_pay", {}) == 0)
  return
end

local p = Mock.join(1, "civ", 0)
p.account = Database.Insert([[INSERT INTO accounts (name,rockstar_id,salt,hash,money,created_at,seen_at)
  VALUES ('Test','1','','',500,0,0)]], {})
p.money = 500
local execute = Database.Execute
Database.Execute = function(sql, args)
  if sql:find("UPDATE accounts", 1, true) then return 0 end
  return execute(sql, args)
end
CnR.pay(p, 100)
-- Nagłe zatrzymanie procesu, bez playerDisconnect ani resourceStop.
assert(Database.Select("SELECT amount FROM pending_pay", {})[1].amount == 100)
