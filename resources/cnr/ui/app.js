"use strict";

// ---------- menu ----------

// Lista pod M używa wyłącznie danych, które HUD już otrzymał.
function rootView(tabs) {
  const s = st(), cars = carInfo(), tasks = list(S.daily?.tasks);
  const info = {
    profile: s.level && t("ui_level", s.level),
    daily: tasks.length && tasks.filter(task => !unfinished(task)).length + " / " + tasks.length,
    work: s.role && roleName(s.role),
    mycars: S.cars && cars.owned.length + " / " + cars.slots,
    party: list(S.party?.members).length, gang: S.gang?.tag,
    wanted: list(S.wanted).length,
  };
  return h("nav.root", { "data-k": "root" }, tabs.map((tab, i) => h("button.item", {
    type: "button", "data-act": "tab", "data-arg": tab, "data-k": tab,
    "aria-keyshortcuts": i < 9 ? String(i + 1) : null,
  }, h("span.idx", null, String(i + 1).padStart(2, "0")), glyph(tab),
    h("span.name", null, t("ui_tab_" + tab)), h("span.count", null, info[tab] || ""), h("span.next", null, "›"))));
}

function controls(content, root) {
  const arrows = keys => keys.map(([label, angle]) => h("kbd", { "aria-label": label, style: "--angle:" + angle + "deg" }, glyph("arrow")));
  const vertical = [["↑", -90], ["↓", 90]], horizontal = [["←", 180], ["→", 0]];
  const keys = { move: arrows(vertical), shortcuts: root && !S.pad && "1–9",
    tab: S.menu !== "main" && tabsOf(S.menu).length > 1 && arrows(horizontal), ok: S.pad ? "A" : "Enter", back: S.pad ? "B" : root ? "Esc" : "Backspace" };
  return h("div.controls", null,
    content && content.querySelector("[data-desc]:not([data-desc=''])") && h("footer", { "data-k": "foot" }),
    h("div.hints", null, Object.entries(keys).map(([k, key]) => key && h("span", null, Array.isArray(key) ? key : h("kbd", null, key), t(k === "back" && root ? "ui_close" : "ui_hint_" + k)))),
    characterTab() && h("div", null, t(S.pad ? "ui_camera_pad" : "ui_camera_keys")));
}

function menu() {
  if (!S.menu) return null;
  if (S.menu === "login") return arrival();
  const tabs = tabsOf(S.menu);
  const main = S.menu === "main", root = main && !S.tab;
  const classic = main && S.tab === "mycars" && carInfo();
  const title = main ? t("ui_tab_" + S.tab) : t("place_" + S.menu);
  const body = root ? null : S.state ? [...VIEWS[S.tab](), robButton()] : [note(t("ui_loading"))];
  const content = !root && h("main", { "data-k": "body-" + S.tab }, body);
  return h("div.backdrop", { "data-k": "menu-" + S.menu, class: root ? "classic directory" : classic ? "classic" : "left" },
    h("div.panel", { role: "dialog", "aria-label": root ? t("ui_menu_main") : title, class: S.menu },
      h("header", null, h("div.identity", null, main && !root
        && h("button.back", { type: "button", "data-act": "back", "data-k": "back", "aria-label": t("ui_hint_back") }, glyph("back")),
        logo(), h("h1", null, root ? t("ui_menu_main") : classic ? t("ui_classic_garage") : title)),
        root && S.account?.name && h("bdi.nick", null, S.account.name),
        root && S.state && h("span.balance", null, money(S.state.money)),
        classic && h("span.capacity", null, classic.owned.length + " / " + classic.slots),
        h("button.close", { type: "button", "data-act": "close", "aria-label": t("ui_close") }, h("kbd", null, "Esc"))),
      root ? rootView(tabs) : !main && tabs.length > 1 && h("nav", { "data-k": "nav", role: "tablist" }, tabs.map(tab => h("button", {
        type: "button", role: "tab", "data-act": "tab", "data-arg": tab, "data-k": tab, "aria-selected": String(tab === S.tab),
      }, t("ui_tab_" + tab)))),
      content, controls(content, root)));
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
  buyTruck: arg => send("cnr:car:buy", arg, S.catalog.colours[0][0]),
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

// strzałki: po liście menu głównego; poza nim góra/dół po rzeczach w menu, lewo/prawo po zakładkach (w kolorach i przełącznikach: po nich)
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
  if (S.menu === "main" && !S.tab && !e.repeat && !e.altKey && !e.ctrlKey && !e.metaKey && /^[1-9]$/.test(e.key)) {
    e.preventDefault();
    return document.querySelectorAll("#app .root button")[Number(e.key) - 1]?.click();
  }
  const dir = { ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 }[e.key];
  if (!dir) return;
  const horizontal = e.key === "ArrowLeft" || e.key === "ArrowRight";
  if (horizontal && at.tagName === "INPUT") return;
  e.preventDefault();
  const step = (all, from) => all[(from + dir + all.length) % all.length];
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
  timeouts[name] = setTimeout(() => { delete timeouts[name]; fn(); render(); }, ms);
}

let deltaId = 0, noteId = 0;
function changed(old, fresh) {
  if (!num(old.stars) && fresh.stars > 0) {
    S.showFlee = true;
    later("flee", 8000, () => { S.showFlee = false; });
  }
  for (const kind of ["money", "cash"]) {
    const value = num(fresh[kind]) - num(old[kind]);
    if (!value) continue;
    const entry = { kind, value, id: ++deltaId };
    S.delta = [...S.delta.filter(d => d.kind !== kind), entry];
    later("delta-" + kind, 2500, () => { S.delta = S.delta.filter(d => d !== entry); });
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
  catalog: d => { S.catalog = readCatalog(d); syncKeys(d.bindable); },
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
  garage: d => { S.activeCar = d.active; },
  vests: d => { S.vests = obj(d.list); },
  kits: d => { S.kits = obj(d.list); },
  daily: d => { S.daily = d.day ? d : null; S.dailyEnds = Date.now() + num(d.left) * 1000; },
  events: d => { S.events = d; S.eventsEnds = Date.now() + num(d.ms); },
  redzones: d => { S.redzones = d; S.zoneEnds = Date.now() + num(d.ms); },
  gang: d => { S.gang = d; if (filled(d)) S.gangInvite = null; },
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
  board: d => { S.board = !!d.on; },
  race: d => { S.race = d.of ? { ...d, started: Date.now() - num(d.ms) } : null; },
  drift: d => { S.drift = d.mult ? d : null; },
  driftEnd: d => { S.driftEnd = d; later("drift", 5000, () => { S.driftEnd = null; }); },
  job: d => { S.job = d.kind || d.text ? d : null; },
  export: d => { S.export = d.model ? d : null; },
  tasks: () => { if (!S.menu && hudTasks()) setHud("tasks:" + (hudPrefs.tasks === "show" ? "hide" : "show")); },
  timer: d => {
    if (d.ms > 0) S.timers[d.key] = Date.now() + d.ms;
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
const SNAPSHOTS = new Set(["cars", "skin", "look", "ammo", "inventory", "achievements", "party", "gangs", "trucker", "prompt"]);

window.Events.Subscribe("cnr", (name, data) => {
  if (name === "open") {
    const { pad, menu } = obj(data);
    S.pad = !!pad;
    return openMenu(menu);
  }
  if (name === "players" || name === "wanted") S[name] = list(data);
  else if (SNAPSHOTS.has(name)) S[name] = obj(data);
  else if (Object.hasOwn(RECEIVE, name)) RECEIVE[name](obj(data));
  else return;
  render();
});

window.addEventListener("resize", render); // miejsce na panel zadań zależy od wysokości ekranu

// Liczniki startują w różnych momentach sekundy.
let lastTick = Date.now();
function updateClocks() {
  const now = Date.now();
  const changed = (ends, unit = 1000) => ends > lastTick &&
    Math.ceil((ends - now) / unit) !== Math.ceil((ends - lastTick) / unit);

  let refresh = changed(S.deadEnds) || liveInvite();
  if (S.menu === "login") refresh ||= changed(S.lobby?.ends);
  if (S.menu && S.tab === "daily") refresh ||= changed(S.dailyEnds);
  if (S.menu && S.tab === "fun") refresh ||= changed(S.zoneEnds) || changed(S.eventsEnds, 60000);
  if (S.race) refresh ||= Math.ceil((now - S.race.started) / 1000) !== Math.ceil((lastTick - S.race.started) / 1000);

  for (const key in S.timers) {
    const ends = S.timers[key];
    if (now >= ends) delete S.timers[key];
    refresh ||= changed(ends);
  }
  lastTick = now;
  if (refresh) render();
}
setInterval(updateClocks, 250);
