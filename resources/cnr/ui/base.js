"use strict";
// Stan strony, pomocnicze i klocki. Wczytywany pierwszy: base.js, tabs.js, app.js.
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
