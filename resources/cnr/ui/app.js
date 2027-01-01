"use strict";
// HUD, menu, klawiatura i mysz, dane od skryptu.

// ---------- HUD ----------

function liveInvite() {
  const i = filled(S.invite);
  return i && Date.now() < S.inviteEnds ? i : null;
}

// Radar, kasę, gwiazdki, broń i ulicę rysuje gra. Obok radaru na stałe są rola, poziom, XP z paskiem, bonus dnia,
// bieżące zadanie i gotówka do stracenia. Tylko rada o gwiazdkach znika sama.
const SHOW_MS = 8000;
function show(part) {
  S.show[part] = true;
  later("show-" + part, SHOW_MS, () => { S.show[part] = false; });
}

function hud() {
  const s = S.state;
  if (!s) return null;
  const x = xpInfo(), day = obj(obj(S.daily).day), p = obj(S.party), tasks = !S.menu && hudPrefs.tasks !== "show" && hudTasks();
  const mates = list(p.members).filter(m => m.id !== p.me);
  return [
    h("div.me", { "data-k": "me" },
      S.delta.map(d => h("b.delta", { "data-k": "d" + d.id, class: d.value < 0 ? "down" : "up" }, (d.value > 0 ? "+" : "") + money(d.value))),
      S.show.flee && s.stars > 0 && s.role === "civ" && h("p.flee", { "data-k": "flee" }, t("ui_flee")),
      tasks && h("p.todo", { "data-k": "todo" }, h("kbd", null, S.catalog.tasksKey), " ", taskName(tasks.now), ` ${num(tasks.now.progress)}/${num(tasks.now.goal)}`),
      h("div.self", { "data-k": "self", class: s.role }, tile(ROLE_GLYPHS[s.role] || "profile"), h("div", null, `${roleName(s.role)}, ${t("ui_level_short", s.level)}`,
        h("small.xpline", { "data-k": "xp" }, x.max ? t("ui_max_level") : `${num(s.xp)} / ${num(s.nextXp)} XP`, bar(x.ratio)),
        day.key && h("small.bonus", { "data-k": "bonus" }, `${t("day_" + day.key)} x${dec(day.bonus)}`),
        h("small.saved", { "data-k": "saved" }, t("ui_bank") + " ", h("b", null, money(s.money))),
        h("small.cash", { "data-k": "cash", class: s.cash > 0 && "risk" }, t("ui_cash") + " ", h("b", null, money(s.cash)), s.cash > 0 && " " + t("ui_at_risk"))))),
    mates.length ? h("ul.mates", { "data-k": "mates" }, mates.map(m => h("li", { "data-k": "m" + m.id, class: m.dead ? "hurt" : "" },
      h("bdi", null, m.name),
      h("small", null, m.dead ? t("ui_dead_short") + " " : m.stars > 0 ? `${t("ui_wanted_short")} ${m.stars} ` : "", distance(m.distance))))) : null,
  ];
}

const taskName = task => t("daily_" + task.key, task.goal).replace(/: \d+$/, ""); // liczbę pokazuje postęp obok

// Tabela graczy, dopóki trzymany jest klawisz. Najwyższy poziom na górze.
function board() {
  const me = S.account?.name;
  const players = [...list(S.players)].sort((a, b) => num(b.level) - num(a.level) || a.id - b.id);
  const cols = ["player", "role", "level", "kills", "deaths", "runs", "ping"];
  return h("div.board", { "data-k": "board", class: players.length > 14 ? "many" : "" },
    h("h2", null, tile("party"), h("span", null, t("ui_players")), h("b", null, String(players.length))),
    h("table", null,
      h("thead", null, h("tr", null, cols.map(c => h("th", { "data-k": c }, t("ui_board_" + c))))),
      h("tbody", null, players.map(p => h("tr", { "data-k": "b" + p.id, class: p.name === me ? "mine" : "" },
        h("td", null, p.admin && h("i.badge.admin", null, t("role_admin")), p.tag && h("small", null, `[${p.tag}] `), h("bdi", null, p.name),
          p.stars > 0 && h("em.hot", null, " " + "★".repeat(num(p.stars)))),
        h("td", null, p.role && h("i.badge", { class: p.role }, roleName(p.role))),
        ["level", "kills", "deaths", "runs", "ping"].map(c => h("td", { "data-k": c, class: c === "ping" && num(p.ping) > 150 ? "slow" : "" }, String(num(p[c])))))))));
}

// Jeden odcinek paska na zadanie. Wskazówka: gdzie to zacząć albo co zrobić.
function goals(g) {
  return h("div.goals", { "data-k": "goals" },
    h("h2", null, tile("daily"), h("span", null, g.title)),
    h("div.segs", null, g.tasks.map(task => bar(task.progress / task.goal))),
    h("ul", null, g.tasks.map(task => h("li", { "data-k": task.key, class: task === g.now ? "now" : task.progress >= task.goal ? "done" : "" },
      h("i.check", null, task.progress >= task.goal && glyph("ok")),
      h("div", null, taskName(task),
        task === g.now && task.money != null && h("small.payout", null, rewardText(task)),
        task === g.now && (g.hint || g.tab) && h("small", null, g.hint,
          g.tab && h("span.key", null, t("ui_key_menu") + " · " + t("ui_tab_" + g.tab)))),
      h("b", null, `${num(task.progress)}/${num(task.goal)}`)))),
    h("div.line", null, h("small", null, g.note), h("b", null, rewardText(g.reward))));
}

function fitNotes() {
  const notes = document.querySelector("#app .notes");
  if (!notes) return;
  const bottom = document.querySelector("#app .bottom");
  if (bottom) {
    const limit = bottom.getBoundingClientRect().top - 8;
    while (notes.childElementCount > 1 && notes.getBoundingClientRect().bottom > limit) {
      notes.firstElementChild.remove();
    }
    const excess = notes.getBoundingClientRect().bottom - limit;
    if (excess > 0) notes.style.top = (notes.offsetTop - Math.ceil(excess)) + "px";
  }
  // Czas czytania biegnie tylko dla widocznych wiadomości.
  const now = Date.now(), hidden = S.notes.length - notes.childElementCount;
  S.notes.forEach((note, i) => {
    const key = "note" + note.id;
    if (i < hidden) {
      if (note.until) {
        clearTimeout(timeouts[key]);
        delete timeouts[key];
        note.ms = Math.max(0, note.until - now);
        note.until = null;
      }
    } else if (!note.until) {
      note.until = now + note.ms;
      later(key, note.ms, () => {
        S.notes = S.notes.filter(n => n !== note);
        delete timeouts[key];
      });
    }
  });
}

// Przy braku miejsca zostaje samo bieżące zadanie.
function fitGoals() {
  const el = document.querySelector("#app .goals");
  if (!el) return;
  const limit = Math.max(0, ...[...document.querySelectorAll("#app :is(.mates, .notes)")].map(e => e.getBoundingClientRect().bottom));
  for (const cls of ["tight", "away"]) if (el.getBoundingClientRect().top < limit + 8) el.classList.add(cls);
}

function bottom() {
  if (!S.state) return null;
  const tasks = !S.menu && !S.dead && !S.timers.arrest && hudPrefs.tasks === "show" && hudTasks();
  const now = Date.now(), job = filled(S.job), rob = filled(S.rob), race = S.race, prompt = obj(S.prompt), drift = S.drift, slid = S.driftEnd;
  const c = S.catalog;
  const keyHint = (key, label, id = label, ...args) => h("span", { "data-k": id }, h("kbd", null, key), " " + t(label, ...args));
  const strip = (k, name, label, value, ratio) => h("div.strip", { "data-k": k },
    tile(name), h("span", null, label), h("b", null, value), ratio !== undefined && bar(ratio, "drain"));
  return [
    h("div.strips", { "data-k": "strips" },
      race && h("div.race", { "data-k": "race" }, tile("gang"),
        h("b.place", { class: race.place === 1 && "first" }, String(num(race.place)), h("small", null, "/" + num(race.of))),
        h("div", null, h("span", null, t("ui_race_points")), h("b", null, `${num(race.cp)}/${num(race.cps)}`)),
        h("div", null, h("span", null, t("ui_race_time")), h("b", null, clock(now - race.started)))),
      drift ? h("div.drift", { "data-k": "drift" },
        h("b.score", null, points(drift.points)), h("b.mult", null, "×" + num(drift.mult)), bar(drift.left / drift.link))
        : slid && h("div.drift.done", { "data-k": "drifted" },
          h("span", null, t("ui_drift_done")), slid.best && h("em", null, t("ui_drift_best")),
          h("b.score", null, points(slid.score)),
          h("small", { class: slid.note && "none" }, slid.note ? t("ui_drift_" + slid.note) : `+${money(slid.money)} · ${num(slid.xp)} XP`)),
      S.nitro && strip("nitro", "nitro", [h("kbd", null, S.nitro.key), " " + t("ui_nitro")], `${num(S.nitro.shots)}/${num(S.nitro.max)}`),
      rob && strip("rob", "cash", t("ui_loot"), money(rob.cash)),
      S.drop && strip("drop", "pin", [t("ui_drop") + " · ", h("i", null, distance(S.drop.distance))], `${money(S.drop.cash)} · ${clock(S.drop.ms)}`, S.drop.ms / S.drop.total),
      Object.entries(S.timers).map(([key, timer]) =>
        strip("t" + key, topic(key, "clock"), t("timer_" + key), clock(timer.ends - now), (timer.ends - now) / timer.ms)),
      tasks && goals(tasks)),
    !S.menu && h("div.bottom", { "data-k": "bottom" },
      job && h("p.objective", { "data-k": "job" }, h("span", null, rich(job.text))),
      prompt.text && h("div.prompt", { "data-k": "prompt" }, h("kbd", null, prompt.key), h("span", null, rich(prompt.text))),
      S.command && h("p.command", { "data-k": "command" }, S.command),
      h("p.keyline", { "data-k": "keys" },
        keyHint(prompt.pad ? c.padMenuKey : c.menuKey, prompt.pad ? "ui_key_menu_pad" : "ui_key_menu", "ui_key_menu"),
        keyHint(c.useKey, "ui_key_act"),
        keyHint(keyPrefs.medkit, "ui_key_medkit_count", "ui_key_medkit", num(obj(S.kits).medkit)),
        keyHint(keyPrefs.vest, "ui_key_vest_count", "ui_key_vest", list(S.vests).reduce((sum, n) => sum + num(n), 0)),
        keyHint(c.chatKey, "ui_key_chat"), keyHint(c.boardKey, "ui_key_board"),
        keyHint(c.tasksKey, tasks ? "ui_key_tasks_hide" : "ui_key_tasks", "ui_key_tasks"), keyHint(c.wheelKey, "ui_key_wheel"),
        h("span", { "data-k": "help" }, "/help"), h("span", { "data-k": "discord" }, "/discord"))),
  ];
}

// ---------- menu ----------

// Kafelki działów menu głównego, po trzy w rzędzie. W rogu liczba, jeśli dział ma co pokazać.
const COLUMNS = 3; // tak samo w .root w style.css
function rootView(tabs) {
  const counts = { mycars: list(S.cars?.list).length, party: list(S.party?.members).length, gang: list(S.gang?.members).length, wanted: list(S.wanted).length };
  return h("nav.root", { "data-k": "root" }, tabs.map(tab => h("button.item", {
    type: "button", "data-act": "tab", "data-arg": tab, "data-k": tab,
  }, glyph(tab), h("span.name", null, t("ui_tab_" + tab)), counts[tab] > 0 && h("b.count", null, counts[tab]))));
}

function controls(content) {
  const arrows = keys => keys.map(([label, angle]) => h("kbd", { "aria-label": label, style: "--angle:" + angle + "deg" }, glyph("arrow")));
  const vertical = [["↑", -90], ["↓", 90]], horizontal = [["←", 180], ["→", 0]];
  const keys = { move: S.menu === "main" && !S.tab ? arrows([horizontal[0], ...vertical, horizontal[1]]) : arrows(vertical),
    tab: S.menu !== "main" && tabsOf(S.menu).length > 1 && arrows(horizontal), ok: S.pad ? "A" : "Enter", back: S.pad ? "B" : "Backspace" };
  return h("div.controls", null,
    content && content.querySelector("[data-desc]:not([data-desc=''])") && h("footer", { "data-k": "foot" }),
    h("div.hints", null, Object.entries(keys).map(([k, key]) => key && h("span", null, Array.isArray(key) ? key : h("kbd", null, key), t("ui_hint_" + k)))),
    characterTab() && h("div", null, t(S.pad ? "ui_camera_pad" : "ui_camera_keys")));
}

function menu() {
  if (!S.menu) return null;
  if (S.menu === "login") return arrival();
  const tabs = tabsOf(S.menu);
  const main = S.menu === "main", root = main && !S.tab;
  const title = main ? t("ui_tab_" + S.tab) : t("place_" + S.menu);
  const body = root ? null : S.state ? [...VIEWS[S.tab](), robButton()] : [note(t("ui_loading"))];
  const content = !root && h("main", { "data-k": "body-" + S.tab }, body);
  return h("div.backdrop", { "data-k": "menu-" + S.menu, class: "left" },
    h("div.panel", { role: "dialog", "aria-label": root ? t("ui_menu_main") : title, class: S.menu },
      h("header", null, h("div.identity", null, main && !root
        && h("button.back", { type: "button", "data-act": "back", "data-k": "back", "aria-label": t("ui_hint_back") }, glyph("back")),
        logo(), !root && h("h1", null, title)),
        h("button.close", { type: "button", "data-act": "close", "aria-label": t("ui_close") }, h("kbd", null, "Esc"))),
      root ? rootView(tabs) : !main && tabs.length > 1 && h("nav", { "data-k": "nav", role: "tablist" }, tabs.map(tab => h("button", {
        type: "button", role: "tab", "data-act": "tab", "data-arg": tab, "data-k": tab, "aria-selected": String(tab === S.tab),
      }, t("ui_tab_" + tab)))),
      content, controls(content)));
}

function view() {
  const dead = filled(S.dead), up = S.levelup, inv = liveInvite(), now = Date.now();
  return h("div", { id: "app", class: [hudPrefs.shade, hudPrefs.detail, S.menu && "in-menu"].filter(Boolean).join(" "),
    style: "--hud-scale:" + Number(hudPrefs.size) / 100 },
    hud(),
    bottom(),
    dead && h("div.band.dead", { "data-k": "dead" },
      h("h2", null, t("ui_injured")),
      S.deadEnds > now && h("strong", null, clock(S.deadEnds - now)),
      dead.text !== t("ui_injured") && h("p", null, rich(dead.text))),
    up && !S.menu && h("div.card.levelup", { "data-k": "up" + up.level }, tile("achievements"), h("div", null,
      h("b", null, t("ui_level", up.level)),
      h("span", null, t("ui_reward", money(up.reward))),
      list(up.new).length ? h("p.new", null, h("small", null, t("ui_unlocked") + ": "),
        list(up.new).map(n => t((n.kind === "skin" ? "skin_" : "item_") + n.key)).join(" · ")) : null)),
    inv && S.state && !S.menu && h("div.card.invite", { "data-k": "invite" }, tile("party"), h("div", null,
      h("b", null, t("ui_invite", inv.name)),
      h("span", null, t("ui_invite_how", S.catalog.menuKey)),
      bar((S.inviteEnds - now) / inv.ms, "drain"))),
    S.board && S.state && !S.menu && board(),
    wheelView(),
    menu(),
    // w grze pod stanem konta, w menu i przed logowaniem na dole ekranu
    S.notes.length > 0 && h("div.notes", { "data-k": "notes", class: S.menu || !S.state ? "low" : "", role: "status" },
      S.notes.slice(S.menu && S.menuNotes ? -9 : -5).map(n => h("div.toast", { "data-k": "n" + n.id, class: n.icon, style: "--life:" + n.ms + "ms" },
        tile(n.topic), h("div", null, rich(n.text))))));
}

// opis zaznaczonego wiersza na dole menu
function describe() {
  const foot = document.querySelector("#app footer");
  if (!foot) return;
  const el = document.activeElement, text = el?.dataset.desc || "";
  if (foot.textContent !== text) foot.textContent = text;
  foot.classList.toggle("bad", !!el?.hasAttribute("data-bad"));
}

function render() {
  const before = document.activeElement;
  morph(document.getElementById("app"), view());
  fitNotes();
  fitGoals();
  syncPreview();
  if (S.menu && (S.unfocused || before !== document.body && !before.isConnected)) focusFirst(); // fokus nie może zginąć
  describe();
}

// pierwsze pole, potem wybrany wiersz, potem pierwsza rzecz do kliknięcia
function focusFirst() {
  for (const q of ["main input:not([data-mode=password] input)", "main .pick [aria-pressed=true]", "main .item", "main button", "nav [aria-selected=true]", "nav button", ".close"]) {
    const el = document.querySelector("#app " + q);
    if (!el) continue;
    S.unfocused = !el.closest("main, .root"); // treści jeszcze nie ma: zaznaczymy ją, gdy przyjdzie
    return el.focus();
  }
  S.unfocused = true; // łączenie: na ekranie nie ma jeszcze żadnego przycisku
}

function openMenu(name) {
  const next = name ? (Object.hasOwn(TABS, name) ? name : "main") : null;
  if (next === S.menu) return;
  for (const input of document.querySelectorAll("input")) input.value = "";
  S.outfit = null;
  cameraTab = "";
  dragX = null;
  S.menu = next;
  S.expanded = false;
  S.tab = next && next !== "main" ? TABS[next][0] || null : null; // main zaczyna od listy działów
  S.confirm = null; S.mode = null; S.error = "";
  keyWait = null; keyMsg = "";
  if (S.tab === "workshop") call("workshop", "open");
  render();
  if (next) focusFirst();
}

function setTab(tab) {
  if (S.tab === "look" && tab !== S.tab) call("look", "cancel");
  if (S.tab === "workshop" && tab !== S.tab) call("workshop", "off");
  if (tab === "workshop") call("workshop", "open");
  S.outfit = null;
  S.tab = tab; S.confirm = null; S.error = "";
  keyWait = null; keyMsg = "";
  if (tab === "achievements") send("cnr:achievements", "menu");
  if (tab === "gang") send("cnr:gang", "menu");
  if (tab === "test") call("testplaces");
  if (tab === "fun") { send("cnr:events", "menu"); send("cnr:redzone:info", "menu"); }
  if (tab === "gear") call("inventory");
  render();
  focusFirst();
}

// krok w górę: z działu do listy, z listy do gry
function back() {
  const from = S.tab;
  if (S.menu !== "main" || !from) return close();
  setTab(null);
  document.querySelector(`#app nav [data-arg=${from}]`)?.focus();
}

function close() {
  if (S.menu === "login") return; // bez konta nie ma do czego wracać
  call("close");
  openMenu(null);
}

// ---------- klawiatura i mysz ----------

// tekst wpisany przez gracza bez kodów kolorów i znaków sterujących
const clean = text => text.replace(/[{}\u0000-\u001f]/g, "").trim();

const ACTIONS = {
  close, back,
  tab: arg => setTab(arg),
  hud: setHud,
  bind: arg => {
    if (arg === "reset") {
      Object.assign(keyPrefs, KEY_DEFAULTS);
      keyWait = null; keyMsg = "";
      saveKeys();
      call("keys", keyPrefs.medkit, keyPrefs.vest);
      return;
    }
    if (arg !== "medkit" && arg !== "vest") return;
    keyWait = arg; keyMsg = "";
  },
  unlocks: () => { S.expanded = !S.expanded; },
  track: arg => call("track", Number(arg)),
  filter: arg => { S.filter = arg; S.car = null; },
  car: arg => { S.car = arg; },
  colour: arg => { S.colour = Number(arg); },
  part: arg => { S.part = Number(arg); },
  paint: arg => setPaint(S.part, Number(arg)),
  livery: arg => setPaint(3, Number(arg)),
  extra: arg => setPaint(4, paintNow(4) ^ 1 << Number(arg) - 1),
  workshop: arg => call("workshop", "buy", Number(arg)),
  nitro: () => call("nitro"),
  mode: arg => { S.mode = arg; S.error = ""; },
  confirm: arg => { S.confirm = arg; },
  unconfirm: () => { S.confirm = null; },
  starter: arg => send("cnr:car:starter", arg),
  buycar: arg => send("cnr:car:buy", arg, S.colour),
  sell: arg => { if (send("cnr:car:sell", arg)) S.confirm = null; },
  garage: () => call("garage"),
  rob: () => call("rob"),
  guide: () => call("guide"),
  park: () => call("park"),
  callcar: arg => send("cnr:car:call", arg),
  insurecar: arg => send("cnr:car:insure", arg),
  weapon: arg => send("cnr:weapon:buy", arg),
  goods: arg => send("cnr:goods:buy", arg),
  outfit: arg => { S.outfit = Number(arg); },
  skin: arg => send("cnr:skin", Number(arg)),
  look: arg => {
    const [kind, id, step] = arg.split(":");
    call("look", kind, Number(id), Number(step));
  },
  saveLook: () => call("look", "save"),
  deposit: () => send("cnr:bank"),
  role: arg => send("cnr:role:pick", arg),
  job: arg => send("cnr:job:start", arg),
  quit: () => send("cnr:job:quit"),
  trucker: () => send("cnr:trucker"),
  company: arg => {
    const i = arg.indexOf(":"), action = i < 0 ? arg : arg.slice(0, i);
    const input = document.querySelector('[name="co_' + action + '"]');
    const value = input ? input.value.trim() : i < 0 ? "-" : arg.slice(i + 1);
    if (value && send("cnr:company", action, value)) {
      if (input) input.value = "";
      S.confirm = null;
    }
  },
  ownTruck: arg => send("cnr:trucker:own", Number(arg)),
  recoverTruck: arg => send("cnr:trucker:recover", arg),
  buyTruck: arg => send("cnr:car:buy", arg, list(S.catalog.colours)[0][0]),
  loadTruck: arg => send("cnr:trucker:load", Number(arg)),
  truckBack: () => close(),
  smuggle: () => send("cnr:smuggle"),
  fun: arg => send(arg),
  service: arg => send("cnr:car:service", arg),
  vest: arg => { send("cnr:vest:wear", arg); setTimeout(() => S.tab === "gear" && call("inventory"), 1000); },
  kit: arg => send("cnr:kit:use", arg),
  medkit: () => send("cnr:medkit:use"),
  gear: () => { send("cnr:gear"); setTimeout(() => S.tab === "gear" && call("inventory"), 1000); }, // sprzęt przychodzi z serwera po chwili
  hold: arg => call("hold", arg),
  invite: arg => send("cnr:party:invite", Number(arg)),
  accept: () => send("cnr:party:accept"),
  kick: arg => send("cnr:party:kick", Number(arg)),
  leave: () => { if (send("cnr:party:leave")) S.confirm = null; },
  gangcolour: arg => { S.gangColour = arg; },
  gangaccept: () => send("cnr:gang:accept"),
  ganginvite: arg => send("cnr:gang:invite", Number(arg)),
  // "akcja:nick"; nick może mieć własny dwukropek
  gang: arg => { const i = arg.indexOf(":"); if (send("cnr:gang:member", arg.slice(i + 1), arg.slice(0, i))) S.confirm = null; },
  gangbank: arg => {
    const input = document.querySelector("#app [name=amount]"), amount = Number(input.value);
    if (Number.isInteger(amount) && amount > 0 && send("cnr:gang:bank", arg, amount)) input.value = "";
    else input.focus();
  },
  gangleave: () => { if (send("cnr:gang:leave")) S.confirm = null; },
  gangdisband: arg => { if (send("cnr:gang:disband", arg)) S.confirm = null; },
  forget: () => send("cnr:forget"),
  copy: async () => {
    try { await navigator.clipboard.writeText(S.catalog.discord); S.copy = "ui_copied"; }
    catch { S.copy = "ui_manual"; }
    render();
  },
  lang: arg => call("lang", arg),
  select: arg => {
    const who = document.querySelector("#app [name=who]");
    who.value = arg; S.confirm = null;
    who.focus();
  },
  admin: arg => {
    const field = name => clean(document.querySelector(`#app [name=${name}]`).value);
    const [, action, amount] = arg.split(":"), who = field("who");
    S.confirm = null;
    if (who) send("cnr:admin", action, who, Number(amount), field("reason"));
    else document.querySelector("#app [name=who]").focus();
  },
  sub: arg => { S.sub = arg; },
  who: arg => { S.who = Number(arg); },
  test: arg => {
    const [action, value = ""] = arg.split(":");
    call("test", action, testWho().id, value);
  },
  place: arg => {
    const [action, id] = arg.split(":");
    call("place", id || action);
  },
  bots: arg => send("cnr:dev:bots", Number(arg)),
  mark: () => {
    const input = document.querySelector("#app [name=mark]");
    call("test", "mark", obj(S.test).me, clean(input.value).slice(0, 60));
    input.value = "";
  },
  unban: arg => send("cnr:admin", "unban", arg, 0, ""),
};

document.addEventListener("click", e => {
  const el = e.target.closest("[data-act]");
  if (!el || el.getAttribute("aria-disabled") === "true" || !Object.hasOwn(ACTIONS, el.dataset.act)) return;
  if (el.dataset.act !== "bind") { keyWait = null; keyMsg = ""; }
  ACTIONS[el.dataset.act](el.dataset.arg);
  render();
});

document.addEventListener("submit", e => {
  e.preventDefault();
  const form = e.target, c = S.catalog;
  if (form.dataset.form === "chat" || form.dataset.form === "gangchat") {
    const input = form.elements.chat, text = clean(input.value);
    if (text && send(form.dataset.form === "chat" ? "cnr:party:chat" : "cnr:gang:chat", text)) input.value = "";
    return;
  }
  if (form.dataset.form === "gang") {
    const name = clean(form.elements.name.value), tag = clean(form.elements.tag.value);
    if (e.submitter?.getAttribute("aria-disabled") === "true") return;
    if (name && tag) send("cnr:gang:create", name, tag, S.gangColour || list(obj(c.gang).colours)[0]?.key);
    else form.elements[name ? "tag" : "name"].focus();
    return;
  }
  if (form.dataset.form === "mark") return ACTIONS.mark();
  if (form.dataset.form === "admin" || form.dataset.form === "none") return; // Enter w polu nic nie robi, decyduje przycisk
  const p0 = form.elements.p0, p1 = form.elements.p1, p2 = form.elements.p2, password = p1.value;
  const access = form.elements.access;
  const length = new TextEncoder().encode(password).length; // serwer liczy bajty
  S.error = length < c.passwordMin || length > c.passwordMax ? t("ui_pass_length", c.passwordMin, c.passwordMax)
    : /\s/.test(password) ? t("ui_pass_spaces") // komendy /login nie przyjmą spacji
    : p2 && p2.value !== password ? t("ui_pass_match")
    : access && !access.value ? t("ui_access_needed") : "";
  if (!S.error && access) send("cnr:access", access.value);
  if (!S.error && !(p0 && !p0.value) && (p0 ? send("cnr:password", p0.value, password) : send("cnr:auth", form.dataset.mode + (form.elements.remember?.checked ? "Save" : ""), password))) {
    for (const p of [p0, p1, p2, access]) if (p) p.value = "";
  }
  render();
});

window.addEventListener("blur", () => { if (cameraTab) close(); });
document.addEventListener("mousedown", e => {
  if (!cameraTab || e.button !== 0 || !e.target.matches(".backdrop")) return;
  e.preventDefault();
  dragX = e.clientX;
});
document.addEventListener("mouseup", () => { dragX = null; });

// strzałki: po kafelkach menu głównego; poza nim góra/dół po rzeczach w menu, lewo/prawo po zakładkach (w kolorach i przełącznikach: po nich)
// Pad przysyła te same klawisze jako zdarzenia bez isTrusted (RECEIVE.pad).
document.addEventListener("keydown", e => {
  if (!S.menu) return;
  if (e.isTrusted && S.pad) { S.pad = false; render(); }
  if (keyWait) {
    e.preventDefault();
    if (e.key === "Escape" || e.key === "Backspace") {
      keyWait = null; keyMsg = ""; render();
      return;
    }
    if (!e.isTrusted) return; // pad bez zmian
    const name = e.key.toUpperCase(), allowed = list(S.catalog.bindable);
    if (name.length !== 1 || !allowed.includes(name)) {
      keyMsg = t("ui_key_bad", allowed.join(", "));
      render();
      return;
    }
    const other = keyWait === "medkit" ? "vest" : "medkit", old = keyPrefs[keyWait];
    if (keyPrefs[other] === name) keyPrefs[other] = old; // zajęty klawisz: zamiana miejscami
    keyPrefs[keyWait] = name;
    keyWait = null; keyMsg = "";
    saveKeys();
    call("keys", keyPrefs.medkit, keyPrefs.vest);
    render();
    return;
  }
  if (e.key === "Escape") return close();
  const at = document.activeElement, typing = e.isTrusted && at.tagName === "INPUT";
  // przytrzymany Backspace w polu ma tylko skasować tekst
  if (e.key === "Backspace" && S.menu !== "login" && !(typing && (at.value || e.repeat))) {
    e.preventDefault();
    return back();
  }
  // Enter na wybranym aucie lub stroju przechodzi do przycisku kupna
  const buy = e.key === "Enter" && at.matches(".pick .item") && document.querySelector("#app .buy .btn");
  if (buy) { e.preventDefault(); return buy.focus(); }
  if (cameraTab && !typing && !e.ctrlKey && !e.altKey && !e.metaKey) {
    const action = { j: "left", l: "right", i: "in", k: "out" }[e.key.toLowerCase()];
    if (action) {
      e.preventDefault();
      return call("camera", action);
    }
  }
  const dir = { ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 }[e.key];
  if (!dir) return;
  const horizontal = e.key === "ArrowLeft" || e.key === "ArrowRight";
  if (horizontal && at.tagName === "INPUT") return;
  e.preventDefault();
  const step = (all, from) => all[(from + dir + all.length) % all.length];
  const tiles = [...document.querySelectorAll("#app .root button")];
  if (tiles.length) {
    const i = Math.max(0, tiles.indexOf(at)), rows = Math.ceil(tiles.length / COLUMNS);
    const row = (Math.floor(i / COLUMNS) + dir + rows) % rows;
    return (horizontal ? step(tiles, i) : tiles[Math.min(row * COLUMNS + i % COLUMNS, tiles.length - 1)]).focus();
  }
  if (horizontal) {
    const group = at.closest(".swatches, .seg, .acts, .actions");
    if (group) return step([...group.querySelectorAll("button")], [...group.querySelectorAll("button")].indexOf(at)).focus();
    const tabs = tabsOf(S.menu);
    if (tabs.length > 1 && S.menu !== "main") setTab(step(tabs, tabs.indexOf(S.tab)));
    return;
  }
  const all = [...document.querySelectorAll("#app :is(main, .root) :is(button, input)")]
    .filter(el => !el.matches(".swatch:not([aria-pressed=true]), .seg button:not([aria-pressed=true])"));
  if (!all.length) return document.querySelector("#app main")?.scrollBy(0, dir * 60);
  const from = all.indexOf(at);
  const next = step(all, from < 0 ? (dir > 0 ? -1 : 0) : from);
  next.focus();
  if (next.dataset.act === "car") next.scrollIntoView({ block: "nearest" });
});

document.addEventListener("focusin", e => {
  // Strzałki wybierają tak jak kliknięcie.
  const { act, arg } = e.target.dataset;
  if (act === "look") call("camera", "look", Number(arg.split(":")[1]));
  if (act === "outfit" && Number(arg) !== S.outfit || act === "car" && arg !== S.car) {
    ACTIONS[act](arg);
    render();
  } else describe();
});

// mousemove, nie mouseover: przewinięcie pod nieruchomym kursorem nie może przejąć zaznaczenia
document.addEventListener("mousemove", e => {
  if (dragX !== null && e.buttons === 1) {
    call("camera", "drag", e.clientX - dragX);
    dragX = e.clientX;
    return;
  }
  dragX = null;
  const el = e.target.closest(".item:not(.pick .item)");
  if (el && el !== document.activeElement && document.activeElement?.tagName !== "INPUT") el.focus({ preventScroll: true });
});

// ---------- dane od skryptu ----------

const timeouts = {};
function later(name, ms, fn) {
  clearTimeout(timeouts[name]);
  timeouts[name] = setTimeout(() => { fn(); render(); }, ms);
}

let deltaId = 0, noteId = 0;
function changed(old, fresh) {
  if (!num(old.stars) && fresh.stars > 0) show("flee");
  for (const kind of ["money", "cash"]) {
    const value = num(fresh[kind]) - num(old[kind]);
    if (!value) continue;
    const entry = { kind, value, id: ++deltaId };
    S.delta = [...S.delta.filter(d => d.kind !== kind), entry];
    setTimeout(() => { S.delta = S.delta.filter(d => d !== entry); render(); }, 2500);
  }
  // wpłata to przesunięcie, nie zysk ani strata
  if (S.delta.length === 2 && S.delta[0].value === -S.delta[1].value) S.delta = [];
}

const RECEIVE = {
  workshop: d => { S.workshop = d; S.paint = [-1, -1, -1, -1, -1]; },
  nitro: d => { S.nitro = num(d.shots) > 0 ? d : null; },
  pad: d => {
    S.pad = true;
    if (!S.menu) return;
    const at = document.activeElement;
    const free = at.dispatchEvent(new KeyboardEvent("keydown", { key: d.key, bubbles: true, cancelable: true }));
    if (free && d.key === "Enter") at.click();
  },
  texts: d => { S.texts = obj(d.list); S.lang = d.lang; S.error = ""; document.documentElement.lang = d.lang || "en"; },
  // w grze tablice z Lua dochodzą jako obiekty, także te zagnieżdżone
  catalog: d => { S.catalog = { ...EMPTY_CATALOG, ...d, colours: list(d.colours).map(list) }; syncKeys(d.bindable); },
  account: d => {
    S.account = d;
    if (!d.tryKey || S.keyTried || S.state) return;
    S.keyTried = true;
    try {
      const value = localStorage.getItem("cnr.login");
      localStorage.removeItem("cnr.login");
      if (/^[0-9a-f]{64}$/.test(value)) send("cnr:key", value);
    } catch { /* Formularz działa bez pamięci strony. */ }
  },
  loginKey: d => {
    try {
      if (d.value) localStorage.setItem("cnr.login", d.value);
      else localStorage.removeItem("cnr.login");
    } catch { /* Bez zapisu przy kolejnym wejściu będzie potrzebne hasło. */ }
  },
  adminPassword: () => { S.adminPassword = true; },
  lobby: d => { S.lobby = { ...d, ends: Date.now() + num(d.ms) }; },
  state: d => {
    const old = S.state;
    if (old?.role !== d.role) S.outfit = null;
    S.state = d;
    if (old) changed(old, d);
  },
  cars: d => { S.cars = d; },
  garage: d => { S.activeCar = d.active; },
  skin: d => { S.skin = d; },
  look: d => { S.look = d; },
  ammo: d => { S.ammo = d; },
  inventory: d => { S.inventory = d; },
  vests: d => { S.vests = obj(d.list); },
  kits: d => { S.kits = obj(d.list); },
  daily: d => { S.daily = d.day ? d : null; S.dailyEnds = Date.now() + num(d.left) * 1000; },
  achievements: d => { S.achievements = d; },
  events: d => { S.events = d; S.eventsEnds = Date.now() + num(d.ms); },
  redzones: d => { S.redzones = d; S.zoneEnds = Date.now() + num(d.ms); },
  party: d => { S.party = d; },
  gang: d => { S.gang = d; if (filled(d)) S.gangInvite = null; },
  gangs: d => { S.gangs = d; },
  command: d => { S.command = d.text; },
  ganginvite: d => {
    S.gangInvite = d;
    later("ganginvite", num(d.ms), () => { S.gangInvite = null; });
  },
  invite: d => {
    S.invite = d; S.inviteEnds = Date.now() + num(d.ms);
    later("invite", num(d.ms), () => { S.invite = null; });
  },
  admin: d => { S.admin = d.players ? d : null; },
  test: d => {
    S.test = d.players ? d : null;
    if (!list(d.players).some(p => p.id === S.who)) S.who = null; // ID może dostać ktoś nowy
    if (S.menu && S.tab === "test") call("testplaces");
  },
  testplaces: d => { S.testPlaces = list(d.list); },
  players: d => { S.players = d; },
  board: d => { S.board = !!d.on; },
  wanted: d => { S.wanted = d; },
  race: d => { S.race = d.of ? { ...d, started: Date.now() - num(d.ms) } : null; },
  drift: d => { S.drift = d.mult ? d : null; },
  driftEnd: d => { S.driftEnd = d; later("drift", 5000, () => { S.driftEnd = null; }); },
  trucker: d => { S.trucker = d; },
  job: d => { S.job = d.kind || d.text ? d : null; },
  export: d => { S.export = d.model ? d : null; },
  prompt: d => { S.prompt = d; },
  tasks: () => { if (!S.menu && hudTasks()) setHud("tasks:" + (hudPrefs.tasks === "show" ? "hide" : "show")); },
  timer: d => {
    // powtórka od serwera nie cofa paska do pełna
    if (d.ms > 0) S.timers[d.key] = { ms: Math.max(d.ms, num(S.timers[d.key]?.ms)), ends: Date.now() + d.ms };
    else delete S.timers[d.key];
  },
  rob: d => { S.rob = d.cash === undefined ? null : d; },
  drop: d => { S.drop = d.cash ? d : null; },
  dead: d => { S.dead = d.text ? d : null; S.deadEnds = d.ms > 0 ? Date.now() + d.ms : 0; },
  toast: d => {
    const text = String(d.text ?? "");
    const icon = /^\{FF5555\}/i.test(text) ? "alert" : /^\{55FF55\}/i.test(text) ? "ok" : "info";
    // kolor całego tekstu przejmuje kafelek z ikoną
    const note = { id: ++noteId, text: text.replace(/^\{[0-9a-f]{6}\}/i, ""), icon, topic: topic(d.key, icon), ms: 3500 + 50 * text.length };
    const same = text => text.replace(/\d+\.\.\.$/, ""); // odliczanie 3... 2... 1... to jedno powiadomienie
    S.menuNotes = !!S.menu;
    S.notes = [...S.notes.filter(n => same(n.text) !== same(note.text)), note];
  },
  levelup: d => { S.levelup = d; later("levelup", 7000, () => { S.levelup = null; }); },
};
const LISTS = new Set(["players", "wanted"]); // te przychodzą jako lista, reszta jako obiekt

window.Events.Subscribe("cnr", (name, data) => {
  if (name === "open") { S.pad = !!obj(data).pad; return openMenu(obj(data).menu); }
  if (!Object.hasOwn(RECEIVE, name)) return;
  RECEIVE[name](LISTS.has(name) ? list(data) : obj(data));
  render();
});

window.addEventListener("resize", render); // miejsce na panel zadań zależy od wysokości ekranu

// odliczania
setInterval(() => {
  const now = Date.now();
  let ended = false;
  for (const [key, timer] of Object.entries(S.timers)) if (now >= timer.ends) { delete S.timers[key]; ended = true; }
  if (S.menu === "login" && S.lobby?.ms || ended || Object.keys(S.timers).length || S.dead || liveInvite() || (S.menu && (S.tab === "daily" || S.tab === "fun"))) render();
}, 250);
