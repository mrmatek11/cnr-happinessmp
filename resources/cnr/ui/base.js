"use strict";
// Strona tylko wyświetla i zgłasza zamiary. Cały widok powstaje z `S` funkcją view(),
// a morph() nanosi różnice na żywy DOM, więc pola, fokus i przewijanie przetrwają nowe dane.

const TABS = {
  login: [], trucker: ["trucker"],
  main: ["profile", "gear", "daily", "achievements", "work", "fun", "mycars", "party", "gang", "wanted", "settings", "admin", "test"],
  base: ["role", "cars", "mycars", "weapons", "goods", "outfits", "look", "bank"],
  market: ["weapons"], dealer: ["cars", "mycars"], guns: ["weapons", "goods"], clothes: ["outfits", "look"], bank: ["bank"], atm: ["bank"],
  food: ["goods"], shop: ["goods"], bar: ["goods"], club: ["goods"],
  hospital: ["goods", "service"], police: ["role", "outfits", "goods", "service", "gear"], garage: ["workshop", "mycars", "service"],
};
// zakładkę admina widzi tylko ktoś, komu serwer przysłał jej dane
const tabsOf = menu => TABS[menu].filter(tab => tab !== "admin" && tab !== "test" || S[tab]);
const JOBS = { civ: "truck", cop: "patrol", med: "patient", mech: "wreck" };
const SERVICE_JOBS = { civ: "taxi", cop: "witness", med: "blood" };
const list = v => Array.isArray(v) ? v : v && typeof v === "object" ? Object.values(v) : [];

// WebUI przekazuje także tablice Lua z kluczami "1", "2", ...
function readCatalog(data) {
  const catalog = { skins: {}, ...data };
  for (const key of ["cars", "weapons", "goods", "carGroups", "robKinds"]) catalog[key] = list(data[key]);
  catalog.colours = list(data.colours).map(list);
  catalog.carByKey = new Map(catalog.cars.map(car => [car.key, car]));
  catalog.paintById = new Map(catalog.colours);
  return catalog;
}

const S = {
  texts: {}, lang: "en", catalog: readCatalog({}), timers: {}, delta: [], showFlee: false,
  menu: null, tab: null, filter: "cars", car: null, colour: null, part: 0, paint: [-1, -1, -1, -1, -1], confirm: null, mode: null, error: "", notes: [],
};

// ---------- pomocnicze ----------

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

// błąd strony idzie tą samą drogą co błąd skryptu: do logu serwera
window.addEventListener("error", e => call("error", `ui ${e.message} (${String(e.filename).split("/").pop()}:${e.lineno})`));

const sentAt = {};
function send(event, ...args) {
  const key = event + JSON.stringify(event === "cnr:auth" ? args.slice(0, 1) : ["cnr:password", "cnr:access", "cnr:key"].includes(event) ? "" : args); // hasła nie zapamiętujemy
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

const points = n => money(n).replace("$", ""); // odstęp tysięcy jak w kwotach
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
function head(text, side, info) {
  const duplicate = S.menu !== "main" && tabsOf(S.menu).length > 1 && text === t("ui_tab_" + S.tab);
  if (duplicate && !side) return null;
  const title = duplicate ? info : h("h2", null, text);
  const heading = h("div.head", { "data-k": "h:" + text }, title, side && h("span.side", null, side));
  return !duplicate && info ? [heading, info] : heading;
}
const row = (k, main, meta, ...actions) => h("li.row", { "data-k": k },
  h("div.main", null, h("div", null, main), meta && h("small", null, meta)), h("div.acts", null, actions));

function colourHex(n) {
  const hex = S.catalog.paintById.get(n);
  return /^[0-9A-Fa-f]{6}$/.test(hex) ? "#" + hex : "#555555";
}

// Własne ikony liniowe, wspólne dla nawigacji i HUD-u.
const GLYPHS = {
  profile: "M16 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-2a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v2Z",
  daily: "M9 5H5v16h14V5h-4M9 3h6v4H9zM8 14l3 3 5-6",
  achievements: "M7 3h10v6a5 5 0 0 1-10 0ZM7 5H3v2q0 5 5 5m9-7h4v2q0 5-5 5m-4 2v6m-4 1h8",
  work: "M3 7h18v13H3zM9 7V4h6v3M3 11l9 3 9-3M12 13v3",
  fun: "M6 17 4 20q-3 2-2-4l2-8q.4-2 3-2h10q2.6 0 3 2l2 8q1 6-2 4l-3-3ZM6 11h4m-2-2v4m7-1h.2m2-2h.2",
  mycars: "M3 12l3-7h12l3 7v7H3zM3 12h18M6 15h2m8 0h2M5 19v2m14-2v2",
  party: "M13 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM2 20v-1q0-5 7-5t7 5v1M16 5q6 3 0 6m2 3q4 1 4 6",
  gang: "M5 21V3M5 4h14l-3 4.500 3 4.500H5M2 21h6",
  wanted: "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0ZM12 1v6m0 10v6M1 12h6m10 0h6M11 12h2",
  settings: "M3 6h4m4 0h10M3 12h10m4 0h4M3 18h4m4 0h10M7 4h4v4H7zm6 6h4v4h-4zm-6 6h4v4H7z",
  admin: "M12 2l9 4-1 8q-1 5-8 8-7-3-8-8L3 6zM8 12l3 3 5-6",
  test: "M9 3h6M10 3v6L4 19q-1 2 1 2h14q2 0 1-2L14 9V3M7 15h10",
  workshop: "M14 6a5 5 0 0 0-6 6l-6 6 4 4 6-6a5 5 0 0 0 6-6l-3 3-3-1-1-3Z",
  bank: "M2 9l10-6 10 6H2Zm4 3v6m6-6v6m6-6v6M3 21h18",
  cash: "M21 9V7H5a2 2 0 0 1 0-4h13v4M3 5v13q0 2 2 2h16v-4h-6v-5h6v5",
  pin: "M20 10q0 5-8 12Q4 15 4 10a8 8 0 0 1 16 0ZM15 10a3 3 0 1 1-6 0 3 3 0 1 1 6 0Z",
  arrow: "M4 12h16m-7-7 7 7-7 7", next: "M9 5l7 7-7 7", back: "M15 5l-7 7 7 7", ok: "M4 12l5 5L20 6", alert: "M12 3 2 21h20ZM12 10v4m0 3v.2",
  truck: "M2 6h12v11H2zM14 10h4l4 4v3h-8M8 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0ZM20 18a2 2 0 1 1-4 0 2 2 0 1 1 4 0Z",
  medic: "M9 3h6v6h6v6h-6v6H9v-6H3V9h6z",
  clock: "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0ZM12 7v5l3 2",
  info: "M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0ZM12 11v6m0-10v.3",
  gear: "M9 8V6a3 3 0 0 1 6 0v2M4 8h16v12H4zM10 13v2h4v-2",
  nitro: "M13 2 5 13h6l-1 9 8-12h-6z",
};
// Ikona powiadomienia: początek klucza tekstu mówi, czego dotyczy. Reszta dostaje ikonę wyniku (ok, alert, info).
const TOPICS = Object.fromEntries(Object.entries({
  admin: "police cop role inspect patrol radio warrant ticket muted unmuted admin", truck: "truck co job work convoy smuggle",
  cash: "bank atm payment case stash purchase cash loot mug", mycars: "car cars garage export taxi service", medic: "med dead",
  workshop: "mech workshop nitro", party: "party invite", gang: "gang turf hill", achievements: "ach level rank daily first race bike",
  wanted: "manhunt heist rob getaway wanted battle waves bounty rz hot mission weapon", fun: "club drift jump",
}).flatMap(([name, words]) => words.split(" ").map(word => [word, name])));
const topic = (key, other) => { const word = String(key).split("_")[0]; return Object.hasOwn(TOPICS, word) ? TOPICS[word] : other; };
const glyph = name => icon(GLYPHS[name], "glyph");
const tile = name => icon(GLYPHS[name], "glyph tile"); // ikona na kolorowym kafelku, kolor z --signal

const logo = () => h("strong.logo", null, "CNR");

// Tylko ustawienia obrazu. Niektóre wersje WebUI blokują dostęp do localStorage.
const HUD_OPTIONS = { size: ["85", "100", "115"], shade: ["light", "normal", "solid"], detail: ["full", "minimal"], tasks: ["show", "hide"] };
const hudPrefs = { size: "100", shade: "normal", detail: "full", tasks: "hide" };
try {
  const saved = JSON.parse(localStorage.getItem("cnr.hud"));
  for (const [k, values] of Object.entries(HUD_OPTIONS)) if (values.includes(saved?.[k])) hudPrefs[k] = saved[k];
} catch { /* Zostają wartości domyślne. */ }
function setHud(arg) {
  const [k, value] = arg.split(":");
  if (!Object.hasOwn(HUD_OPTIONS, k) || !HUD_OPTIONS[k].includes(value)) return;
  hudPrefs[k] = value;
  try { localStorage.setItem("cnr.hud", JSON.stringify(hudPrefs)); } catch { /* Do zamknięcia WebUI. */ }
}

// Klawisze apteczki i kamizelki: wybór gracza lokalnie, dozwolone przychodzą w katalogu.
const KEY_DEFAULTS = { medkit: "J", vest: "K" };
const keyPrefs = { ...KEY_DEFAULTS };
let keyWait = null, keyMsg = "", keysLoaded = false;
function saveKeys() {
  try { localStorage.setItem("cnr.keys", JSON.stringify(keyPrefs)); } catch { /* Do zamknięcia WebUI. */ }
  S.catalog.medkitKey = keyPrefs.medkit; S.catalog.vestKey = keyPrefs.vest;
}
function syncKeys(bindable) {
  if (!keysLoaded) {
    keysLoaded = true;
    let saved = null;
    try { saved = JSON.parse(localStorage.getItem("cnr.keys")); } catch { /* Zostają domyślne. */ }
    const allowed = list(bindable);
    if (saved && allowed.includes(saved.medkit) && allowed.includes(saved.vest) && saved.medkit !== saved.vest)
      Object.assign(keyPrefs, saved);
  }
  S.catalog.medkitKey = keyPrefs.medkit; S.catalog.vestKey = keyPrefs.vest;
  call("keys", keyPrefs.medkit, keyPrefs.vest);
}
