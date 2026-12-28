"use strict";
// Strona tylko wyświetla i zgłasza zamiary. Cały widok powstaje z `S` funkcją view(),
// a morph() nanosi różnice na żywy DOM, więc pola, fokus i przewijanie przetrwają nowe dane.

const TABS = {
  login: [],
  main: ["profile", "daily", "achievements", "work", "fun", "mycars", "party", "wanted", "settings", "admin"],
  base: ["role", "cars", "mycars", "weapons", "goods", "outfits", "look", "bank"],
  market: ["weapons"], dealer: ["cars", "mycars"], guns: ["weapons", "goods"], clothes: ["outfits", "look"], bank: ["bank"],
  food: ["goods"], shop: ["goods"], bar: ["goods"], club: ["goods"],
  hospital: ["goods", "service"], police: ["role", "outfits", "goods", "service"], garage: ["goods", "mycars"],
};
// zakładkę admina widzi tylko ktoś, komu serwer przysłał jej dane
const tabsOf = menu => TABS[menu].filter(tab => tab !== "admin" || S.admin);
const JOBS = { civ: "courier", cop: "patrol", med: "patient" };
const SERVICE_JOBS = { cop: "witness", med: "blood" };
const EMPTY_CATALOG = { cars: [], weapons: [], goods: [], skins: {}, colours: [] };
const INFO_MS = 6000; // tyle widać poziom i XP po zmianie

const S = {
  texts: {}, lang: "en", catalog: EMPTY_CATALOG, timers: {}, delta: [], infoUntil: 0,
  menu: null, tab: null, filter: "cars", car: null, colour: null, confirm: null, mode: null, error: "", notes: [],
};

// ---------- pomocnicze ----------

const list = v => Array.isArray(v) ? v : v && typeof v === "object" ? Object.values(v) : [];
const obj = v => v && typeof v === "object" && !Array.isArray(v) ? v : {};
const filled = v => Object.keys(obj(v)).length ? v : null;
const num = v => Number(v) || 0;

function t(key, ...args) {
  const text = S.texts[key];
  if (text === undefined) return key;
  return String(text).replace(/%(%|s|d)/g, (_, c) => c === "%" ? "%" : String(args.shift() ?? ""));
}

const money = n => (n < 0 ? "-$" : "$") + String(Math.abs(Math.trunc(num(n)))).replace(/\B(?=(\d{3})+(?!\d))/g, S.lang === "pl" ? "\u00a0" : ",");
const dec = v => S.lang === "pl" ? String(v).replace(".", ",") : String(v);
const distance = m => m === undefined || m === null ? "–" : m >= 1000 ? dec((m / 1000).toFixed(1)) + " km" : Math.round(m) + " m";
function clock(ms) {
  const s = Math.max(0, Math.ceil(ms / 1000));
  const two = n => String(n).padStart(2, "0");
  return s >= 3600 ? `${Math.floor(s / 3600)}:${two(Math.floor(s / 60) % 60)}:${two(s % 60)}` : `${Math.floor(s / 60)}:${two(s % 60)}`;
}

// h("div.a.b", {attr}, dzieci...) ; dzieci tekstowe zawsze jako węzły tekstu, nigdy HTML
const SVG = "http://www.w3.org/2000/svg";
function h(spec, attrs, ...children) {
  const [tag, ...classes] = spec.split(".");
  const el = tag === "svg" || tag === "path" ? document.createElementNS(SVG, tag) : document.createElement(tag || "div");
  const cls = [...classes, attrs?.class].filter(Boolean).join(" ");
  if (cls) el.setAttribute("class", cls);
  for (const [name, value] of Object.entries(attrs || {})) {
    if (name === "class" || value === false || value === null || value === undefined) continue;
    el.setAttribute(name, value === true ? "" : value);
  }
  for (const c of children.flat(3)) {
    if (c === false || c === null || c === undefined || c === "") continue;
    el.appendChild(typeof c === "object" ? c : document.createTextNode(String(c)));
  }
  return el;
}

// tekst z kodami {RRGGBB}
function rich(text) {
  const parts = String(text ?? "").split(/\{([0-9A-Fa-f]{6})\}/);
  return parts.map((part, i) => i % 2 || !part ? null
    : h("span", { style: i ? `color:#${parts[i - 1]}` : null }, part));
}

function morph(old, fresh) {
  if (old.nodeType === 3) {
    if (old.data !== fresh.data) old.data = fresh.data;
    return;
  }
  for (const { name } of [...old.attributes]) if (!fresh.hasAttribute(name)) old.removeAttribute(name);
  for (const { name, value } of [...fresh.attributes]) if (old.getAttribute(name) !== value) old.setAttribute(name, value);
  const same = (a, b) => a.nodeName === b.nodeName && (a.nodeType !== 1 || a.getAttribute("data-k") === b.getAttribute("data-k"));
  const wanted = [...fresh.childNodes];
  wanted.forEach((node, i) => {
    let found = null;
    for (let j = i; j < old.childNodes.length; j++) {
      if (same(old.childNodes[j], node)) { found = old.childNodes[j]; break; }
    }
    if (!found) old.insertBefore(node, old.childNodes[i] || null);
    else {
      if (found !== old.childNodes[i]) old.insertBefore(found, old.childNodes[i]);
      morph(found, node);
    }
  });
  while (old.childNodes.length > wanted.length) old.lastChild.remove();
}

// ---------- rozmowa ze skryptem ----------

const call = (...args) => window.Events.Call("cnr:ui:page", args);

const sentAt = {};
function send(event, ...args) {
  const key = event + JSON.stringify(event === "cnr:auth" ? args.slice(0, 1) : event === "cnr:password" ? "" : args); // hasła nie zapamiętujemy
  if (Date.now() - (sentAt[key] || 0) < 600) return false; // podwójne kliknięcie
  sentAt[key] = Date.now();
  call("send", event, ...args);
  return true;
}

let previewed = "", cameraTab = "", dragX = null;
const characterTab = () => S.tab === "outfits" || S.tab === "look";
function syncPreview() {
  const tab = characterTab() ? S.tab : "";
  if (cameraTab !== tab) {
    dragX = null;
    cameraTab = tab;
    call("camera", tab || "off");
  }
  const on = (S.menu === "dealer" || S.menu === "base") && S.tab === "cars" && S.car;
  const next = on ? [S.car, S.colour] : [];
  const key = next.join(" ");
  if (key === previewed) return;
  previewed = key;
  call("preview", ...next);
}

// ---------- klocki ----------

const STAR = "M12 1.5l3 6.9 7.5.7-5.7 5 1.7 7.4L12 17.6l-6.5 3.9 1.7-7.4-5.7-5 7.5-.7z";
const LOCK = "M7 10V7a5 5 0 0 1 10 0v3h1.5v11h-13V10zm2 0h6V7a3 3 0 0 0-6 0z";
const icon = (path, cls) => h("svg", { viewBox: "0 0 24 24", class: cls, "aria-hidden": "true" }, h("path", { d: path }));
function stars(n, max) {
  return h("span.stars", { "data-k": "stars" + num(n), "aria-label": `${t("ui_stars")} ${num(n)}/${max}` },
    Array.from({ length: max }, (_, i) => icon(STAR, i < n ? "on" : "off")));
}
const lock = level => h("span.lock", null, icon(LOCK), t("ui_level_short", level));

const bar = (ratio, cls) => h("div.bar", { class: cls }, h("i", { style: `width:${Math.max(0, Math.min(1, ratio || 0)) * 100}%` }));

// przycisk; reason = czemu nie wolno. aria-disabled zamiast disabled, żeby dało się go zaznaczyć i przeczytać powód
function button(label, act, arg, opts = {}) {
  return h("button.btn", {
    type: opts.submit ? "submit" : "button", "data-act": act, "data-arg": arg, "data-k": opts.k || `${act}:${arg ?? ""}`,
    class: opts.cls, "aria-disabled": opts.reason ? "true" : null, "data-desc": opts.reason || opts.desc, "data-bad": !!opts.reason,
    "aria-pressed": opts.pressed === undefined ? null : String(opts.pressed),
  }, label);
}

// cały wiersz listy jako przycisk: nazwa z lewej, cena lub stan z prawej
function item(k, act, arg, name, right, opts = {}) {
  return h("li", { "data-k": k }, h("button.item", {
    type: "button", "data-act": act, "data-arg": arg, class: opts.cls, "data-desc": opts.reason || opts.desc, "data-bad": !!opts.reason,
    tabindex: opts.tabindex, "aria-disabled": opts.reason || opts.off ? "true" : null, "aria-pressed": opts.pressed === undefined ? null : String(opts.pressed),
  }, h("span.name", null, name), h("span.right", null, right)));
}

const note = (text, k) => h("p.note", { "data-k": k }, text);
const head = (text, side) => h("div.head", { "data-k": "h:" + text }, h("h2", null, text), side && h("span.side", null, side));
const row = (k, main, meta, ...actions) => h("li.row", { "data-k": k },
  h("div.main", null, h("div", null, main), meta && h("small", null, meta)), h("div.acts", null, actions));

function colourHex(n) {
  const pair = list(S.catalog.colours).find(c => c[0] === n);
  return pair && /^[0-9A-Fa-f]{6}$/.test(pair[1]) ? "#" + pair[1] : "#555555";
}

// ---------- zakładki ----------

const st = () => S.state || {};
const roleName = role => t("role_" + (role || "none"));
const needClean = () => st().stars > 0 ? t("ui_need_clean") : null;
function xpInfo() {
  const s = st(), max = s.level >= num(S.catalog.maxLevel);
  return { max, ratio: max ? 1 : (s.xp - s.levelXp) / (s.nextXp - s.levelXp), left: Math.max(0, s.nextXp - s.xp) };
}

function carInfo() {
  const owned = list(obj(S.cars).list);
  const base = obj(S.catalog.slots);
  const slots = num(obj(S.cars).slots) || num(base.base) + (base.every ? Math.floor(num(st().level) / base.every) : 0);
  return { owned, slots, free: Math.max(0, slots - owned.length), has: key => owned.some(c => c.key === key) };
}

// czemu nie można czegoś kupić (null = można)
function buyReason(thing) {
  const s = st();
  if (num(s.level) < thing.level) return t("ui_need_level", thing.level);
  if (num(s.money) < thing.price) return t("ui_need_money", money(thing.price - num(s.money)));
  return null;
}

// wszystko, co odblokowuje poziom: [{level, name}]
function unlocks() {
  const c = S.catalog, role = st().role || "civ", out = [];
  for (const items of [c.cars, c.weapons, c.goods]) {
    for (const thing of list(items)) out.push({ level: thing.level, name: t("item_" + thing.key) });
  }
  for (const skin of list(obj(c.skins)[role])) out.push({ level: skin.level, name: t("skin_" + skin.model) });
  const every = obj(c.slots).every;
  for (let l = every; every && l <= num(c.maxLevel); l += every) out.push({ level: l, name: t("ui_slot_unlock") });
  return out;
}

function unlockList(entries, level, k) {
  const levels = [...new Set(entries.map(e => e.level))].sort((a, b) => a - b);
  return h("ul.unlocks", { "data-k": k }, levels.map(l => h("li", { "data-k": k + l, class: l <= level ? "got" : "" },
    h("b", null, t("ui_level_short", l)),
    h("span", null, entries.filter(e => e.level === l).map(e => e.name).join(", ")))));
}

function shelf(things, kind, blocked) {
  return h("ul.items", { "data-k": kind }, things.map(thing => {
    const reason = blocked || buyReason(thing);
    return item(thing.key, kind, thing.key, t("item_" + thing.key),
      [num(st().level) < thing.level && lock(thing.level), h("b", null, money(thing.price))],
      { reason, desc: t("ui_hint_" + kind) });
  }));
}

// wiersz wyzwania albo osiągnięcia z paskiem postępu
const taskRow = (task, label) => h("li.task", { "data-k": task.key, class: task.progress >= task.goal ? "done" : "" },
  h("div.line", null, h("span", null, label), h("b", null, t("ui_progress", task.progress, task.goal))),
  bar(task.progress / task.goal),
  h("small", null, `${money(task.money)} · ${task.xp} XP`));

function serviceBlock() {
  const role = st().role;
  const reason = !role ? t("ui_need_role") : role === "civ" && obj(S.job).kind !== "courier" ? t("ui_service_note") : null;
  return h("ul.items", { "data-k": "service" },
    role === "cop" && (S.menu === "police" || S.menu === "base") && item("gear", "gear", "", t("ui_gear"), null, { desc: t("ui_gear_note") }),
    item("service", "service", "", t("ui_service"), null, { reason, desc: t("ui_service_note") }));
}

const VIEWS = {
  profile() {
    const s = st(), x = xpInfo(), all = unlocks();
    const next = [...new Set(all.map(e => e.level).filter(l => l > s.level))].sort((a, b) => a - b).slice(0, 3);
    return [
      h("div.hero", null, h("strong.big", null, t("ui_level", s.level)), h("span", null, roleName(s.role))),
      bar(x.ratio),
      note(x.max ? t("ui_max_level") : t("ui_next_xp", x.left), "xp"),
      !s.stars && S.catalog.useKey && h("p.lead", { "data-k": "base" },
        h("strong", null, t("ui_base")), h("br"), t("ui_base_use", S.catalog.useKey)),
      !x.max && next.length ? [head(t("ui_next_unlocks")), unlockList(all.filter(e => next.includes(e.level)), s.level, "next")] : null,
      head(t("ui_all_unlocks")),
      unlockList(all, s.level, "all"),
    ];
  },

  daily() {
    const d = S.daily;
    if (!d) return [note(t("ui_loading"))];
    const day = obj(d.day), all = obj(d.all);
    return [
      h("div.hero", null,
        h("strong.big", null, `x${dec(num(day.bonus))}`),
        h("span", null, h("small", null, t("ui_bonus_today")), t("day_" + day.key))),
      h("ul.tasks", null, list(d.tasks).map(task => taskRow(task, t("daily_" + task.key, task.goal)))),
      h("div.task.set", { class: all.done ? "done" : "" },
        h("div.line", null, h("span", null, t("ui_set_bonus")), h("b", null, all.done ? t("ui_set_done") : `${money(all.money)} · ${num(all.xp)} XP`)),
        h("small", null, t("ui_streak", num(d.streak)))),
      note(t("ui_time_left", clock(S.dailyEnds - Date.now())), "left"),
    ];
  },

  achievements() {
    const d = S.achievements;
    if (!d) return [note(t("ui_loading"))];
    return [
      head(t("ach_week")),
      list(d.top).map(board => {
        const rows = list(board.rows);
        return h("div.task", { "data-k": board.key }, h("strong", null, t("ach_" + board.key)),
          !rows.length && h("div", null, t("ach_empty")),
          rows.map((r, i) => h("div.line", null, h("bdi", null, `${i + 1}. ${r.name}`), h("b", null, r.score))));
      }),
      head(t("ui_tab_achievements")),
      h("ul.tasks", null, list(d.tasks).map(a => taskRow(a, t("ach_title", t("ach_" + a.key), a.tier)))),
    ];
  },

  // stan i redzone przychodzą przy otwarciu zakładki, odpowiedzi na przyciski jako toast
  fun() {
    const civ = st().role === "civ" ? null : t("ui_need_civ");
    const start = civ || needClean();
    const ev = S.events, rz = S.redzones, left = (ends, unit) => Math.ceil(Math.max(0, ends - Date.now()) / unit);
    return [
      head(t("ui_fun_events")),
      h("p.lead", { "data-k": "now" }, !ev ? t("ui_loading") : rich(ev.kind
        ? t("events_now", t("activity_" + ev.kind), left(S.eventsEnds, 60000))
        : t("events_next", Math.max(1, left(S.eventsEnds, 60000))))),
      head(t("ui_tab_fun")),
      h("ul.items.two", { "data-k": "fun" },
        S.timers.race ? item("race", "fun", "cnr:race:quit", t("ui_fun_race_quit"), null)
          : item("race", "fun", "cnr:race", t("ui_fun_race"), null, { reason: civ, desc: t("ui_fun_race_note") }),
        !S.timers.waves && item("waves", "fun", "cnr:waves", t("ui_fun_waves"), null, { reason: start, desc: t("ui_fun_waves_note") }),
        item("hill", "fun", "cnr:hill", t("ui_fun_hill"), null),
        item("case", "fun", "cnr:case", t("ui_fun_case"), null),
        item("market", "fun", "cnr:blackmarket", t("ui_fun_market"), null),
        item("manhunt", "fun", "cnr:manhunt", t("ui_fun_manhunt"), null, { desc: t("ui_fun_manhunt_note") })),
      head(t("ui_fun_redzone")),
      !rz ? note(t("ui_loading"), "rz") : [
        h("p.lead", { "data-k": "rz" }, rich(rz.ms
          ? t(rz.closing ? "rz_info_closing" : "rz_info", left(S.zoneEnds, 1000), rz.metres ?? "?")
          : t("rz_none"))),
        list(rz.always).map(a => h("p.note.tight", { "data-k": "rz" + a.key }, rich(t("rz_always_" + a.key, a.metres ?? "?")))),
        list(rz.top).map((r, i) => h("div.line", { "data-k": "top" + i },
          h("bdi", null, `${i + 1}. ${r.name}`), h("b", null, r.kills))),
      ],
    ];
  },

  work() {
    const s = st(), kind = JOBS[s.role], job = filled(S.job);
    if (!kind) return [note(t("ui_need_role"))];
    return [
      head(t("ui_job_now")),
      h("p.lead", null, job ? rich(job.text) : t("ui_job_" + kind)),
      h("ul.items", { "data-k": "job" }, job ? item("job", "quit", "", t("ui_job_quit"), null)
        : [kind, SERVICE_JOBS[s.role]].filter(Boolean).map(k => item(k === kind ? "job" : k, "job", k,
          t(k === kind ? "ui_job_start" : "ui_job_" + k), null, { reason: needClean() })),
        s.role === "civ" && !job && item("smuggle", "smuggle", "", t("ui_smuggle"), null, { reason: needClean() })),
      head(t("ui_tab_service")),
      serviceBlock(),
      s.role === "civ" && [
        head(t("ui_export")),
        filled(S.export)
          ? [h("p.lead", null, t("ui_export_wanted", S.export.model)), note(t("ui_reward", money(S.export.reward)), "reward")]
          : note(t("ui_export_none"), "noexport"),
      ],
    ];
  },

  service: () => [serviceBlock()],

  mycars() {
    const s = st(), { owned, slots, free } = carInfo(), civ = s.role === "civ";
    const canSell = S.menu === "dealer" || S.menu === "base";
    const reason = civ ? null : t("ui_need_civ");
    return [
      head(t("ui_tab_mycars"), t("ui_slots", free, slots)),
      !civ && note(reason, "civ"),
      !owned.length && note(t("ui_no_cars"), "none"),
      !canSell && civ && free > 0 && !s.stars && S.catalog.useKey && note(t("ui_base_cars", S.catalog.useKey), "base"),
      h("ul.rows", null, owned.map(car => {
        const price = Math.floor(num(list(S.catalog.cars).find(c => c.key === car.key)?.price) * num(S.catalog.sell));
        const name = [h("i.dot", { style: `background:${colourHex(car.colour)}` }), t("item_" + car.key)];
        if (S.confirm === "sell:" + car.key) {
          return row(car.key, name, t("ui_sell_confirm", money(price)),
            button(t("ui_sell"), "sell", car.key, { cls: "danger" }), button(t("ui_cancel"), "unconfirm", ""));
        }
        return row(car.key, name, null,
          button(t("ui_call"), "callcar", car.key, { reason: reason || needClean() }),
          canSell && button(t("ui_sell"), "confirm", "sell:" + car.key, { reason }));
      })),
      !canSell && owned.length ? note(t("ui_sell_where"), "where") : null,
    ];
  },

  cars() {
    const s = st(), { owned, slots, free, has } = carInfo();
    const cars = list(S.catalog.cars).filter(c => c.group === S.filter);
    const car = cars.find(c => c.key === S.car) || cars[0];
    if (car) S.car = car.key;
    if (S.colour === null && list(S.catalog.colours)[0]) S.colour = list(S.catalog.colours)[0][0];
    const reason = !car ? null : s.role !== "civ" ? t("ui_need_civ") : has(car.key) ? t("ui_need_owned")
      : num(s.level) < car.level ? t("ui_need_level", car.level)
      : owned.length >= slots ? t("ui_need_slot") : buyReason(car);
    return [
      h("div.seg", { "data-k": "seg" }, list(S.catalog.carGroups).map(f => button(t("ui_" + f), "filter", f, { pressed: S.filter === f }))),
      h("ul.items.pick", { "data-k": "pick-" + S.filter }, cars.map(c => item(c.key, "car", c.key, t("item_" + c.key),
        has(c.key) ? h("em.own", null, t("ui_owned"))
          : [num(s.level) < c.level && lock(c.level), h("b", null, money(c.price))],
        { pressed: c.key === S.car, desc: t("ui_hint_car") }))),
      car && h("div.buy", { "data-k": "buy" },
        h("div.line", null, h("small", null, t("ui_colour")), h("small", null, t("ui_slots", free, slots))),
        h("div.swatches", null, list(S.catalog.colours).map(([n]) => h("button.swatch", {
          type: "button", "data-act": "colour", "data-arg": n, "data-k": "c" + n, "aria-pressed": String(n === S.colour),
          "aria-label": `${t("ui_colour")} ${n}`, style: `--c:${colourHex(n)}`,
        }))),
        button(`${t("ui_buy")}: ${t("item_" + car.key)} · ${money(car.price)}`, "buycar", car.key, { reason, k: "buycar", cls: "wide" }),
        reason && h("p.reason", { "data-k": "why" }, reason)),
    ];
  },

  weapons() {
    return [head(t("ui_tab_weapons"), money(st().money)),
      S.menu === "market"
        ? shelf(list(S.catalog.weapons).map(w => ({ ...w, price: Math.floor(w.price * S.catalog.market.price) })), "weapon",
          st().stars > S.catalog.market.stars ? t("ui_need_market", S.catalog.market.stars) : null)
        : shelf(list(S.catalog.weapons), "weapon", needClean())];
  },

  goods() {
    const here = list(S.catalog.goods).filter(g => S.menu === "base" || obj(g.places)[S.menu]);
    return [head(t("ui_tab_goods"), money(st().money)), shelf(here, "goods")];
  },

  outfits() {
    const role = st().role;
    if (!role) return [note(t("ui_need_role"))];
    const current = obj(S.skin).role === role ? S.skin.id : null;
    if (S.menu === "police" && role !== "cop") return [note(t("ui_need_cop"))];
    const onlyBase = role !== "civ" && S.menu !== "base" && S.menu !== "police" ? t("ui_need_base") : null;
    const skins = list(obj(S.catalog.skins)[role]);
    const chosen = skins.find(s => s.id === S.outfit) || skins[0];
    const reason = skin => skin.id === current ? t("ui_wearing") : onlyBase || buyReason(skin);
    const hint = t(role === "civ" ? "ui_hint_outfit" : "ui_hint_uniform");
    const price = skin => skin.price ? money(skin.price) : t("ui_free");
    return [
      head(t("ui_tab_outfits"), money(st().money)),
      h("ul.items.pick", null, skins.map(skin => {
        const worn = skin.id === current;
        return item("s" + skin.id, "outfit", skin.id, t("skin_" + skin.model),
          worn ? h("em.own", null, t("ui_wearing"))
            : [num(st().level) < skin.level && lock(skin.level), h("b", null, price(skin))],
          { pressed: skin === chosen, tabindex: skin === chosen ? 0 : -1, off: worn, reason: worn ? null : reason(skin), desc: hint });
      })),
      chosen && h("div.buy", null, button(
        `${t(role !== "civ" ? "ui_uniform" : chosen.price ? "ui_buy_outfit" : "ui_wear")} · ${price(chosen)}`,
        "skin", chosen.id, { reason: reason(chosen), k: "wear", cls: "wide" })),
    ];
  },

  look() {
    if (st().role !== "civ") return [note(t("ui_need_civ"))];
    const parts = list(S.look?.parts);
    if (!parts.length) return [note(t("ui_look_empty"))];
    return [
      head(t("ui_tab_look"), money(st().money)),
      h("ul.rows", null, parts.map(p => {
        const options = list(p.options);
        const textures = options.find(o => o.id === p.drawable)?.count;
        const pick = (kind, count) => {
          const label = t("ui_" + kind) + " " + p[kind];
          const arrow = (text, step) => button(text, "look", [kind, p.id, step].join(":"), { desc: label });
          return count > 1 ? [arrow("‹", -1), label, arrow("›", 1)] : label;
        };
        return row("part" + p.id, t("ui_part_" + p.id), null, pick("drawable", options.length), pick("texture", textures));
      })),
      button(t("ui_look_save", money(S.look.price)), "saveLook", null, { cls: "wide" }),
    ];
  },

  bank() {
    const s = st();
    const reason = !s.cash ? t("ui_no_cash") : needClean();
    return [
      h("div.figures", null,
        h("div", null, h("small", null, t("ui_bank")), h("strong.big.green", null, money(s.money))),
        h("div", null, h("small", null, t("ui_cash")), h("strong.big", null, money(s.cash)))),
      h("ul.items", null, item("dep", "deposit", "", t("ui_deposit"), h("b", null, money(s.cash)), { reason, desc: t("ui_bank_note") })),
      note(reason || t("ui_bank_note"), "why"),
      S.menu === "bank" && s.role === "civ" && h("ul.items", { "data-k": "heist" },
        item("heist", "fun", "cnr:heist", t("ui_heist"), null, { desc: t("ui_heist_note") })),
    ];
  },

  role() {
    const s = st();
    const blocked = needClean() || (filled(S.job) ? t("ui_need_job") : null);
    return [
      h("ul.items.roles", null, (S.menu === "police" ? ["civ", "cop"] : ["civ", "cop", "med"]).map(role => item(role, "role", role,
        [t("role_" + role), h("small", null, t(`ui_role_${role}_desc`))],
        s.role === role ? h("em.own", null, t("ui_current_role")) : null,
        { off: s.role === role, reason: s.role === role ? null : blocked }))),
      blocked && note(blocked, "why"),
      s.role && s.role !== "civ" ? [head(t("ui_tab_service")), serviceBlock()] : null,
    ];
  },

  party() {
    const p = obj(S.party), members = list(p.members), me = p.me;
    const myName = obj(S.account).name, inParty = members.length > 0, leader = inParty && p.leader === me;
    const room = members.length < num(S.catalog.partySize);
    const others = list(S.players).filter(q => q.name !== myName && !members.some(m => m.id === q.id));
    const inv = liveInvite();
    return [
      inv && h("div.invited", { "data-k": "inv" }, h("p", null, t("ui_invite", inv.name)), button(t("ui_accept"), "accept", "")),
      head(t("ui_members"), inParty ? `${members.length} / ${num(S.catalog.partySize)}` : null),
      !inParty && note(t("ui_no_party"), "noparty"),
      inParty && h("ul.rows", { "data-k": "members" }, members.map(m => row("m" + m.id,
        [h("bdi", null, m.name), m.id === p.leader && h("span.tag", null, t("ui_leader")), m.id === me && h("span.tag", null, t("ui_you"))],
        `${roleName(m.role)} · ${t("ui_level_short", m.level)}${m.id === me ? "" : " · " + distance(m.distance)}`,
        leader && m.id !== me && button(t("ui_kick"), "kick", m.id)))),
      inParty && h("form.chat", { "data-form": "chat", "data-k": "chat", autocomplete: "off" },
        h("input", { name: "chat", maxlength: 120, placeholder: t("ui_chat"), "aria-label": t("ui_chat") }),
        button(t("ui_send"), "none", "", { submit: true })),
      inParty && h("div.actions", { "data-k": "leave" }, S.confirm === "leave"
        ? [h("span", null, t("ui_leave_confirm")), button(t("ui_leave"), "leave", "", { cls: "danger" }), button(t("ui_cancel"), "unconfirm", "")]
        : button(t("ui_leave"), "confirm", "leave")),
      head(t("ui_players")),
      !others.length && note(t("ui_no_players"), "nobody"),
      h("ul.rows", { "data-k": "players" }, others.map(q => row("p" + q.id, h("bdi", null, q.name),
        `${roleName(q.role)} · ${t("ui_level_short", q.level)}`,
        q.party ? h("span.tag", null, t("ui_in_party"))
          : (!inParty || leader) && room && button(t("ui_invite_btn"), "invite", q.id)))),
    ];
  },

  wanted() {
    const wanted = list(S.wanted);
    return [
      head(t("ui_tab_wanted")),
      st().role === "cop" && h("ul.items", { "data-k": "backup" }, item("backup", "fun", "cnr:backup", t("ui_backup"), null)),
      !wanted.length && note(t("ui_no_wanted"), "none"),
      h("ul.rows", null, wanted.map(w => row("w" + w.id,
        [h("i.dot", { style: /^[0-9A-Fa-f]{6}$/.test(w.colour) ? `background:#${w.colour}` : null }), h("bdi", null, w.name), h("small.id", null, "ID " + w.id)],
        rich(w.text), stars(w.stars, num(S.catalog.maxStars))))),
    ];
  },

  settings() {
    return [
      head(t("ui_language")),
      langSwitch(),
      head(t("ui_keys")),
      h("dl.keys", null, [[S.catalog.menuKey, "ui_key_menu"], [S.catalog.useKey, "ui_key_use"], ["Esc", "ui_key_close"]]
        .map(([key, label]) => [h("dt", null, h("kbd", null, key)), h("dd", null, t(label))])),
      head(t("ui_password_change")),
      h("form", { "data-form": "auth", "data-mode": "password", "data-k": "password", novalidate: true },
        passwordField("p0", "ui_password_old", "current-password"),
        passwordField("p1", "ui_password_new", "new-password"),
        passwordField("p2", "ui_password2", "new-password"),
        h("p.error", { "data-k": "err", role: "alert" }, S.error),
        button(t("ui_password_change"), "none", "", { submit: true })),
      head(t("ui_help")),
      h("ul.help", null, ["ui_help_menu", "ui_help_rob", "ui_help_chat", "help_data"].map(k => h("li", { "data-k": k }, rich(t(k))))),
    ];
  },

  admin() {
    const a = obj(S.admin), players = list(a.players), bans = list(a.bans);
    const act = (key, ...what) => { // groźne rzeczy dopiero po drugim kliknięciu
      const arg = [key, ...what].join(":"), ask = what[0] === "ban" || what[0] === "reset";
      const sure = ask && S.confirm === arg;
      return button(sure ? `${t("ui_admin_" + key)}: ${t("ui_admin_sure")}` : t("ui_admin_" + key),
        ask && !sure ? "confirm" : "admin", arg, { k: key, cls: sure ? "danger" : "" });
    };
    return [
      h("form", { "data-form": "admin", "data-k": "admin", autocomplete: "off" },
        h("label", { "data-k": "who" }, h("span", null, t("ui_admin_who")), h("input", { name: "who", maxlength: 64 })),
        h("label", { "data-k": "reason" }, h("span", null, t("ui_admin_reason")), h("input", { name: "reason", maxlength: 100 }))),
      h("div.actions", { "data-k": "acts" }, act("kick", "kick", 0), act("mute", "mute", 10), act("unmute", "mute", 0),
        act("ban1", "ban", 1), act("ban7", "ban", 7), act("ban0", "ban", 0), act("reset", "reset", 0)),
      head(t("ui_players"), players.length),
      h("ul.rows", { "data-k": "players" }, players.map(p => row("p" + p.id, h("bdi", null, p.name),
        ["ID " + p.id, p.guest && t("ui_admin_guest"), p.muted && t("ui_admin_muted")].filter(Boolean).join(" · "),
        button(t("ui_admin_select"), "select", p.id)))),
      head(t("ui_admin_bans"), bans.length),
      !bans.length && note(t("ui_admin_no_bans"), "nobans"),
      h("ul.rows", { "data-k": "bans" }, bans.map(b => row("b" + b.name, h("bdi", null, b.name),
        [b.left > 0 ? t("ui_admin_days", Math.ceil(b.left / 86400)) : t("ui_admin_ever"), b.reason].filter(Boolean).join(" · "),
        button(t("ui_admin_unban"), "unban", b.name)))),
    ];
  },
};

function passwordField(name, label, auto) {
  return h("label", { "data-k": name }, h("span", null, t(label)),
    h("input", { type: "password", name, autocomplete: auto, maxlength: num(S.catalog.passwordMax) + 1 }));
}

const langSwitch = () => h("div.seg", { "data-k": "lang" },
  [["pl", "Polski"], ["en", "English"]].map(([id, name]) => button(name, "lang", id, { pressed: S.lang === id })));

function loginView() {
  const acc = S.account;
  if (!acc) return [note(t("ui_connecting"))];
  const mode = S.mode || (acc.exists ? "login" : "register");
  return [
    langSwitch(),
    h("div.seg", null, ["login", "register"].map(m => button(t("ui_" + m), "mode", m, { pressed: mode === m }))),
    h("div.who", null, h("small", null, t("ui_account")), h("bdi", null, acc.name)),
    h("form", { "data-form": "auth", "data-mode": mode, novalidate: true },
      passwordField("p1", "ui_password", mode === "login" ? "current-password" : "new-password"),
      mode === "register" && passwordField("p2", "ui_password2", "new-password"),
      h("p.error", { "data-k": "err", role: "alert" }, S.error),
      button(t(`ui_${mode}_go`), "none", "", { submit: true, k: "go", cls: "wide" })),
    mode === "login" && h("p.legal", { "data-k": "forgot" }, t("ui_forgot")),
    h("p.legal", { "data-k": "notice" }, rich(t("data_notice"))),
  ];
}

// ---------- HUD ----------

function liveInvite() {
  const i = filled(S.invite);
  return i && Date.now() < S.inviteEnds ? i : null;
}

function hud() {
  const s = S.state;
  if (!s) return null;
  const x = xpInfo(), day = obj(obj(S.daily).day), p = obj(S.party);
  const mates = list(p.members).filter(m => m.id !== p.me);
  const info = S.menu || Date.now() < S.infoUntil;
  return [
    h("div.corner", { "data-k": "corner" },
      s.stars > 0 && stars(s.stars, num(S.catalog.maxStars)),
      h("div.money", { "aria-label": t("ui_bank") }, money(s.money)),
      s.cash > 0 && h("div.cash", { "data-k": "cash" }, h("small", null, t("ui_at_risk")), h("b", null, money(s.cash))),
      S.delta.map(d => h("div.delta", { "data-k": "d" + d.id, class: d.value < 0 ? "down" : "up" }, (d.value > 0 ? "+" : "") + money(d.value))),
      mates.length ? h("ul.mates", { "data-k": "mates" }, mates.map(m => h("li", { "data-k": "m" + m.id, class: m.dead ? "hurt" : "" },
        h("div", null, h("bdi", null, m.name), h("i.dot", { class: m.dead ? "dead" : m.role || "civ" })),
        h("small", null,
          m.dead && h("em.hurt", null, t("ui_dead_short") + " · "),
          m.stars > 0 && h("em.hot", null, `${t("ui_wanted_short")} ${m.stars} · `),
          `${t("ui_level_short", m.level)} · ${distance(m.distance)}`)))) : null),
    h("div.xp", { "data-k": "xp", class: info ? "show" : "" },
      h("div.xpline", null, h("b", null, s.level), bar(x.ratio), h("b", null, x.max ? "★" : s.level + 1)),
      h("div.xpinfo", null,
        h("span", null, roleName(s.role)),
        h("span", null, x.max ? t("ui_max_level") : `${s.xp} / ${s.nextXp} XP`),
        day.key && h("span.bonus", null, `${t("day_" + day.key)} x${dec(day.bonus)}`))),
  ];
}

function bottom() {
  if (!S.state) return null;
  const now = Date.now(), job = filled(S.job), rob = filled(S.rob), prompt = obj(S.prompt);
  const strip = (k, label, value, ratio) => h("div.strip", { "data-k": k },
    h("span", null, label), h("b", null, value), ratio !== undefined && bar(ratio, "drain"));
  return [
    h("div.strips", { "data-k": "strips" },
      rob && strip("rob", t("ui_loot"), money(rob.cash)),
      Object.entries(S.timers).map(([key, timer]) =>
        strip("t" + key, t("timer_" + key), clock(timer.ends - now), (timer.ends - now) / timer.ms))),
    !S.menu && h("div.bottom", { "data-k": "bottom" },
      job && h("p.objective", { "data-k": "job" }, rich(job.text)),
      prompt.text && h("div.prompt", { "data-k": "prompt" }, h("kbd", null, prompt.key), h("span", null, rich(prompt.text)))),
  ];
}

// ---------- menu ----------

function menu() {
  if (!S.menu) return null;
  const tabs = tabsOf(S.menu), login = S.menu === "login";
  const title = login ? t("ui_login_title") : S.menu === "main" ? t("ui_menu_main") : t("place_" + S.menu);
  const body = login ? loginView() : S.state ? VIEWS[S.tab]() : [note(t("ui_loading"))];
  const left = S.menu === "dealer" || S.menu === "base" || characterTab();
  return h("div.backdrop", { "data-k": "menu-" + S.menu, class: left ? "left" : "" },
    h("div.panel", { role: "dialog", "aria-label": title, class: S.menu },
      h("header", null, h("h1", null, title),
        h("button.close", { type: "button", "data-act": "close", "aria-label": t("ui_close") }, h("kbd", null, "Esc"))),
      tabs.length > 1 && h("nav", { "data-k": "nav", role: "tablist" }, tabs.map(tab => h("button", {
        type: "button", role: "tab", "data-act": "tab", "data-arg": tab, "data-k": tab, "aria-selected": String(tab === S.tab),
      }, t("ui_tab_" + tab)))),
      h("main", { "data-k": "body-" + (S.tab || "login") }, body),
      !login && h("footer", { "data-k": "foot" }),
      !login && h("div.controls", null, t("ui_hint_keys"),
        characterTab() && h("div", null, t("ui_camera_keys")))));
}

function view() {
  const dead = filled(S.dead), up = S.levelup, inv = liveInvite(), now = Date.now();
  return h("div", { id: "app" },
    hud(),
    bottom(),
    dead && h("div.band.dead", { "data-k": "dead" },
      h("h2", null, t("ui_injured")),
      S.deadEnds > now && h("strong", null, clock(S.deadEnds - now)),
      dead.text !== t("ui_injured") && h("p", null, rich(dead.text))),
    up && !S.menu && h("div.band.levelup", { "data-k": "up" + up.level },
      h("h2", null, t("ui_level", up.level)),
      h("p", null, t("ui_reward", money(up.reward))),
      list(up.new).length ? h("p.new", null, h("small", null, t("ui_unlocked") + ": "),
        list(up.new).map(n => t((n.kind === "skin" ? "skin_" : "item_") + n.key)).join(" · ")) : null),
    inv && S.state && !S.menu && h("div.invite", { "data-k": "invite" },
      h("b", null, t("ui_invite", inv.name)),
      h("span", null, t("ui_invite_how", S.catalog.menuKey)),
      bar((S.inviteEnds - now) / inv.ms, "drain")),
    menu(),
    // w grze pod stanem konta, w menu i przed logowaniem na dole ekranu
    S.notes.length > 0 && h("div.notes", { "data-k": "notes", class: S.menu || !S.state ? "low" : "", role: "status" },
      S.notes.map(n => h("div.toast", { "data-k": "n" + n.id }, rich(n.text)))));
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
  syncPreview();
  if (S.menu && (S.unfocused || before !== document.body && !before.isConnected)) focusFirst(); // fokus nie może zginąć
  describe();
}

// pierwsze pole, potem wybrany wiersz, potem pierwsza rzecz do kliknięcia
function focusFirst() {
  for (const q of ["main input:not([data-mode=password] input)", "main .pick [aria-pressed=true]", "main .item", "main button", "nav [aria-selected=true]", ".close"]) {
    const el = document.querySelector("#app " + q);
    if (!el) continue;
    S.unfocused = !el.closest("main"); // treści jeszcze nie ma: zaznaczymy ją, gdy przyjdzie
    return el.focus();
  }
}

function openMenu(name) {
  const next = name ? (Object.hasOwn(TABS, name) ? name : "main") : null;
  if (next === S.menu) return;
  for (const input of document.querySelectorAll("input")) input.value = "";
  S.outfit = null;
  cameraTab = "";
  dragX = null;
  S.menu = next;
  S.tab = next ? TABS[next][0] || null : null;
  S.confirm = null; S.mode = null; S.error = "";
  render();
  if (next) focusFirst();
}

function setTab(tab) {
  if (S.tab === "look" && tab !== S.tab) call("look", "cancel");
  S.outfit = null;
  S.tab = tab; S.confirm = null; S.error = "";
  if (tab === "achievements") send("cnr:achievements", "menu");
  if (tab === "fun") { send("cnr:events", "menu"); send("cnr:redzone:info", "menu"); }
  render();
  focusFirst();
}

function close() {
  call("close");
  openMenu(null);
}

// ---------- klawiatura i mysz ----------

// tekst wpisany przez gracza bez kodów kolorów i znaków sterujących
const clean = text => text.replace(/[{}\u0000-\u001f]/g, "").trim();

const ACTIONS = {
  close,
  tab: arg => setTab(arg),
  filter: arg => { S.filter = arg; S.car = null; },
  car: arg => { S.car = arg; },
  colour: arg => { S.colour = Number(arg); },
  mode: arg => { S.mode = arg; S.error = ""; },
  confirm: arg => { S.confirm = arg; },
  unconfirm: () => { S.confirm = null; },
  buycar: arg => send("cnr:car:buy", arg, S.colour),
  sell: arg => { if (send("cnr:car:sell", arg)) S.confirm = null; },
  callcar: arg => send("cnr:car:call", arg),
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
  smuggle: () => send("cnr:smuggle"),
  fun: arg => send(arg),
  service: () => send("cnr:car:service"),
  gear: () => send("cnr:gear"),
  invite: arg => send("cnr:party:invite", Number(arg)),
  accept: () => send("cnr:party:accept"),
  kick: arg => send("cnr:party:kick", Number(arg)),
  leave: () => { if (send("cnr:party:leave")) S.confirm = null; },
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
  unban: arg => send("cnr:admin", "unban", arg, 0, ""),
};

document.addEventListener("click", e => {
  const el = e.target.closest("[data-act]");
  if (!el || el.getAttribute("aria-disabled") === "true" || !Object.hasOwn(ACTIONS, el.dataset.act)) return;
  ACTIONS[el.dataset.act](el.dataset.arg);
  render();
});

document.addEventListener("submit", e => {
  e.preventDefault();
  const form = e.target, c = S.catalog;
  if (form.dataset.form === "chat") {
    const input = form.elements.chat, text = clean(input.value);
    if (text && send("cnr:party:chat", text)) input.value = "";
    return;
  }
  if (form.dataset.form === "admin") return; // Enter w polu nic nie robi, decyduje przycisk
  const p0 = form.elements.p0, p1 = form.elements.p1, p2 = form.elements.p2, password = p1.value;
  const length = new TextEncoder().encode(password).length; // serwer liczy bajty
  S.error = length < c.passwordMin || length > c.passwordMax ? t("ui_pass_length", c.passwordMin, c.passwordMax)
    : /\s/.test(password) ? t("ui_pass_spaces") // komendy /login nie przyjmą spacji
    : p2 && p2.value !== password ? t("ui_pass_match") : "";
  if (!S.error && !(p0 && !p0.value) && (p0 ? send("cnr:password", p0.value, password) : send("cnr:auth", form.dataset.mode, password))) {
    for (const p of [p0, p1, p2]) if (p) p.value = "";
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

// strzałki: góra/dół po rzeczach w menu, lewo/prawo po zakładkach (w kolorach i przełącznikach: po nich)
document.addEventListener("keydown", e => {
  if (!S.menu) return;
  if (e.key === "Escape") return close();
  if (cameraTab && !e.ctrlKey && !e.altKey && !e.metaKey) {
    const action = { j: "left", l: "right", i: "in", k: "out" }[e.key.toLowerCase()];
    if (action) {
      e.preventDefault();
      return call("camera", action);
    }
  }
  const dir = { ArrowDown: 1, ArrowRight: 1, ArrowUp: -1, ArrowLeft: -1 }[e.key];
  if (!dir) return;
  const horizontal = e.key === "ArrowLeft" || e.key === "ArrowRight", at = document.activeElement;
  if (horizontal && at.tagName === "INPUT") return;
  e.preventDefault();
  const step = (all, from) => all[(from + dir + all.length) % all.length];
  if (horizontal) {
    const group = at.closest(".swatches, .seg, .acts, .actions");
    if (group) return step([...group.querySelectorAll("button")], [...group.querySelectorAll("button")].indexOf(at)).focus();
    const tabs = tabsOf(S.menu);
    if (tabs.length > 1) setTab(step(tabs, tabs.indexOf(S.tab)));
    return;
  }
  const all = [...document.querySelectorAll("#app main :is(button, input)")]
    .filter(el => !el.matches(".swatch:not([aria-pressed=true]), .seg button:not([aria-pressed=true])"));
  if (!all.length) return document.querySelector("#app main").scrollBy(0, dir * 60);
  const from = all.indexOf(at);
  step(all, from < 0 ? (dir > 0 ? -1 : 0) : from).focus();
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

function showInfo() {
  S.infoUntil = Date.now() + INFO_MS;
  later("info", INFO_MS, () => {});
}

const RECEIVE = {
  texts: d => { S.texts = obj(d.list); S.lang = d.lang; document.documentElement.lang = d.lang || "en"; },
  // w grze tablice z Lua dochodzą jako obiekty, także te zagnieżdżone
  catalog: d => { S.catalog = { ...EMPTY_CATALOG, ...d, colours: list(d.colours).map(list) }; },
  account: d => { S.account = d; },
  state: d => {
    const old = S.state;
    if (old?.role !== d.role) S.outfit = null;
    S.state = d;
    if (old) changed(old, d);
    if (!old || old.xp !== d.xp || old.level !== d.level || old.role !== d.role) showInfo();
  },
  cars: d => { S.cars = d; },
  skin: d => { S.skin = d; },
  look: d => { S.look = d; },
  daily: d => { S.daily = d.day ? d : null; S.dailyEnds = Date.now() + num(d.left) * 1000; },
  achievements: d => { S.achievements = d; },
  events: d => { S.events = d; S.eventsEnds = Date.now() + num(d.ms); },
  redzones: d => { S.redzones = d; S.zoneEnds = Date.now() + num(d.ms); },
  party: d => { S.party = d; },
  invite: d => {
    S.invite = d; S.inviteEnds = Date.now() + num(d.ms);
    later("invite", num(d.ms), () => { S.invite = null; });
  },
  admin: d => { S.admin = d.players ? d : null; },
  players: d => { S.players = d; },
  wanted: d => { S.wanted = d; },
  job: d => { S.job = d.kind || d.text ? d : null; },
  export: d => { S.export = d.model ? d : null; },
  prompt: d => { S.prompt = d; },
  timer: d => {
    if (d.ms > 0) S.timers[d.key] = { ms: d.ms, ends: Date.now() + d.ms };
    else delete S.timers[d.key];
  },
  rob: d => { S.rob = d.cash === undefined ? null : d; },
  dead: d => { S.dead = d.text ? d : null; S.deadEnds = d.ms > 0 ? Date.now() + d.ms : 0; },
  toast: d => {
    const note = { id: ++noteId, text: String(d.text ?? "") };
    const same = text => text.replace(/\d+\.\.\.$/, ""); // odliczanie 3... 2... 1... to jedno powiadomienie
    S.notes = [...S.notes.filter(n => same(n.text) !== same(note.text)), note].slice(S.menu ? -9 : -5); // powtórka zastępuje starą
    later("note" + note.id, 3500 + 50 * note.text.length, () => {
      S.notes = S.notes.filter(n => n !== note);
      delete timeouts["note" + note.id];
    });
  },
  levelup: d => { S.levelup = d; later("levelup", 7000, () => { S.levelup = null; }); },
};
const LISTS = new Set(["players", "wanted"]); // te przychodzą jako lista, reszta jako obiekt

window.Events.Subscribe("cnr", (name, data) => {
  if (name === "open") return openMenu(obj(data).menu);
  if (!Object.hasOwn(RECEIVE, name)) return;
  RECEIVE[name](LISTS.has(name) ? list(data) : obj(data));
  render();
});

// odliczania
setInterval(() => {
  const now = Date.now();
  let ended = false;
  for (const [key, timer] of Object.entries(S.timers)) if (now >= timer.ends) { delete S.timers[key]; ended = true; }
  if (ended || Object.keys(S.timers).length || S.dead || liveInvite() || (S.menu && (S.tab === "daily" || S.tab === "fun"))) render();
}, 250);
