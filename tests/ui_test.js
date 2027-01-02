// Test strony GUI: node tests/ui_test.js [folder na zrzuty]
// Katalog i teksty są prawdziwe: z plików Lua przez lupa (PYTHON=... wskazuje interpreter z lupa).
"use strict";
const { chromium } = require("playwright");
const { execFileSync } = require("child_process");
const { pathToFileURL } = require("url");
const { mkdirSync } = require("fs");
const path = require("path");
const assert = require("assert/strict");

const root = path.resolve(__dirname, "..");
const shots = process.argv[2] && path.resolve(process.argv[2]);
const python = process.env.PYTHON || "python3"; // z biblioteką lupa

const DUMP = `
import sys, json
from pathlib import Path
from lupa import lua55
root = Path(sys.argv[1])
lua = lua55.LuaRuntime()
g = lua.globals()
g.ROOT, g.DEFS = str(root), str(root / "tests" / "hmp-definitions.lua")
dofile = lua.eval("dofile")
dofile(str(root / "tests" / "mock.lua"))
dofile(str(root / "tests" / "mock_client.lua"))
lua.execute('Client.reset() Mock.load("shared/config", "shared/util", "shared/locale")')
for f in sorted((root / "resources/cnr/shared").glob("text_*.lua")):
    lua.eval('Mock.load')("shared/" + f.stem)
lua.execute('Mock.load("client/main", "client/ui") Mock.builtin("scriptInit") Client.ready()')
def plain(v):
    if lua55.lua_type(v) != "table":
        return v
    d = {k: plain(x) for k, x in v.items()}
    if d and sorted(d, key=str) == sorted(range(1, len(d) + 1), key=str):
        return [d[i] for i in range(1, len(d) + 1)]
    return d
print(json.dumps({"catalog": plain(lua.eval('Client.shown("catalog")')),
                  "pl": plain(lua.eval('CnR.allTexts("pl")')), "en": plain(lua.eval('CnR.allTexts("en")'))}))
`;
const lua = JSON.parse(execFileSync(python, ["-c", DUMP, root], { encoding: "utf8" }));
const fs = require("fs");
const retired = /courier|kurier/i;
for (const lang of ["pl", "en"]) for (const [key, value] of Object.entries(lua[lang]))
  assert.doesNotMatch(value, retired, key);
for (const file of fs.readdirSync(path.join(root, "resources/cnr/ui")).filter(f => /\.(js|html|css)$/.test(f)))
  assert.doesNotMatch(fs.readFileSync(path.join(root, "resources/cnr/ui", file), "utf8"), retired, file);

const { catalog } = lua;

// liczba argumentów zdarzeń z punktu 5 kontraktu
const ARGS = {
  "cnr:achievements": 1,
  "cnr:auth": 2, "cnr:access": 1, "cnr:role:pick": 1, "cnr:bank": 0, "cnr:skin": 1, "cnr:car:starter": 1, "cnr:vest:wear": 1, "cnr:car:buy": 2, "cnr:car:sell": 1,
  "cnr:car:call": 1, "cnr:car:insure": 1, "cnr:goods:buy": 1, "cnr:car:service": 1, "cnr:gear": 0, "cnr:weapon:buy": 1, "cnr:job:start": 1,
  "cnr:kit:use": 1,
  "cnr:medkit:use": 0,
  "cnr:company": 2, "cnr:trucker": 0, "cnr:trucker:load": 1, "cnr:trucker:own": 1, "cnr:trucker:recover": 1, "cnr:job:quit": 0, "cnr:smuggle": 0, "cnr:stash": 0, "cnr:meet": 0, "cnr:club": 0, "cnr:jump": 0, "cnr:mission": 0, "cnr:bike": 0, "cnr:dance": 0, "cnr:events": 1, "cnr:redzone:info": 1, "cnr:race": 0, "cnr:race:quit": 0, "cnr:waves": 0, "cnr:hill": 0, "cnr:manhunt": 0, "cnr:heist": 0, "cnr:mech:request": 0, "cnr:backup": 0, "cnr:case": 0, "cnr:blackmarket": 0, "cnr:party:invite": 1, "cnr:party:accept": 0, "cnr:party:leave": 0, "cnr:party:kick": 1,
  "cnr:party:chat": 1, "cnr:password": 2, "cnr:admin": 4, "cnr:forget": 0,
  "cnr:gang": 1, "cnr:gang:create": 3, "cnr:gang:invite": 1, "cnr:gang:accept": 0, "cnr:gang:leave": 0, "cnr:gang:member": 2,
  "cnr:gang:disband": 1, "cnr:gang:bank": 2, "cnr:gang:chat": 1,
};
const MENUS = ["main", "base", "dealer", "guns", "clothes", "bank", "food", "shop", "bar", "club", "hospital", "police", "garage", "market"];
const XSS = "<img src=x onerror=alert(1)>";

const state = (over = {}) => ({ role: "civ", money: 24350, cash: 1280, xp: 3200, level: 8, stars: 0, levelXp: 2800, nextXp: 3600, ...over });
const cop = (over = {}) => state({ role: "cop", rank: 4, rankXp: 400, rankLevelXp: 300, rankNextXp: 500, ...over });
const sample = {
  state: state(),
  account: { name: "Niko", exists: true },
  workshop: { car: "blista", look: [133, 0, 1, 0, 1], liveries: 3, extras: { 1: 1, 2: 4 } },
  cars: { list: [{ key: "faggio", colour: 27 }, { key: "blista", colour: 133 }], slots: 3 },
  skin: { role: "civ", id: 1 },
  daily: {
    day: { key: "rob", bonus: 1.5 }, left: 7322, streak: 2,
    tasks: [{ key: "truck", progress: 3, goal: 3, money: 600, xp: 80 }, { key: "rob", progress: 1, goal: 2, money: 700, xp: 100 },
      { key: "patient", progress: 0, goal: 3, money: 600, xp: 80 }],
    all: { money: 1800, xp: 180, done: false },
    first: { tasks: { 1: { key: "car", progress: 0, goal: 1, money: 300, xp: 30 }, 2: { key: "truck", progress: 0, goal: 1, money: 300, xp: 30 }, 3: { key: "rob", progress: 0, goal: 1, money: 400, xp: 40 } }, money: 1000, xp: 100 },
  },
  party: { me: 1, leader: 1, members: [
    { id: 1, name: "Niko", role: "civ", level: 8, stars: 0, dead: false, distance: 0 },
    { id: 2, name: "Roman_the_very_long_nickname_42", role: "med", level: 14, stars: 0, dead: true, distance: 85 },
    { id: 3, name: XSS, role: "civ", level: 3, stars: 3, dead: false, distance: 1240 }] },
  players: [{ id: 1, name: "Niko", role: "civ", level: 8, party: true }, { id: 4, name: "Brucie", role: "cop", level: 21, party: false },
    { id: 5, name: XSS + "2", role: "civ", level: 2, party: false }, { id: 6, name: "Vlad", role: "", level: 1, party: true }],
  wanted: [{ id: 3, name: XSS, stars: 3, colour: "FF9933", text: "Policja: areszt albo broń." },
    { id: 9, name: "Dwayne", stars: 6, colour: "CC3333", text: "Każdy może upolować." }],
  admin: { players: [{ id: 1, name: "Niko", guest: false, muted: false }, { id: 5, name: XSS, guest: false, muted: true },
    { id: 12, name: "Dimitri", guest: true, muted: false }],
  bans: [{ name: "Troll", left: 0, reason: "cheats" }, { name: XSS, left: 90000, reason: XSS }] },
  test: { me: 1, place: 3, event: "hill", events: { 1: "bank", 2: "hill" },
    players: [{ id: 1, name: "Niko", role: "civ", level: 5, stars: 2, dead: false, god: false }, { id: 5, name: XSS, role: "cop", level: 1, stars: 0, dead: false, god: true }],
    marks: { 1: { id: 7, text: XSS, x: -275.51, y: 602.7, z: 5, heading: 90 } } },
  testplaces: { list: [{ id: 1, kind: "clothes", off: false, distance: 120 }, { id: 3, kind: "point", off: true, distance: 1500 }] },
  gang: { name: XSS.slice(0, 20), tag: "WLK", colour: "B41D00", bank: 12500, xp: 1800, level: 2, levelXp: 1000, nextXp: 3000, rank: 3, members: [
    { name: "Niko", rank: 3, online: true }, { name: "Roman_the_very_long_nickname_42", rank: 2, online: true },
    { name: XSS, rank: 1, online: false }] },
  gangs: { top: [{ name: XSS.slice(0, 20), tag: "WLK", colour: "B41D00", level: 2, members: 3, turfs: 1 }, { name: "Mewy", tag: "MEW", colour: "3DA6EB", level: 1, members: 1, turfs: 0 }],
    turfs: [{ id: 1, name: XSS.slice(0, 20), tag: "WLK", colour: "B41D00" }, { id: 2 }, { id: 19 }, { id: 36 }] },
  job: { kind: "truck", text: "Dowieź ładunek do znacznika" },
  export: { model: "BANSHEE", reward: 1500 },
  inventory: { armour: 50, weapons: [{ key: "bat", ammo: 1, held: false }, { key: "pistol", ammo: 34, held: true }] },
};

// udane tło gry: ciemne i jasne
const BG = {
  dark: "linear-gradient(transparent 62%, #14161a 62%), repeating-linear-gradient(90deg, #10141d 0 7vw, #1d2433 7vw 9vw, #0b0e15 9vw 16vw), #0b0e15",
  bright: "linear-gradient(transparent 62%, #c9c2b4 62%), repeating-linear-gradient(90deg, #f4f1e8 0 6vw, #d7e6f5 6vw 11vw, #ffffff 11vw 17vw), #fff",
};

let browser, checks = 0;
const ok = (cond, what) => { assert.ok(cond, what); checks++; };
const eq = (a, b, what) => { assert.deepStrictEqual(a, b, what); checks++; };

async function open(width = 1280, height = 720, lang = "pl", file = "index.html") {
  const page = await browser.newPage({ viewport: { width, height } });
  page.errors = [];
  page.on("pageerror", e => page.errors.push(String(e)));
  page.on("console", m => {
    if (m.type() !== "error" && m.type() !== "warning") return;
    // ikony broni dokłada ktoś inny; w testach brak plików to normalny fallback na nazwę
    const where = m.location()?.url || "";
    if (/img\/weapons\//.test(where)) return;
    if (/Failed to load resource/.test(m.text()) && !where) return;
    page.errors.push(m.text());
  });
  page.on("dialog", d => { page.errors.push("dialog: " + d.message()); d.dismiss(); });
  await page.addInitScript(() => {
    window.__calls = [];
    const subs = {};
    window.Events = { Subscribe: (n, fn) => { subs[n] = fn; }, Call: (n, args) => window.__calls.push([n, ...args]) };
    window.__emit = (name, data) => (subs.cnr || subs.chat)(name, data);
  });
  const ui = path.join(root, "resources/cnr/ui");
  if (process.env.CNR_CHROMIUM) {
    // Systemowe Chromium może blokować file://. Udostępniamy tylko pliki strony w pamięci testu.
    await page.route("https://cnr.test/**", route => {
      const file = new URL(route.request().url()).pathname.slice(1);
      if (file === "favicon.ico") return route.fulfill({ status: 204 });
      if (!/^[a-zA-Z0-9_-]+[.](html|css|js)$/.test(file)) return route.abort();
      return route.fulfill({ path: path.join(ui, file) });
    });
    await page.goto("https://cnr.test/" + file);
  } else {
    await page.goto(pathToFileURL(path.join(ui, file)).href);
  }
  if (file !== "index.html") return page;
  // kolory w kształcie z gry: para dochodzi jako obiekt, nie tablica
  await emit(page, "catalog", { ...catalog, colours: catalog.colours.map(c => ({ 1: c[0], 2: c[1] })) });
  await emit(page, "texts", { lang, list: lua[lang] });
  return page;
}
const emit = (page, name, data) => page.evaluate(([n, d]) => window.__emit(n, d), [name, data]);
async function fill(page, extra = {}) {
  await emit(page, "look", { price: 50, parts: [1, 2, 7].map(id => ({ id, drawable: 3, texture: 1,
    options: [{ id: 0, count: 1 }, { id: 3, count: 12 }] })) });
  for (const [name, data] of Object.entries({ ...sample, ...extra })) await emit(page, name, data);
}
const calls = page => page.evaluate(() => window.__calls.splice(0).map(c => c.slice(1)));
const sends = async page => (await calls(page)).filter(c => c[0] === "send").map(c => c.slice(1));
const text = (page, sel = "#app") => page.locator(sel).innerText();
const menu = (page, name) => emit(page, "open", name ? { menu: name } : {});
const tab = async (page, name) => { // dział menu głównego otwiera się z listy
  if (await page.locator(".back").count()) await page.click(".back");
  await page.click(`nav [data-arg=${name}]`);
};

// żaden klucz tekstu nie wychodzi na ekran (także w podpisach dla czytników i podpowiedziach pól)
async function noMissing(page, where) {
  const all = await page.evaluate(() => [document.getElementById("app").innerText,
    ...[...document.querySelectorAll("[aria-label],[placeholder],[data-desc],[data-base]")].flatMap(e =>
      ["aria-label", "placeholder", "data-desc", "data-base"].map(a => e.getAttribute(a) || ""))].join("\n"));
  const bad = all.match(/\b(ui|item|skin|timer|place|role|daily|day|help|gang|turf)_[A-Za-z0-9_]+|\bundefined\b|\bNaN\b|\[object/g);
  // "role_..." w nicku testowym nie występuje, więc każde trafienie to brakujący tekst
  eq(bad, null, where);
}

async function noOverflow(page, where) {
  const bad = await page.evaluate(() => {
    const out = [];
    if (document.documentElement.scrollWidth > innerWidth) out.push("document");
    for (const el of document.querySelectorAll("#app main, #app nav, #app header, #app footer")) {
      if (el.scrollWidth > el.clientWidth + 1) out.push(`${el.tagName} ${el.scrollWidth}>${el.clientWidth}`);
    }
    for (const el of document.querySelectorAll("#app *:not(.delta, svg *)")) {
      const r = el.getBoundingClientRect();
      if (r.width && (r.left < -1 || r.right > innerWidth + 1)) out.push(el.tagName + "." + el.getAttribute("class"));
    }
    const panel = document.querySelector("#app .panel")?.getBoundingClientRect();
    if (panel && (panel.top < 0 || panel.bottom > innerHeight)) out.push("panel poza ekranem w pionie");
    return out.slice(0, 5);
  });
  eq(bad, [], where);
}

async function shoot(page, name) {
  if (!shots) return;
  for (const [tone, bg] of Object.entries(BG)) {
    await page.evaluate(css => document.documentElement.style.setProperty("background", css, "important"), bg);
    await page.waitForTimeout(200);
    await page.screenshot({ path: path.join(shots, `${name}-${tone}.png`), animations: "disabled" });
  }
}

async function framed(page, selector) {
  ok(await page.locator(selector).evaluateAll(buttons => buttons.length > 0 && buttons.every(b => {
    const s = getComputedStyle(b);
    return s.borderTopStyle === "solid" && parseFloat(s.borderTopWidth) === 1;
  })), "cienka ramka " + selector);
}

const tests = {
  async "salon i odbiór auta"() {
    for (const lang of ["pl", "en"]) {
      const page = await open(1280, 720, lang);
      await fill(page, { cars: { list: [], slots: 1 } });
      await page.evaluate(() => setHud("size:115"));
      await menu(page, "dealer");
      await noOverflow(page, lang);
      eq(await page.locator(".starter button").count(), 3, "trzy auta");
      eq(await text(page, ".pick [data-arg=slamvan] .episode"), "TLAD");
      eq(await text(page, ".pick [data-arg=superd2] .episode"), "TBoGT");
      await page.locator(".pick button").first().focus();
      for (let i = 0; i < 20; i++) await page.keyboard.press("ArrowDown");
      ok(await page.locator(".pick").evaluate(el => {
        const a = el.getBoundingClientRect(), b = document.activeElement.getBoundingClientRect();
        return el.scrollTop > 0 && b.top >= a.top - 1 && b.bottom <= a.bottom + 1;
      }), "strzałki przewijają listę");
      if (shots) await page.screenshot({ path: `${shots}/starter-dealer-${lang}.png` });
      await menu(page, "main");
      await tab(page, "mycars");
      await page.waitForTimeout(400);
      if (shots) await page.screenshot({ path: `${shots}/starter-new-${lang}.png` });
      await emit(page, "cars", { list: [{ key: "blista" }, { key: "superd2" }], slots: 4 });
      eq(await page.locator(".starter button").count(), 2, "bez auta, które gracz już ma");
      ok(await page.locator(".fleet").evaluate(el => !!(el.compareDocumentPosition(document.querySelector(".starter")) & 4)), "własne auta najpierw");
      await noOverflow(page, lang);
      if (shots) await page.screenshot({ path: `${shots}/starter-old-${lang}.png` });
      await emit(page, "cars", { list: [], slots: 1 });
      await calls(page);
      await page.click("[data-act=starter][data-arg=chavos]");
      eq(await sends(page), [["cnr:car:starter", "chavos"]]);
      await emit(page, "cars", { list: [{ key: "chavos" }, { key: "superd2" }], starter: "chavos", slots: 2 });
      await menu(page, "dealer");
      ok(await page.locator(".pick [data-arg=superd2]").evaluate(el =>
        el.querySelector(".own") && el.querySelector("b") && el.scrollWidth <= el.clientWidth &&
        el.querySelector(".name").clientHeight < 1.6 * parseFloat(getComputedStyle(el.querySelector(".name")).fontSize)), "nazwa, epizod, cena i stan");
      await tab(page, "mycars");
      eq(await text(page, ".fleet .episode"), "TBoGT");
      eq(await page.locator(".starter, [data-arg='sell:chavos']").count(), 0);
      eq(await page.locator("[data-arg='sell:superd2']").count(), 1);
      await noOverflow(page, lang);
      eq(page.errors, []);
      await page.close();
    }
  },
  async "wysokość menu i pasek klawiszy przy 1280 px"() {
    for (const lang of ["pl", "en"]) {
      const page = await open(1280, 720, lang);
      await fill(page, { job: {} });
      for (const size of ["85", "100", "115"]) {
        for (const tasks of ["hide", "show"]) {
          await page.evaluate(([size, tasks]) => { setHud("size:" + size); setHud("tasks:" + tasks); render(); }, [size, tasks]);
          const where = `${lang} ${size}% ${tasks}`;
          ok(await page.locator(".keyline").evaluate(el => {
            const r = el.getBoundingClientRect(), rows = new Set([...el.children].map(e => e.offsetTop));
            return el.children.length === 10 && r.left >= 0 && r.right <= innerWidth && rows.size <= 2 &&
              [...el.children].every(e => {
                const b = e.getBoundingClientRect();
                return e.offsetWidth && b.left >= -1 && b.right <= innerWidth + 1 && b.top >= r.top - 1 && b.bottom <= r.bottom + 1;
              });
          }), "klawisze w najwyżej dwóch wierszach " + where);
          for (const cmd of ["/help", "/discord"]) ok((await text(page, ".keyline")).includes(cmd), cmd + " " + where);
        }
      }
      await menu(page, "main");
      for (const [name, limit] of [["settings", 960], ["daily", 550]]) {
        await tab(page, name);
        await page.evaluate(() => document.fonts.ready.then(() => true));
        eq(await page.locator(name === "settings" ? ".setting:has(.head)" : ".tasks li").count(), name === "settings" ? 5 : 6, name);
        const height = await page.locator("main").evaluate(el => el.scrollHeight);
        ok(height <= limit, `${name} ${lang}: ${height} px, limit ${limit} px`);
        ok(await page.locator(".controls").evaluate(el => !el.querySelector("footer") &&
          el.offsetHeight <= 30 && [...el.querySelectorAll(".hints span")].every(e => e.offsetTop === el.querySelector(".hints span").offsetTop)),
          "bez opisu jeden wiersz " + name + " " + lang);
      }
      await tab(page, "fun");
      const heights = await page.evaluate(() => {
        const panel = document.querySelector(".panel");
        return [...document.querySelectorAll("main .item, .back")].map(el => {
          el.focus();
          return [panel.offsetHeight, document.querySelector("footer").offsetHeight];
        });
      });
      ok(heights.length > 1 && heights.every(([panel, foot]) =>
        panel === heights[0][0] && foot === heights[0][1] && foot > 0 && foot <= 18), "stały wiersz opisu " + lang);
      await page.close();
    }
  },

  async "warsztat: podgląd, zakup i zgubienie policji"() {
    const page = await open();
    await fill(page, { job: {} });
    await calls(page);
    await menu(page, "garage");
    eq(await calls(page), [["workshop", "open"]], "auto z gry po otwarciu");
    eq(await page.locator("main h2").first().textContent(), lua.pl.item_blista, "nazwa auta");
    eq(await page.locator("[data-k=order]").getAttribute("aria-disabled"), "true", "bez wyboru nie ma zakupu");
    eq(await page.locator("[data-k=hide]").count(), 0, "bez gwiazdek nie ma czego gubić");
    await page.click("[data-act=paint][data-arg='27']");
    await page.click("[data-act=part][data-arg='1']");
    await page.click("[data-act=paint][data-arg='133']");
    await page.click("[data-act=extra][data-arg='4']");
    await page.click("[data-act=livery][data-arg='2']");
    eq((await calls(page)).pop(), ["workshop", "look", 27, 133, -1, 2, 9], "podgląd wyboru");
    const cost = catalog.workshop.paint + catalog.workshop.livery + catalog.workshop.extras;
    ok((await page.locator("[data-k=order]").innerText()).replace(/\D/g, "") === String(cost), "suma za zmienione rzeczy");
    await page.click("[data-act=livery][data-arg='0']");
    eq((await calls(page)).pop(), ["workshop", "look", 27, 133, -1, -1, 9], "powrót do obecnego nic nie kosztuje");
    await page.click("[data-k=order]");
    eq(await calls(page), [["workshop", "buy", 0]], "zakup");
    await shoot(page, "warsztat");
    await emit(page, "state", state({ stars: 2 }));
    await page.click("[data-k=hide]");
    eq(await calls(page), [["workshop", "buy", 1]], "zgubienie policji");
    await shoot(page, "warsztat-gwiazdki");
    await emit(page, "state", state({ stars: 4 }));
    eq(await page.locator("[data-k=hide]").getAttribute("aria-disabled"), "true", "za dużo gwiazdek");
    await tab(page, "mycars");
    eq((await calls(page)).pop(), ["workshop", "off"], "wyjście z zakładki cofa podgląd");
    await tab(page, "workshop");
    await emit(page, "workshop", {});
    ok((await text(page, "main")).includes(lua.pl.ui_workshop_none), "brak auta");
    eq(await page.locator("[data-act=goods][data-arg=repair]").count(), 1, "naprawa dalej w ofercie");
    eq(page.errors, [], "błędy strony");
    await page.close();
  },
  async "menu: przyciski, pismo, odstępy profilu i nazwa zakładki"() {
    const page = await open();
    await fill(page, { job: {} });
    await page.addStyleTag({ content: "button { transition: none }" });
    await menu(page, "main");
    await tab(page, "work");
    const focusStyle = sel => page.locator(sel).first().evaluate(el => {
      el.focus();
      const css = getComputedStyle(el);
      return [css.backgroundColor, css.color, css.borderWidth, css.fontFamily];
    });
    const row = await focusStyle("main .item");
    eq(row.slice(0, 3), ["rgb(149, 28, 32)", "rgb(255, 255, 255)", "0px"], "czerwony pasek w Pracy");
    await tab(page, "profile");
    eq(await focusStyle(".mission button"), row, "akcja jak w Pracy");
    ok(await page.locator(".disclosure button").evaluate(el => getComputedStyle(el).outlineStyle === "solid"),
      "przycisk odblokowań ma obrys przed zaznaczeniem");
    eq(await focusStyle(".disclosure button"), row, "mały przycisk tak samo wyróżniony");
    ok(await page.locator(".mission button").evaluate(el => el.offsetWidth === el.parentElement.clientWidth), "cała szerokość");
    const font = sel => page.locator(sel).first().evaluate(el => getComputedStyle(el).fontFamily);
    ok((await font("header h1")).includes("Kaushan Script"), "tytuł okna");
    for (const sel of [".rank h2", ".rank .big", ".progress b"]) ok((await font(sel)).includes("Antonio"), sel);
    for (const sel of [".mission p", ".mission button", ".hints kbd"]) eq(await font(sel), await font("body"), sel);
    ok(await page.evaluate(() => {
      const box = sel => document.querySelector(sel).getBoundingClientRect();
      const gaps = [[".rank", ".mission"], [".mission", ".disclosure"], [".unlocks", ".location"]]
        .map(([a, b]) => box(b).top - box(a).bottom);
      return gaps[0] > 0 && Math.max(...gaps) - Math.min(...gaps) < 1;
    }), "równe przerwy między sekcjami");
    await emit(page, "state", cop());
    eq(await page.locator(".rank").count(), 2, "poziomy konta i służby");
    ok(await page.locator(".rank").evaluateAll(rows => rows.every(el =>
      el.querySelector(".big").getBoundingClientRect().bottom < el.querySelector(".progress").getBoundingClientRect().top)), "XP poniżej poziomu");
    await emit(page, "texts", { lang: "pl", list: { ...lua.pl, ui_base_use: " " } });
    eq(await page.locator(".location").count(), 0, "bez samotnej ikony");
    await emit(page, "texts", { lang: "pl", list: lua.pl });
    await emit(page, "state", state());
    await menu(page, "guns");
    eq(await page.locator("nav [aria-selected=true]").textContent(), lua.pl.ui_tab_weapons, "aktywna zakładka");
    ok((await font("nav button")).includes("Antonio"), "wąskie zakładki");
    eq(await page.locator("main .head h2").count(), 0, "bez powtórki nazwy");
    eq(await text(page, ".head .side"), "$24\u00a0350", "stan konta");
    eq(await text(page, "main [data-k=xp]"), lua.pl.ui_xp_hint, "opis");
    ok(await page.locator(".head").evaluate(el => {
      const info = el.querySelector("[data-k=xp]").getBoundingClientRect(), side = el.querySelector(".side").getBoundingClientRect();
      return info.right < side.left && info.top < side.bottom && side.top < info.bottom;
    }), "opis obok salda");
    await menu(page, "market");
    eq(await page.locator("main .head h2").textContent(), lua.pl.ui_tab_weapons, "bez zakładek zostaje nagłówek");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "profil, garaż, HUD i policyjny GPS"() {
    const page = await open(1280, 720, "pl");
    await fill(page, { job: {} });
    await menu(page, "main");
    await tab(page, "profile");
    eq(await page.locator("main .unlocks li").count(), 1, "tylko kolejny poziom");
    await page.click("[data-act=unlocks]");
    ok(await page.locator("main .unlocks li").count() > 1, "pełna lista");
    await page.click(".mission [data-act=trucker]");
    eq(await sends(page), [["cnr:trucker"]], "pierwszy kurs z profilu");
    await emit(page, "job", sample.job);
    ok(await page.locator("[data-act=trucker]").count(), "panel podczas kursu");
    await tab(page, "mycars");
    await emit(page, "garage", { active: "blista" });
    eq(await page.locator("[data-k=blista] .outside").count(), 1, "auto na mieście wyróżnione");
    eq(await page.locator("[data-act=park]").count(), 1, "parkowanie aktywnego auta");
    await tab(page, "settings");
    for (const arg of ["size:115", "shade:solid", "detail:minimal"]) await page.click('[data-act=hud][data-arg="' + arg + '"]');
    await menu(page);
    eq(await page.locator(".mates").isVisible(), false, "ekipa ukryta");
    eq(await page.locator(".me").isVisible(), true, "gotówka zostaje");
    eq(await page.locator(".me").evaluate(el => getComputedStyle(el).scale), "1.15", "skala HUD");
    await noOverflow(page, "HUD 115%");
    await menu(page, "main");
    await tab(page, "wanted");
    await emit(page, "wanted", [{ ...sample.wanted[0], distance: 620, bounty: 1500, stars: 5, huntPrize: 500 }, sample.wanted[1]]);
    ok((await text(page, "main")).includes(lua.pl.ui_hunt_prize), "cywil widzi nagrodę za głowę");
    eq(await page.locator("[data-act=track]").count(), 0, "cywil nie uruchamia policyjnego GPS");
    await emit(page, "state", cop());
    eq(await page.locator("[data-act=track]").count(), 1, "GPS tylko dla znanej pozycji");
    ok((await text(page, "main")).includes("620 m"), "odległość celu");
    await calls(page);
    await page.click("[data-act=track]");
    eq(await calls(page), [["track", 3]], "GPS pozostaje lokalny");
    await tab(page, "profile");
    const rank = page.locator("[data-k=service]");
    ok((await rank.innerText()).includes("400 XP"), "XP służby obok poziomu konta");
    ok((await text(page, "main")).includes("Police Patrol"), "następne auto służbowe");
    await noOverflow(page, "poziom służby");
    if (shots) await page.screenshot({ path: path.join(shots, "profil-policjant.png") });
    eq(page.errors, [], "błędy strony");
    await page.close();
  },

  async "logowanie i zasady hasła"() {
    const page = await open();
    await menu(page, "login");
    ok((await text(page)).includes(lua.pl.ui_connecting), "bez account: łączenie");
    eq(await page.locator(".me").count(), 0, "przed zalogowaniem nie ma HUD");
    await emit(page, "account", { name: "Niko", exists: false });
    eq(await page.locator("input[type=password]").count(), 2, "nowe konto: dwa pola");
    eq(await page.evaluate(() => document.activeElement.name), "p1", "pierwsze pole zaznaczone, choć konto przyszło po otwarciu");
    await calls(page);
    await page.keyboard.press("Escape");
    eq(await page.locator(".panel.login").count(), 1, "Esc nie zamyka logowania");
    eq(await calls(page), [], "Esc przy logowaniu nic nie wysyła");
    await page.click("[data-arg=login]");
    eq(await page.locator("input[type=password]").count(), 1, "przełącznik działa");
    await emit(page, "account", { name: "Niko", exists: true });
    await page.click("[data-arg=register]");
    eq(await page.locator("input[type=password]").count(), 2, "wybór gracza zostaje po nowych danych");
    eq(await page.locator(".login details[open]").count(), 0, "informacja o danych zwinięta");
    await page.click(".login summary");
    ok((await text(page, ".login details")).includes("Rockstar ID"), "informacja o danych po kliknięciu");
    await emit(page, "lobby", { online: { civ: 2, cop: 1, med: 0, mech: 0, total: 3 }, ms: 90000, hour: 20, bonus: 50 });
    ok((await text(page, ".lobby .online strong")).includes("3"), "aktywni gracze");
    ok((await text(page, ".lobby .event")).includes("1:"), "czas do zdarzenia");
    eq(await page.locator("input[name=remember]").isChecked(), true, "zapamiętanie domyślnie zaznaczone");
    await page.uncheck("input[name=remember]");
    await emit(page, "lobby", { online: { civ: 0, cop: 0, med: 0, mech: 0, total: 0 } });
    eq(await page.locator("input[name=remember]").isChecked(), false, "nowe dane nie cofają wyboru");
    eq(await page.locator(".lobby .event").count(), 0, "bez danych nie ma wiersza zdarzenia");
    await calls(page);

    const tryPassword = async (a, b, error) => {
      await page.fill("input[name=p1]", a);
      await page.fill("input[name=p2]", b);
      await page.press("input[name=p2]", "Enter");
      if (error) {
        eq(await text(page, ".error"), error, a);
        eq(await sends(page), [], "złe hasło nie wychodzi");
      }
    };
    const length = lua.pl.ui_pass_length.replace("%d", catalog.passwordMin).replace("%d", catalog.passwordMax);
    await tryPassword("abc", "abc", length);
    await tryPassword("a".repeat(catalog.passwordMax + 1), "a".repeat(catalog.passwordMax + 1), length);
    await tryPassword("ab cdefg", "ab cdefg", lua.pl.ui_pass_spaces);
    await tryPassword("sekret12", "sekret13", lua.pl.ui_pass_match);
    await tryPassword("sekret12", "sekret12");
    eq(await sends(page), [["cnr:auth", "register", "sekret12"]], "Enter wysyła");
    eq(await page.locator("input[name=p1]").inputValue(), "", "hasło wyczyszczone");
    eq(await page.locator("input[name=p2]").inputValue(), "", "powtórzenie wyczyszczone");
    ok(!(await page.content()).includes("sekret12"), "hasła nie ma w DOM");
    eq(await page.evaluate(() => localStorage.length + sessionStorage.length), 0, "nic nie zapisane");

    await emit(page, "account", { name: "Niko", exists: false, access: true });
    await tryPassword("sekret12", "sekret12", lua.pl.ui_access_needed);
    await page.waitForTimeout(650); // powyżej rejestracja już wyszła, a powtórka w 600 ms przepada
    await page.fill("input[name=access]", "wejscie");
    await page.press("input[name=access]", "Enter");
    eq(await sends(page), [["cnr:access", "wejscie"], ["cnr:auth", "register", "sekret12"]], "hasło serwera przed rejestracją");
    ok(!(await page.content()).includes("wejscie"), "hasła serwera nie ma w DOM");
    await noOverflow(page, "rejestracja z hasłem serwera");
    await page.clock.setFixedTime(new Date(Date.now() + 1000));
    if (shots) await page.screenshot({ path: path.join(shots, "login-haslo-serwera.png"), animations: "disabled" });

    await page.click("[data-arg=login]");
    eq(await page.locator("input[name=access]").count(), 0, "logowanie bez hasła serwera");
    await page.fill("input[name=p1]", "sekret12");
    await page.press("input[name=p1]", "Enter");
    eq(await sends(page), [["cnr:auth", "login", "sekret12"]], "logowanie");
    await page.fill("input[name=p1]", "sekret12");
    await page.press("input[name=p1]", "Enter");
    eq(await sends(page), [], "podwójne wysłanie w 600 ms zablokowane");
    await emit(page, "toast", { text: lua.pl.auth_wrong });
    ok((await text(page, ".notes")).includes("Złe hasło"), "odmowa serwera widoczna");
    ok(!(await text(page, ".notes")).includes("{"), "kody kolorów nie są tekstem");

    await page.fill("input[name=p1]", "zostaje");
    await menu(page);
    await menu(page, "login");
    eq(await page.locator("input[name=p1]").inputValue(), "", "zamknięcie czyści hasło");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "osiągnięcia i ranking tygodnia"() {
    const page = await open(1280, 720, "en");
    await fill(page);
    await menu(page, "main");
    await calls(page);
    await tab(page, "achievements");
    eq(await sends(page), [["cnr:achievements", "menu"]], "tylko odczyt");
    await emit(page, "achievements", {
      tasks: { 1: { key: "rob", tier: 2, progress: 4, goal: 10, money: 900, xp: 120 } },
      top: { 1: { key: "arrest", rows: { 1: { name: XSS, score: 17 } } }, 2: { key: "revive", rows: null } },
    });
    const body = await text(page, "main");
    for (const part of [XSS, "17", lua.en.ach_empty, "4 of 10", "120 XP"]) ok(body.includes(part), part);
    eq(await page.locator("main img").count(), 0, "nick jako tekst");
    await noOverflow(page, "achievements");
    await page.close();
  },

  async "admin i zmiana hasła"() {
    const page = await open(1280, 720, "en");
    await fill(page, { admin: {} });
    await menu(page, "main");
    eq(await page.locator("nav [data-arg=admin]").count(), 0, "zwykły gracz nie widzi zakładki");
    await emit(page, "admin", sample.admin);
    await tab(page, "admin");
    await framed(page, ".actions .btn");
    ok(await page.locator("main").evaluate(main => {
      const buttons = [...main.querySelectorAll(".actions .btn")];
      const players = main.querySelector("[data-k=players]").getBoundingClientRect();
      return buttons.length === 7 && new Set(buttons.map(b => b.offsetTop)).size === 2 &&
        buttons.every(b => b.offsetWidth < main.clientWidth / 2) &&
        !main.scrollTop && players.height > 0 && players.bottom <= main.getBoundingClientRect().bottom;
    }), "dwa rzędy akcji i lista graczy bez przewijania");
    await calls(page);
    const press = key => page.click(`.actions [data-k=${key}]`);
    await press("kick");
    eq(await sends(page), [], "bez nicku nic nie wychodzi");
    await page.click("[data-k=p5] button");
    eq(await page.locator("[name=who]").inputValue(), "5", "wybór z listy");
    await page.fill("[name=reason]", "spam {FF0000}");
    await press("ban0");
    eq(await sends(page), [], "ban pyta drugi raz");
    await emit(page, "admin", sample.admin); // nowe dane nie kasują wpisanych
    await press("ban0");
    eq(await sends(page), [["cnr:admin", "ban", "5", 0, "spam FF0000"]], "ban na zawsze");
    await press("mute");
    eq(await sends(page), [["cnr:admin", "mute", "5", 10, "spam FF0000"]], "wyciszenie");
    await press("ban0");
    await page.click("[data-k=p12] button");
    ok(!(await text(page, ".actions")).toLowerCase().includes("sure"), "zmiana gracza cofa potwierdzenie");
    await page.press("[name=who]", "Enter");
    eq(await sends(page), [], "Enter niczego nie robi");
    await page.click("[data-k=bTroll] button");
    eq(await sends(page), [["cnr:admin", "unban", "Troll", 0, ""]], "zdjęcie bana");

    await tab(page, "settings");
    eq(await page.evaluate(() => document.activeElement.tagName), "BUTTON", "ustawienia nie łapią pola hasła, strzałki działają");
    const change = async (a, b, c) => {
      await page.fill("[name=p0]", a); await page.fill("[name=p1]", b); await page.fill("[name=p2]", c);
      await page.press("[name=p2]", "Enter");
    };
    await change("stare123", "nowe1234", "nowe9999");
    eq(await text(page, ".error"), lua.en.ui_pass_match, "różne nowe hasła");
    eq(await sends(page), [], "złe nie wychodzi");
    await change("stare123", "nowe1234", "nowe1234");
    eq(await sends(page), [["cnr:password", "stare123", "nowe1234"]], "zmiana hasła");
    eq(await page.locator("[name=p0]").inputValue(), "", "stare hasło wyczyszczone");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "panel testowy"() {
    const page = await open(1280, 720, "pl");
    await fill(page, { test: {} });
    await menu(page, "main");
    eq(await page.locator("nav [data-arg=test]").count(), 0, "zwykły gracz nie widzi panelu");
    await emit(page, "test", sample.test);
    await tab(page, "test");
    ok((await calls(page)).some(c => c[0] === "testplaces"), "otwarcie pyta o miejsca");
    const last = async () => (await calls(page)).filter(c => c[0] !== "testplaces" && c[0] !== "camera");
    const press = arg => page.click(`main [data-act][data-arg="${arg}"]`);
    await press("money:1000");
    eq(await last(), [["test", "money", 1, "1000"]], "domyślnie na sobie");
    eq(await page.locator('[data-arg="stars:2"]').getAttribute("aria-pressed"), "true", "obecne gwiazdki zaznaczone");
    await press("5"); await press("role:med");
    eq(await last(), [["test", "role", 5, "med"]], "na wybranym graczu");
    for (const [sub, shot] of [["player", 1], ["travel", 1], ["gear", 1], ["events", 1], ["marks", 1]]) {
      await press(sub);
      await noMissing(page, "test " + sub);
      ok(await page.evaluate(() => { const m = document.querySelector("#app main"); return m.scrollWidth <= m.clientWidth + 1; }), "bez przewijania w bok: " + sub);
      if (process.argv[2] && shot) await page.screenshot({ path: path.join(process.argv[2], `test-${sub}.png`) });
      await last();
      if (sub === "travel") {
        await press("goto"); await press("go:1"); await press("set");
        eq(await last(), [["test", "goto", 5, ""], ["place", "1"], ["place", "set"]], "teleport i poprawka miejsca");
      }
      if (sub === "gear") { await press("car:comet"); eq(await last(), [["test", "car", 5, "comet"]], "auto"); }
      if (sub === "events") { await press("stop"); eq(await last(), [["test", "stop", 5, ""]], "koniec zdarzenia"); }
      if (sub === "marks") {
        await page.fill("[name=mark]", "zła {FF0000}ściana");
        await emit(page, "test", sample.test);
        await page.press("[name=mark]", "Enter");
        eq(await last(), [["test", "mark", 1, "zła FF0000ściana"]], "znacznik zawsze przy adminie");
        eq(await page.locator("[name=mark]").inputValue(), "", "pole wyczyszczone");
        await press("tomark:7"); await press("unmark:7");
        eq(await last(), [["test", "tomark", 5, "7"], ["test", "unmark", 5, "7"]], "lista znaczników");
      }
    }
    await emit(page, "test", { ...sample.test, players: [sample.test.players[0]], event: undefined });
    await press("events"); await press("event:bank");
    eq(await last(), [["test", "event", 1, "bank"]], "wybrany wyszedł, cel wraca na siebie");
    await emit(page, "test", { ...sample.test, event: undefined });
    await press("events"); await press("event:hill");
    eq(await last(), [["test", "event", 1, "hill"]], "nowy gracz z tym samym ID nie jest celem");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "wszystkie menu w obu językach, zdarzenia z kontraktu"() {
    for (const lang of ["pl", "en"]) {
      for (const [role, over] of [["civ", {}], ["cop", {}], ["med", {}], ["mech", {}], ["", {}]]) {
        const page = await open(1280, 720, lang);
        await fill(page, { state: state({ role, ...over }), skin: { role, id: 1 } });
        for (const key of ["rob", "arrest", "ticket"]) await emit(page, "timer", { key, ms: 30000 });
        await emit(page, "rob", { cash: 450 });
        await emit(page, "prompt", { text: lua[lang].ui_talk.replace("%s", lua[lang].place_bar), key: "E" });
        await emit(page, "dead", { text: "{FFAA00}/respawn", ms: 20000 });
        await emit(page, "invite", { id: 4, name: "Brucie", ms: 60000 });
        await emit(page, "levelup", { level: 9, reward: 900, new: [{ key: "cavalcade", kind: "car" }, { key: "M_Y_SWAT", kind: "skin" }] });
        await noMissing(page, `HUD ${lang} ${role}`);
        for (const name of MENUS) {
          await menu(page, name);
          const tabs = await page.locator("nav [data-act=tab]").evaluateAll(els => els.map(e => e.dataset.arg));
          for (const t of tabs.length ? tabs : [null]) {
            if (t) await tab(page, t);
            await noMissing(page, `${name}/${t} ${lang} ${role}`);
            await noOverflow(page, `${name}/${t} ${lang} ${role}`);
            ok(await page.evaluate(() => !!document.activeElement.closest(".panel")), `fokus w menu ${name}/${t}`);
            // kliknij wszystko, co wysyła, i sprawdź liczbę argumentów
            await page.evaluate(() => {
              for (const el of [...document.querySelectorAll("#app main [data-act]")]) {
                if (el.isConnected && !["lang", "confirm", "mode"].includes(el.dataset.act)) el.click();
              }
            });
            for (const [event, ...args] of await sends(page)) {
              eq(args.length, ARGS[event], `${event} w ${name}/${t}`);
              ok(args.every(a => ["string", "number", "boolean"].includes(typeof a) && a === a), `typy ${event}`);
            }
          }
          await menu(page);
        }
        eq(page.errors, [], `błędy JS ${lang} ${role}`);
        await page.close();
      }
    }
  },

  async "ubrania: zagnieżdżone listy, klawiatura i mysz"() {
    const page = await open();
    await fill(page);
    await emit(page, "state", state({ role: "civ" }));
    await emit(page, "look", { price: 50, parts: { 1: { id: 2, drawable: 3, texture: 1,
      options: { 1: { id: 0, count: 1 }, 2: { id: 3, count: 2 } } } } });
    await menu(page, "clothes");
    await tab(page, "look");
    await noMissing(page, "ubrania");
    await noOverflow(page, "ubrania");
    await calls(page);
    await page.keyboard.press("Enter");
    await page.click('[data-arg="texture:2:1"]');
    await page.click("[data-act=saveLook]");
    await tab(page, "outfits");
    eq(await calls(page), [["look", "drawable", 2, -1], ["camera", "look", 2], ["look", "texture", 2, 1],
      ["look", "save"], ["look", "cancel"], ["camera", "outfits"]], "podgląd i zapis");
    await menu(page, "base");
    await tab(page, "look");
    await emit(page, "state", state({ role: "med" }));
    ok((await text(page, "main")).includes(lua.pl.ui_need_civ), "tylko cywil");
    await page.close();
  },

  async "kamera postaci: obrót, zbliżenie, utrata fokusu"() {
    const page = await open(2520, 1080);
    await fill(page);
    await menu(page, "police");
    await tab(page, "outfits");
    ok(await page.locator(".backdrop.left").count(), "panel po lewej");
    await calls(page);
    for (const key of ["j", "l", "i", "k"]) await page.keyboard.press(key);
    await page.mouse.move(1600, 500);
    await page.mouse.down();
    await page.mouse.move(1640, 500);
    await page.mouse.up();
    await page.mouse.move(1700, 500);
    await tab(page, "role");
    eq(await calls(page), [["camera", "left"], ["camera", "right"], ["camera", "in"],
      ["camera", "out"], ["camera", "drag", 40], ["camera", "off"]], "bez zakupów");
    await menu(page, "base");
    await tab(page, "look");
    ok((await calls(page)).some(c => c[0] === "camera" && c[1] === "look" && c[2] === 1), "kadr pierwszej części");
    await page.evaluate(() => window.dispatchEvent(new Event("blur")));
    eq(await calls(page), [["close"]], "utrata fokusu zamyka menu");
    await page.close();
  },

  async "kupno auta: stany przycisku i podgląd"() {
    const page = await open();
    await fill(page);
    await calls(page);
    await menu(page, "dealer");
    const first = catalog.cars.find(c => c.group === "cars");
    const colour = catalog.colours[0][0];
    eq(await calls(page), [["preview", first.key, colour]], "wejście do salonu pokazuje auto");
    const buy = page.locator("[data-act=buycar]");
    const pick = async key => {
      const { group } = catalog.cars.find(c => c.key === key);
      if (!await page.locator(`.pick [data-arg=${key}]`).count()) await page.click(`.seg [data-arg=${group}]`);
      await page.click(`.pick [data-arg=${key}]`);
    };
    const reason = async (key, expected) => {
      await pick(key);
      eq(await buy.getAttribute("aria-disabled"), expected ? "true" : null, key);
      eq(expected ? await text(page, ".reason") : "", expected, key);
    };
    await reason("blista", lua.pl.ui_need_owned);
    await reason("cavalcade", lua.pl.ui_need_level.replace("%d", 9));
    eq(await text(page, ".pick [data-arg=cavalcade] small"), lua.pl.ui_missing_xp.replace("%d", 400), "XP do auta");
    await reason("manana", "");
    eq(await buy.evaluate(b => getComputedStyle(b).backgroundColor), "rgb(255, 206, 104)", "żółte tło kupna");
    await emit(page, "state", state({ money: 100 }));
    await reason("manana", lua.pl.ui_need_money.replace("%s", "$1\u00a0700"));
    await buy.click({ force: true });
    eq(await sends(page), [], "wyłączony przycisk nic nie wysyła");
    await emit(page, "state", state());
    await emit(page, "cars", { list: sample.cars.list, slots: 2 });
    await reason("manana", lua.pl.ui_need_slot);
    await emit(page, "cars", sample.cars);
    await emit(page, "state", cop());
    await reason("manana", lua.pl.ui_need_civ);
    await emit(page, "state", state());
    await calls(page);

    await pick("futo");
    eq(await calls(page), [["preview", "futo", colour]], "wybór auta");
    await page.click(".swatch[data-arg='27']");
    eq(await calls(page), [["preview", "futo", 27]], "wybór koloru");
    await emit(page, "cars", sample.cars);
    eq(await calls(page), [], "nowe dane nie powtarzają podglądu");
    await page.click("[data-act=buycar]");
    await page.click("[data-act=buycar]");
    eq(await sends(page), [["cnr:car:buy", "futo", 27]], "jedno kupno mimo dwóch kliknięć");
    await page.waitForTimeout(650);
    await page.click("[data-act=buycar]");
    eq(await sends(page), [["cnr:car:buy", "futo", 27]], "po 600 ms znów można");

    await page.click("[data-arg=bikes]");
    eq((await calls(page))[0][1], "faggio", "filtr motorów");
    eq(await page.locator(".pick .item").count(), catalog.cars.filter(c => c.group === "bikes").length, "same motory");
    await tab(page, "mycars");
    eq(await calls(page), [["preview"]], "zmiana zakładki chowa auto");
    await tab(page, "cars");
    await calls(page);
    await page.keyboard.press("Escape");
    eq(await calls(page), [["close"], ["preview"]], "Escape zamyka i chowa auto");
    eq(await page.locator(".panel").count(), 0, "menu zniknęło");
    await page.keyboard.press("Escape");
    eq(await calls(page), [], "bez menu Escape nic nie robi");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "klucz komputera"() {
    const page = await open(), key = "a".repeat(64), saved = () => page.evaluate(() => localStorage.getItem("cnr.login"));
    await page.evaluate(k => localStorage.setItem("cnr.login", k), key);
    await menu(page, "login");
    await calls(page);
    await emit(page, "account", { name: "Niko", exists: true, tryKey: true });
    eq(await sends(page), [["cnr:key", key]], "zapisany klucz idzie sam");
    eq(await saved(), null, "wysłany klucz znika z dysku");
    await emit(page, "account", { name: "Niko", exists: true, tryKey: true });
    eq(await sends(page), [], "jedna próba na wejście");
    await emit(page, "loginKey", { value: "b".repeat(64) });
    eq(await saved(), "b".repeat(64), "nowy klucz zapisany");
    ok(!(await page.content()).includes("bbbbbbbb"), "klucza nie ma w DOM");
    await emit(page, "loginKey", {});
    eq(await saved(), null, "odmowa kasuje klucz");
    await page.fill("input[name=p1]", "sekret12");
    await page.press("input[name=p1]", "Enter");
    eq(await sends(page), [["cnr:auth", "loginSave", "sekret12"]], "zaznaczone pole prosi o klucz");
    await emit(page, "adminPassword", {});
    eq(await page.locator("input[name=remember]").count(), 0, "administrator bez zapamiętania");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "garaż i pierwszy kurs"() {
    const page = await open();
    await fill(page, { job: {} });
    await menu(page, "main");
    await tab(page, "daily");
    await page.getByRole("button", { name: lua.pl.ui_first_start, exact: true }).click();
    eq(await sends(page), [["cnr:trucker"]], "kurs prosto z Wyzwań");
    await emit(page, "job", { kind: "truck", text: "Dowieź ładunek" });
    ok(await page.locator("[data-act=trucker]").count(), "panel podczas kursu");
    await tab(page, "mycars");
    await calls(page);
    eq(await page.locator("[data-act=park]").count(), 0, "bez auta w świecie");
    await emit(page, "state", state({ stars: 3 }));
    eq(await page.locator("[data-act=callcar]").first().getAttribute("aria-disabled"), null, "poszukiwany przywoła auto");
    const cars = await page.locator("[data-act=callcar]").evaluateAll(all => all.map(el => el.dataset.arg));
    await page.locator("[data-act=callcar]").first().focus();
    await page.keyboard.press("ArrowDown");
    await page.keyboard.press("Enter");
    eq((await calls(page)).concat(await sends(page)).flat().includes(cars[1]), true, "strzałka i Enter przywołują drugie auto");
    await emit(page, "state", state());
    await page.click("[data-act=garage]");
    eq(await calls(page), [["garage"]], "trasa do garażu");
    await emit(page, "garage", { active: "blista" });
    ok((await text(page, "[data-k=blista]")).includes(lua.pl.ui_out), "aktywne auto");
    await page.click("[data-act=park]");
    eq(await calls(page), [["park"]], "schowanie aktywnego auta");
    await emit(page, "garage", {});
    eq(await page.locator("[data-act=park]").count(), 0, "schowane");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "moje auta: stan procent i ubezpieczalnia"() {
    for (const lang of ["pl", "en"]) {
      const page = await open(1280, 720, lang);
      await fill(page, { job: {}, cars: { list: [
        { key: "blista", colour: 133, health: 43 },
        { key: "faggio", colour: 27, health: 0, insurance: 200 }], slots: 3 } });
      await menu(page, "main");
      await tab(page, "mycars");
      await noMissing(page, "moje auta " + lang);
      await noOverflow(page, "moje auta " + lang);
      const body = await text(page, "main");
      const stateText = n => n + "%"; // słowo „Stan” jest w nagłówku kolumny
      ok(body.includes(stateText(43)), "stan w procentach");
      ok(body.includes(stateText(0)), "stan wraka");
      eq(await page.locator("[data-act=callcar]").count(), 2, "oba auta można wezwać");
      await page.waitForTimeout(400);
      if (shots) await page.screenshot({ path: `${shots}/insurance-${lang}.png` });
      eq(await page.locator("[data-act=insurecar]").count(), 1, "ubezpieczalnia tylko przy zniszczonym");
      eq(await text(page, "[data-act=insurecar]"), lua[lang].ui_insurance.replace("%s", "$200"), "przycisk ubezpieczalni");
      await page.locator("[data-act=callcar][data-arg=faggio]").focus();
      await page.keyboard.press("ArrowDown");
      eq(await page.evaluate(() => document.activeElement.dataset.act), "insurecar", "strzałki dochodzą do ubezpieczalni");
      await page.keyboard.press("Enter");
      eq(await sends(page), [["cnr:car:insure", "faggio"]], "zamówienie ubezpieczalni");
      await page.click("[data-act=callcar][data-arg=faggio]");
      eq(await sends(page), [["cnr:car:call", "faggio"]], "wezwanie zniszczonego auta");
      await emit(page, "state", state({ role: "cop" }));
      eq(await page.locator("[data-act=insurecar]").getAttribute("aria-disabled"), "true", "tylko cywil");
      eq(page.errors, [], "błędy JS");
      await page.close();
    }
  },

  async "ekwipunek: stan, wybór broni i broń służbowa"() {
    const page = await open(1280, 720, "pl");
    await fill(page);
    await menu(page, "main");
    await calls(page);
    await tab(page, "gear");
    eq((await calls(page)).filter(c => c[0] === "inventory").length, 1, "otwarcie zakładki prosi o stan");
    await emit(page, "inventory", { armour: 65, weapons: [
      { key: "bat", ammo: 1, held: false }, { key: "pistol", ammo: 42, held: true }, { key: "sniper", ammo: 7, held: false }] });
    const body = await text(page, "main");
    for (const part of [lua.pl.item_bat, lua.pl.item_pistol, "42", lua.pl.ui_weapon_held, "65%"]) ok(body.includes(part), part);
    eq(await page.locator("[data-k=bat] .right").innerText(), "", "kij bez amunicji");
    eq(await page.locator("[data-k=sniper] .right").innerText(), "7", "amunicja przy broni");
    eq(await page.locator("[data-k=pistol] [data-act=hold]").getAttribute("aria-pressed"), "true", "broń w ręku oznaczona");
    eq(await page.locator("[data-k=armour]").evaluate(el => el.nextElementSibling.querySelector("i").style.width), "65%", "pasek kamizelki");
    ok(body.includes(lua.pl.ui_vest_none), "brak zapasu kamizelek");
    await emit(page, "vests", { list: { light: 1, heavy: 2 } });
    ok((await text(page, "main")).includes("3 / 3"), "zapas i limit");
    eq(await page.locator("[data-k=vest-light] .item").getAttribute("aria-disabled"), "true", "słabsza niż noszona");
    await sends(page);
    await page.click("[data-k=vest-heavy] [data-act=vest]");
    eq(await sends(page), [["cnr:vest:wear", "heavy"]], "założenie kamizelki");
    await emit(page, "kits", { list: { repairkit: 1 } });
    ok((await text(page, "main")).includes(lua.pl.ui_kits.toUpperCase()), "sekcja zestawów naprawczych");
    ok((await text(page, "[data-k=kit-repairkit]")).includes(lua.pl.ui_use), "przycisk Użyj");
    ok((await text(page, "[data-k=kit-repairkit]")).includes("×1"), "liczba zestawów");
    await sends(page);
    await page.click("[data-k=kit-repairkit] [data-act=kit]");
    eq(await sends(page), [["cnr:kit:use", "repairkit"]], "użycie zestawu");
    await emit(page, "kits", { list: { repairkit: 1, medkit: 2 } });
    ok((await text(page, "main")).includes(lua.pl.ui_medkits.toUpperCase()), "sekcja apteczek");
    ok((await text(page, "main")).includes("2 / 3"), "licznik apteczek");
    ok((await text(page, "[data-k=medkit-medkit]")).includes(lua.pl.ui_use), "przycisk Użyj apteczki");
    ok((await text(page, "[data-k=medkit-medkit]")).includes("×2"), "liczba apteczek");
    await sends(page);
    await page.click("[data-k=medkit-medkit] [data-act=medkit]");
    eq(await sends(page), [["cnr:medkit:use"]], "użycie apteczki");
    if (shots) await page.screenshot({ path: `${shots}/gear-vests.png` });
    await calls(page);
    await page.click("[data-k=bat] [data-act=hold]");
    eq(await calls(page), [["hold", "bat"]], "wybór broni w ręku");
    await emit(page, "inventory", { armour: 0, weapons: {} });
    ok((await text(page, "main")).includes(lua.pl.ui_no_weapons), "pusta lista broni");
    await emit(page, "state", cop());
    await emit(page, "inventory", { armour: 50, weapons: [{ key: "pistol", ammo: 120, held: true }] });
    ok((await text(page, "main")).toUpperCase().includes(lua.pl.ui_police_arms.toUpperCase()), "sekcja służbowa");
    eq(await page.locator("[data-k='arm:shotgun'] .item").getAttribute("aria-disabled"), null, "strzelba od poziomu 3");
    eq(await page.locator("[data-k='arm:mp5'] .item").getAttribute("aria-disabled"), "true", "MP5 od poziomu 7");
    ok((await text(page, "[data-k='arm:mp5']")).includes(lua.pl.ui_level_short.replace("%d", 7)), "poziom służby przy blokadzie");
    eq(await page.locator("[data-k='vest:50'] .item").getAttribute("aria-disabled"), null, "kamizelka 50 od poziomu 1");
    eq(await page.locator("[data-k='vest:100'] .item").getAttribute("aria-disabled"), "true", "kamizelka 100 od poziomu 5");
    await menu(page, "police");
    await tab(page, "gear");
    ok((await calls(page)).some(c => c[0] === "inventory"), "komisariat też prosi o stan");
    eq(await page.locator("main [data-act=gear]").count(), 1, "pobranie broni służbowej");
    await calls(page);
    await page.click("main [data-act=gear]");
    eq(await sends(page), [["cnr:gear"]], "ta sama akcja");
    await noMissing(page, "ekwipunek");
    await noOverflow(page, "ekwipunek");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "koło broni: pola, podświetlenie, środek i wybór"() {
    const page = await open(1280, 720, "pl");
    await fill(page);
    const weapons = [{ key: "bat", ammo: 1, held: false }, { key: "pistol", ammo: 34, held: true },
      { key: "shotgun", ammo: 12, held: false }, { key: "sniper", ammo: 5, held: false }];
    await calls(page);
    await emit(page, "wheel", { on: true, weapons });
    eq(await page.locator(".wheel .field").count(), 4, "broń jako pola");
    eq(await page.locator(".wheel .field.on").count(), 0, "bez kursora nic nie wybrane");
    let center = await text(page, ".wheel .center");
    ok(center.includes(lua.pl.item_pistol) && center.includes("34"), "środek: broń w ręku");
    const box = await page.locator(".wheel .dial").boundingBox();
    const cx = box.x + box.width / 2, cy = box.y + box.height / 2, r = box.width * .35;
    await page.mouse.move(cx, cy - r);
    eq(await page.locator(".wheel .field").first().evaluate(el => el.classList.contains("on")), true, "górne pole pod kursorem");
    center = await text(page, ".wheel .center");
    ok(center.includes(lua.pl.item_bat), "środek: wybrana broń");
    await page.mouse.move(cx + r, cy);
    eq(await page.locator(".wheel .field").nth(1).evaluate(el => el.classList.contains("on")), true, "prawe pole pod kursorem");
    center = await text(page, ".wheel .center");
    ok(center.includes(lua.pl.item_pistol) && center.includes("34"), "środek: nazwa i amunicja");
    await calls(page);
    await page.keyboard.press("Tab");
    eq(await calls(page), [["wheel", "pistol"]], "puszczenie TAB wybiera pole pod kursorem");
    eq(await page.locator(".wheel").count(), 0, "koło znika");

    await emit(page, "wheel", { on: true, weapons });
    const box2 = await page.locator(".wheel .dial").boundingBox();
    await page.mouse.move(box2.x + box2.width / 2, box2.y + box2.height / 2 - box2.width * .35);
    await calls(page);
    await emit(page, "wheel", { release: true });
    eq(await calls(page), [["wheel", "bat"]], "puszczenie widziane przez klienta też wybiera");
    eq(await page.locator(".wheel").count(), 0, "koło znika po release");

    await emit(page, "wheel", { on: true, weapons });
    await page.mouse.move(cx, cy);
    await calls(page);
    await emit(page, "wheel", { release: true });
    eq(await calls(page), [["wheel", ""]], "bez wyboru puste");
    eq(await page.locator(".wheel").count(), 0, "koło znika bez wyboru");

    await emit(page, "wheel", { on: true, weapons });
    await page.mouse.move(cx, cy - r);
    await calls(page);
    await page.evaluate(() => window.dispatchEvent(new Event("blur")));
    eq(await calls(page), [["wheel", ""]], "blur zamyka bez wyboru");
    eq(await page.locator(".wheel").count(), 0, "koło znika po blur");
    await emit(page, "wheel", {});
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "koło broni: więcej niż 8 pól i brak ikony"() {
    const page = await open(1440, 900, "en");
    await fill(page);
    const weapons = ["bat", "knife", "pistol", "shotgun", "uzi", "deagle", "mp5", "molotov", "ak47", "m4", "sniper"]
      .map((key, i) => ({ key, ammo: i + 1, held: i === 0 }));
    await emit(page, "wheel", { on: true, weapons });
    eq(await page.locator(".wheel .field").count(), 11, "wszystkie bronie jako pola");
    eq(await page.locator(".wheel .dial.many").count(), 1, "więcej niż 8 = węższe pola");
    eq(await page.evaluate(() => weaponIcon("nowa").getAttribute("src")), "img/weapons/nowa.png", "ścieżka ikony");
    const narrow = await page.locator(".wheel .field").first().evaluate(el => el.getBoundingClientRect().width);
    await emit(page, "wheel", { on: true, weapons: weapons.slice(0, 8) });
    const wide = await page.locator(".wheel .field").first().evaluate(el => el.getBoundingClientRect().width);
    ok(narrow < wide, "węższe pola");
    const first = page.locator(".wheel .field").first();
    if (await first.locator("img.weapon-icon").count()) await first.locator("img.weapon-icon").dispatchEvent("error");
    ok((await first.innerText()).includes(lua.en.item_bat), "bez ikony widać nazwę");
    await emit(page, "wheel", {});
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "sprzedaż, sklepy, stroje, bank, rola, praca, ekipa"() {
    const page = await open();
    await fill(page);
    await menu(page, "dealer");
    await tab(page, "mycars");
    await calls(page);
    await page.click("[data-k=sell-faggio] [data-act=confirm]");
    ok((await text(page)).includes(lua.pl.ui_sell_confirm.replace("%s", "$400")), "potwierdzenie z ceną floor(cena * sell)");
    eq(await sends(page), [], "bez potwierdzenia nie sprzedaje");
    await page.click("[data-act=unconfirm]");
    await page.click("[data-k=sell-faggio] [data-act=confirm]");
    await page.click("[data-act=sell]");
    eq(await sends(page), [["cnr:car:sell", "faggio"]], "sprzedaż");
    await menu(page, "garage");
    await tab(page, "mycars");
    eq(await page.locator("[data-act=confirm]").count(), 0, "w warsztacie nie ma sprzedaży");

    await menu(page, "food");
    eq(await page.locator(".items .item").count(), catalog.goods.filter(g => g.places.food).length, "tylko towary tego miejsca");
    await page.keyboard.press("Enter");
    eq(await sends(page), [["cnr:goods:buy", "snack"]], "Enter kupuje zaznaczone");
    await menu(page, "club");
    await page.click("[data-arg='cnr:dance']");
    eq(await sends(page), [["cnr:dance"]], "taniec w menu klubu");

    await menu(page, "guns");
    const sniper = page.locator("[data-arg=sniper]");
    eq(await sniper.getAttribute("aria-disabled"), "true", "za niski poziom");
    eq(await text(page, "[data-arg=sniper] small"), lua.pl.ui_missing_xp.replace("%d", 15800), "XP do broni kilka poziomów wyżej");
    eq(await text(page, ".note"), lua.pl.ui_xp_hint, "źródła XP");
    await sniper.focus();
    eq(await text(page, "footer"), lua.pl.ui_need_level.replace("%d", 20), "powód na dole");
    eq(await page.locator("footer.bad").count(), 1, "powód wyróżniony");
    await emit(page, "state", state({ stars: 2 }));
    eq(await page.locator("[data-arg=pistol]").getAttribute("aria-disabled"), "true", "poszukiwany nie kupi broni");

    await emit(page, "state", state());
    await menu(page, "clothes");
    eq(await calls(page), [["camera", "outfits"]], "kamera na wejściu");
    ok((await text(page, "[data-k=s1]")).includes(lua.pl.ui_wearing), "obecny strój oznaczony");
    await page.click("[data-k=s3] .item");
    eq(await calls(page), [], "wybór stroju bez zdarzenia");
    ok((await text(page, "[data-act=skin]")).includes(lua.pl.ui_buy_outfit), "przycisk stroju");
    await page.click("[data-act=skin]");
    eq(await sends(page), [["cnr:skin", 3]], "zmiana stroju");
    await emit(page, "state", cop());
    eq(await page.locator("[data-k=s2] .item").getAttribute("aria-disabled"), "true", "strój służbowy tylko w bazie");

    await emit(page, "state", state({ cash: 0 }));
    await menu(page, "bank");
    eq(await page.locator("[data-act=deposit]").getAttribute("aria-disabled"), "true", "nie ma czego wpłacić");
    await emit(page, "state", state());
    await page.click("[data-act=deposit]");
    eq(await sends(page), [["cnr:bank"]], "wpłata");

    await menu(page, "base");
    eq(await page.locator(".roles .item").count(), 4, "cztery role");
    await emit(page, "job", {});
    await page.click(".roles [data-arg=med]");
    eq(await sends(page), [["cnr:role:pick", "med"]], "wybór roli");
    await page.click(".roles [data-arg=mech]");
    eq(await sends(page), [["cnr:role:pick", "mech"]], "wybór mechanika");
    if (shots) await shoot(page, "mechanik-rola");
    await emit(page, "state", state({ role: "mech" }));
    await menu(page, "main");
    await tab(page, "work");
    await page.click("main [data-act=job]");
    eq(await sends(page), [["cnr:job:start", "wreck"]], "praca mechanika");
    if (shots) await shoot(page, "mechanik-praca");
    await emit(page, "state", state());
    await tab(page, "mycars");
    await page.click("[data-k=mechanic] .item");
    eq(await sends(page), [["cnr:mech:request"]], "wezwanie mechanika");
    if (shots) await shoot(page, "mechanik-wezwanie");

    await menu(page, "police");
    eq(await page.locator(".roles .item").count(), 2, "komisariat: cywil i policjant");
    await tab(page, "outfits");
    ok((await text(page, "main")).includes(lua.pl.ui_need_cop), "cywil nie dostanie munduru");
    await emit(page, "state", cop());
    await calls(page);
    await page.click("[data-k=s2] .item");
    eq(await calls(page), [], "wybór stroju bez zdarzenia");
    ok((await text(page, "[data-act=skin]")).includes(lua.pl.ui_uniform), "przycisk stroju");
    ok((await text(page, "[data-act=skin]")).includes(lua.pl.ui_free), "darmowy mundur");
    await page.click("[data-act=skin]");
    eq(await sends(page), [["cnr:skin", 2]], "mundur na komisariacie");
    await tab(page, "service");
    await page.click("[data-act=gear]");
    eq(await sends(page), [["cnr:gear"]], "broń służbowa");
    if (shots) await page.screenshot({ path: path.join(shots, "radiowozy.png"), animations: "disabled" });
    await page.click("[data-act=service][data-arg=POLICEB]");
    eq(await sends(page), [["cnr:car:service", "POLICEB"]], "wybrany radiowóz");
    eq(await page.locator("[data-act=service][data-arg=NOOSE]").getAttribute("aria-disabled"), "true", "za niski poziom służby");
    await emit(page, "state", state());

    await menu(page, "main");
    await tab(page, "work");
    await page.click("[data-act=trucker]");
    eq(await sends(page), [["cnr:trucker"]], "start zadania");
    for (const part of ["Cywil", "poz. 8"]) ok((await page.locator(".me .self").textContent()).includes(part), "HUD: " + part);
    ok((await text(page, "main")).includes("BANSHEE"), "auto na eksport");
    await emit(page, "job", sample.job);
    await page.click("[data-act=quit]");
    eq(await sends(page), [["cnr:job:quit"]], "porzucenie");
    await emit(page, "trucker", { company: { invite: "Port", top: [{ name: "Port", xp: 500 }] } });
    await menu(page, "trucker");
    await page.fill("[name=co_create]", "Gdynia");
    await page.click("[data-arg=create][data-act=company]");
    await page.click("[data-arg=accept][data-act=company]");
    eq(await sends(page), [["cnr:company", "create", "Gdynia"], ["cnr:company", "accept", "-"]], "firma i zaproszenie");
    const company = { name: "Port", level: 2, xp: 500, share: 10, bank: 250, members: [{ name: "Jan", boss: true }, { name: "Ola" }],
      log: [{ name: "Ola", amount: 45, kind: "order" }], top: [{ name: "Port", xp: 500 }] };
    await emit(page, "trucker", { company });
    eq(await page.locator("[name=co_withdraw]").count(), 0, "wypłaca tylko szef");
    await emit(page, "trucker", { company: { ...company, boss: true } });
    ok((await text(page, "main")).includes("FLATBED"), "następny model");
    await page.fill("[name=co_withdraw]", "25");
    await page.click("[data-arg=withdraw][data-act=company]");
    eq(await sends(page), [["cnr:company", "withdraw", "25"]], "bank firmy");
    await noOverflow(page, "firma");
    await page.click("[data-act=confirm][data-arg='boss:Ola']");
    await page.click("[data-act=company][data-arg='boss:Ola']");
    eq(await sends(page), [["cnr:company", "boss", "Ola"]], "przekazanie z potwierdzeniem");
    await emit(page, "trucker", { ready: true, desk: true,
      fleet: { burrito: { owned: true }, mule: { level: 3, price: 12000 }, packer: { wreck: true, owned: true, recovery: 3600, level: 7 } },
      orders: Array.from({ length: 8 }, (_, i) =>
      ({ id: i + 12, key: i % 2 ? "mule" : "burrito", ownPay: 1029, from: 0, to: 18, level: 1 + i % 4, van: i % 2 === 0, cargo: ["produce", "tech", "express", "fuel"][i % 4], limit: i % 4 === 2 ? 140 : undefined, pay: 720, metres: 1800, left: 60 })) });
    await menu(page, "trucker");
    eq(await page.locator(".dispatch .item").count(), 16, "tablica");
    ok((await text(page, ".dispatch")).includes(lua.pl.depot_18), "cel kursu");
    await noOverflow(page, "transport");
    if (shots) await page.screenshot({ path: path.join(shots, "trucker.png"), animations: "disabled" });
    ok((await text(page, ".dispatch")).includes(lua.pl.truck_missing), "brak auta");
    await page.click("[data-act=ownTruck][data-arg='12']");
    await page.click("[data-act=buyTruck]");
    await page.click("[data-act=recoverTruck]");
    eq(await sends(page), [["cnr:trucker:own", 12], ["cnr:car:buy", "mule", catalog.colours[0][0]], ["cnr:trucker:recover", "packer"]], "własne auto");
    await page.click("[data-act=loadTruck][data-arg='12']");
    eq(await sends(page), [["cnr:trucker:load", 12]], "tylko ID kursu");
    await emit(page, "trucker", { run: { kind: "truck", cargo: "express", pay: 720, count: 2, extra: 4, metres: 560, health: 83, left: 79 },
      stats: { runs: 5, earned: 3000, metres: 9000, best: 805 } });
    for (const part of ["83%", "560 m", "+4%", "$805"]) ok((await text(page, "main")).includes(part), part);
    await page.waitForTimeout(650); // po blokadzie podwójnego kliknięcia /quit
    await page.locator("main [data-act=quit]").focus();
    await page.keyboard.press("Enter");
    eq(await sends(page), [["cnr:job:quit"]], "anulowanie z tablicy");
    await menu(page, "main");
    await tab(page, "fun");
    eq(await sends(page), [["cnr:events", "menu"], ["cnr:redzone:info", "menu"]], "dane dopiero przy otwarciu zakładki");
    await emit(page, "events", { kind: "hill", ms: 240000, hour: 20, bonus: 50, record: { name: XSS, time: "81.4" },
      drift: { best: 12840, top: { 1: { name: XSS, score: 28500 }, 2: { name: "Niko", score: 12840 } } } });
    await emit(page, "redzones", { ms: 90000, closing: false, metres: 320,
      always: { 1: { key: "casino", metres: 1500 }, 2: { key: "airport", metres: "?" }, 3: { key: "sprunk", metres: 800 }, 4: { key: "swings", metres: 2100 }, 5: { key: "funfair", metres: 2500 },
        6: { key: "castle", metres: 300 }, 7: { key: "fish", metres: 900 }, 8: { key: "meat", metres: 250 } },
      top: { 1: { name: XSS, kills: 7 }, 2: { name: "Vlad", kills: 4 }, 3: { name: "Niko", kills: 1 } } });
    const fun = await text(page, "main");
    for (const part of [lua.pl.activity_hill, "4 min", "20:00", "+50%", "81.4 s", "90 s", "320 m", "1500 m", XSS, "7", "3. Niko", "28\u00a0500", "2. Niko", lua.pl.ui_fun_drift_mine]) ok(fun.includes(part), part);
    eq(await page.locator("main img").count(), 0, "nick jako tekst");
    await noOverflow(page, "rozrywka");
    if (shots) for (const [bg, css] of Object.entries(BG)) {
      await page.evaluate(v => { document.body.style.background = v; }, css);
      await page.screenshot({ path: path.join(shots, `fun-info-${bg}.png`), animations: "disabled" });
    }
    await emit(page, "redzones", { always: {}, top: {} });
    ok((await text(page, "main")).includes("Ruchoma redzone jest zamknięta"), "strefa zamknięta");
    for (const event of ["cnr:race", "cnr:waves", "cnr:hill", "cnr:manhunt", "cnr:stash", "cnr:mission", "cnr:jump", "cnr:bike", "cnr:meet", "cnr:club", "cnr:case", "cnr:blackmarket"]) {
      await page.click(`[data-act=fun][data-arg="${event}"]`);
      eq(await sends(page), [[event]], event);
    }
    await emit(page, "toast", { text: "linia A" });
    await emit(page, "toast", { text: "linia B" });
    ok(/linia A\s+linia B/.test(await text(page, ".notes")), "odpowiedź z kilku linii widoczna w całości");
    await menu(page, null);
    for (const [key, icon] of [["police_fined", "admin"], ["truck_done", "truck"], ["nieznany", "ok"], ["constructor", "ok"]]) {
      await emit(page, "toast", { text: "{55FF55}ikona " + key, key });
      eq(await page.locator(".toast").last().evaluate((el, d) => el.querySelector("path").getAttribute("d") === d, await page.evaluate(n => GLYPHS[n], icon)), true, "ikona " + key);
    }
    eq(await page.locator(".toast").last().innerText(), "ikona constructor", "kolor tekstu idzie na kafelek");
    for (const n of [3, 2, 1]) await emit(page, "toast", { text: `{FFCC00}${n}...` });
    eq(await page.locator(".toast").filter({ hasText: "..." }).allInnerTexts(), ["1..."], "odliczanie to jedno powiadomienie");
    for (let i = 1; i <= 7; i++) await emit(page, "toast", { text: "{55FF55}Kupione: rzecz " + i });
    await emit(page, "toast", { text: "{55FF55}Kupione: rzecz 7" });
    eq(await page.locator(".toast").count(), 5, "w grze najwyżej pięć, powtórka się nie dubluje");
    if (shots) await page.screenshot({ path: path.join(shots, "hud-notes.png"), animations: "disabled" });
    await menu(page, "main");
    eq(await page.locator(".toast").count(), 5, "otwarcie menu nie gubi powiadomień");
    await tab(page, "fun");
    await calls(page); // zapytania o dane przy otwarciu zakładki
    await emit(page, "timer", { key: "race", ms: 60000 });
    await page.click("[data-act=fun][data-arg='cnr:race:quit']");
    eq(await sends(page), [["cnr:race:quit"]], "rezygnacja z wyścigu");
    await menu(page, null);
    await emit(page, "race", { place: 1, of: 3, cp: 2, cps: 5, ms: 62000 });
    const raceHud = (await text(page, ".race")).replace(/\s+/g, " ");
    for (const part of [/1\/3/, /2\/5/, /1:0[2-5]/]) ok(part.test(raceHud), raceHud); // zegar idzie w trakcie testu
    if (shots) await page.screenshot({ path: path.join(shots, "hud-race.png"), animations: "disabled" });
    await emit(page, "race", {});
    eq(await page.locator(".race").count(), 0, "HUD wyścigu znika");
    await emit(page, "drop", { cash: 125000, ms: 252000, total: 300000, distance: 1350 });
    const dropHud = await text(page, "[data-k=drop]");
    for (const part of [/125/, /4:12/, /km/i]) ok(part.test(dropHud), dropHud);
    await noOverflow(page, "gotówka po śmierci");
    if (shots) await page.screenshot({ path: path.join(shots, "hud-drop.png"), animations: "disabled" });
    await emit(page, "drop", {});
    eq(await page.locator("[data-k=drop]").count(), 0, "licznik gotówki znika");
    const shot = async name => { if (shots) await page.screenshot({ path: path.join(shots, name), animations: "disabled" }); };
    await emit(page, "drift", { points: 12840, mult: 4, left: 600, link: 1500 });
    for (const part of ["12\u00a0840", "×4"]) ok((await text(page, ".drift")).includes(part), part);
    await noOverflow(page, "HUD driftu");
    await shot("hud-drift.png");
    await emit(page, "drift", {});
    eq(await page.locator(".drift").count(), 0, "HUD driftu znika");
    await emit(page, "driftEnd", { score: 12840, money: 250, xp: 25, best: true });
    for (const part of [lua.pl.ui_drift_best, "+$250", "25 XP"]) ok((await text(page, ".drift")).toLowerCase().includes(part.toLowerCase()), part);
    await shot("hud-drift-done.png");
    await emit(page, "driftEnd", { score: 900, money: 0, xp: 0, note: "wait", best: false });
    ok((await text(page, ".drift")).includes(lua.pl.ui_drift_wait), "powód braku nagrody");
    await noOverflow(page, "wynik driftu");
    await shot("hud-drift-wait.png");
    await menu(page, "main");
    await tab(page, "fun");
    await calls(page);
    await emit(page, "timer", { key: "race", ms: 0 });
    await emit(page, "state", cop());
    await page.click("[data-act=fun][data-arg='cnr:race']", { force: true });
    eq(await sends(page), [], "policjant się nie ściga");
    await emit(page, "state", state());

    await tab(page, "party");
    await framed(page, "main .btn");
    eq(await page.locator("[data-act=kick]").count(), 2, "lider wyrzuca");
    eq(await page.locator("[data-act=invite]").count(), 2, "zaprosić można tylko wolnych");
    await page.click("[data-act=invite][data-arg='4']");
    await page.click("[data-act=kick][data-arg='2']");
    await page.click("[data-act=confirm]");
    await page.click("[data-act=leave]");
    await page.fill("[name=chat]", "  {FF0000}na bank  ");
    await page.press("[name=chat]", "Enter");
    await emit(page, "invite", { id: 4, name: "Brucie", ms: 60000 });
    await page.click("[data-act=accept]");
    eq(await sends(page), [["cnr:party:invite", 4], ["cnr:party:kick", 2], ["cnr:party:leave"],
      ["cnr:party:chat", "FF0000na bank"], ["cnr:party:accept"]], "ekipa");
    await emit(page, "party", { ...sample.party, leader: 2 });
    eq(await page.locator("[data-act=kick]").count(), 0, "nie lider nie wyrzuca");
    await emit(page, "invite", {});
    eq(await page.locator("[data-act=accept]").count(), 0, "koniec zaproszenia");
    await tab(page, "settings");
    await page.click("[data-act=lang][data-arg=en]");
    eq((await calls(page)).pop(), ["lang", "en"], "zmiana języka");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "gang: założenie, członkowie, bank i rangi"() {
    const page = await open();
    await fill(page, { gang: {}, state: state({ money: 4000 }) });
    await menu(page, "main");
    await tab(page, "gang");
    await framed(page, "[data-form=gang] .btn");
    eq(await sends(page), [["cnr:gang", "menu"]], "zakładka prosi o dane");
    await page.fill("[name=name]", "Nocne Wilki");
    await page.fill("[name=tag]", "WLK");
    await page.press("[name=tag]", "Enter");
    eq(await sends(page), [], "za mało pieniędzy");
    await emit(page, "state", state());
    await page.click("[data-act=gangcolour][data-arg=blue]");
    await page.press("[name=tag]", "Enter");
    await emit(page, "ganginvite", { from: "Brucie", name: "Mewy", tag: "MEW", ms: 60000 });
    await page.click("[data-act=gangaccept]");
    eq(await sends(page), [["cnr:gang:create", "Nocne Wilki", "WLK", "blue"], ["cnr:gang:accept"]], "założenie i zaproszenie");
    await shoot(page, "gang-brak");
    await emit(page, "gang", sample.gang);
    eq(await page.locator("[data-act=gangaccept]").count(), 0, "z gangiem nie ma zaproszenia");
    await framed(page, "main .btn");
    ok(await page.locator('.acts [data-arg^="kick:"]').evaluateAll(kicks => kicks.length === 2 && kicks.every(k => {
      const r = k.getBoundingClientRect(), row = k.closest(".row");
      const name = row.querySelector("bdi").getBoundingClientRect();
      return r.top === k.parentElement.firstElementChild.getBoundingClientRect().top &&
        r.top < name.bottom && r.bottom > name.top && r.right <= row.getBoundingClientRect().right;
    })), "Wyrzuć obok gracza i pozostałych akcji");
    await shoot(page, "gang-szef");
    await page.click("[data-arg='promote:" + XSS + "']");
    await page.click("[data-act=confirm][data-arg='kick:" + XSS + "']");
    eq((await sends(page)).length, 1, "wyrzucenie czeka na potwierdzenie");
    await page.click("[data-act=gang][data-arg='kick:" + XSS + "']");
    await page.fill("[name=amount]", "abc");
    await page.click("[data-act=gangbank][data-arg=deposit]");
    await page.fill("[name=amount]", "500");
    await page.click("[data-act=gangbank][data-arg=withdraw]");
    await page.fill("[name=chat]", " {FF0000}hej ");
    await page.press("[name=chat]", "Enter");
    await page.click("[data-act=ganginvite][data-arg='4']");
    await page.click("[data-act=confirm][data-arg=disband]");
    await page.click("[data-act=gangdisband]");
    eq(await sends(page), [["cnr:gang:member", XSS, "kick"], ["cnr:gang:bank", "withdraw", 500], ["cnr:gang:chat", "FF0000hej"],
      ["cnr:gang:invite", 4], ["cnr:gang:disband", "WLK"]], "akcje szefa");
    if (shots) {
      await page.evaluate(() => { document.querySelector("#app main").scrollTop = 1e6; });
      await shoot(page, "gang-dol");
    }
    await emit(page, "gang", { ...sample.gang, rank: 1 });
    eq(await page.locator("[data-act=gang], [data-act=ganginvite], [data-arg=withdraw], [data-arg^='kick:']").count(), 0, "członek nie zarządza");
    await page.click("[data-act=confirm][data-arg=gangleave]");
    await page.click("[data-act=gangleave]");
    eq(await sends(page), [["cnr:gang:leave"]], "odejście");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "obce nicki są tekstem"() {
    const page = await open();
    await fill(page);
    for (const name of ["party", "gang", "wanted"]) {
      await menu(page, "main");
      await tab(page, name);
      ok((await text(page, "main")).includes(XSS), name);
    }
    await tab(page, "gang");
    await emit(page, "gang", {});
    await emit(page, "ganginvite", { from: XSS, name: XSS.slice(0, 20), tag: "WLK", ms: 60000 });
    ok((await text(page, ".invited")).includes(XSS), "zaproszenie do gangu");
    await menu(page);
    ok((await text(page, ".mates")).includes(XSS), "HUD");
    await emit(page, "invite", { id: 3, name: XSS, ms: 5000 });
    ok((await text(page, ".invite")).includes(XSS), "zaproszenie");
    eq(await page.locator("#app img").count(), 0, "żadnego <img>");
    eq(page.errors, [], "błędy JS i okna alert");
    await page.close();
  },

  async "puste listy jako {} [] null i dane w dowolnej kolejności"() {
    for (const empty of [{}, [], null]) {
      const page = await open();
      await menu(page, "main"); // menu przed jakimikolwiek danymi
      await emit(page, "account", { name: "Niko", exists: true });
      await emit(page, "state", state({ role: "" }));
      await emit(page, "cars", { list: empty, slots: 2 });
      await emit(page, "party", { me: 1, leader: 1, members: empty });
      await emit(page, "daily", { day: { key: "all", bonus: 1.25 }, left: 10, streak: 0, tasks: empty, all: { money: 1, xp: 1, done: false } });
      for (const name of ["players", "wanted", "party", "job", "export", "invite", "rob", "dead", "prompt", "skin", "gang", "gangs", "ganginvite", "daily"]) {
        if (name !== "daily") await emit(page, name, empty);
      }
      await emit(page, "levelup", { level: 2, reward: 200, new: empty });
      await emit(page, "catalog", { ...catalog, goods: empty });
      for (const name of MENUS) {
        await menu(page, name);
        for (const t of await page.locator("nav [data-act=tab]").evaluateAll(els => els.map(e => e.dataset.arg))) await tab(page, t);
      }
      await emit(page, "open", empty);
      await emit(page, "nieznane", empty);
      eq(page.errors, [], "błędy JS dla " + JSON.stringify(empty));
      await page.close();
    }
  },

  async "pisanie, fokus i przewijanie przetrwają nowe dane"() {
    const page = await open();
    await fill(page);
    await menu(page, "main");
    await tab(page, "party");
    await page.fill("[name=chat]", "jedziemy na");
    await page.evaluate(() => { const i = document.querySelector("[name=chat]"); i.focus(); i.setSelectionRange(2, 5); });
    await page.locator("main").evaluate(m => { m.scrollTop = 120; });
    const before = await page.locator("main").evaluate(m => m.scrollTop);
    await fill(page, { players: [{ id: 7, name: "Nowy", role: "civ", level: 1, party: false }, ...sample.players] });
    await emit(page, "open", { menu: "main" });
    eq(await page.evaluate(() => {
      const i = document.activeElement;
      return [i.name, i.value, i.selectionStart, i.selectionEnd, document.querySelector("main").scrollTop];
    }), ["chat", "jedziemy na", 2, 5, before], "pole, zaznaczenie i przewinięcie");

    await menu(page, "dealer");
    await page.click(".seg [data-arg=drift]");
    ok((await text(page, ".pick")).includes("Futo Drift"), "driftowozy w salonie");
    await noOverflow(page, "salon drift");
    if (shots) await page.screenshot({ path: path.join(shots, "dealer-drift.png"), animations: "disabled" });
    for (const group of catalog.carGroups) {
      await page.click(`.seg [data-arg=${group}]`);
      const items = page.locator(".pick .item");
      eq(await items.count(), catalog.cars.filter(c => c.group === group).length, group);
      await items.last().click();
      await noOverflow(page, "salon " + group);
    }
    await page.click(".seg [data-arg=sport]");
    await page.click(".pick [data-arg=sultanrs]");
    const top = await page.locator(".pick").evaluate(e => e.scrollTop);
    ok(top > 0, "lista aut przewinięta");
    await fill(page);
    eq(await page.evaluate(() => [document.activeElement.dataset.arg, document.querySelector(".pick").scrollTop]), ["sultanrs", top], "salon");

    await menu(page);
    await emit(page, "account", { name: "Niko", exists: true });
    await menu(page, "login");
    await page.fill("[name=p1]", "w trakcie");
    await emit(page, "texts", { lang: "en", list: lua.en });
    await emit(page, "account", { name: "Niko", exists: true });
    eq(await page.locator("[name=p1]").inputValue(), "w trakcie", "hasło w trakcie pisania");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "klawiatura"() {
    const page = await open();
    await fill(page);
    await menu(page, "base");
    const focused = () => page.evaluate(() => document.activeElement.dataset.arg);
    const selected = () => page.locator("nav [aria-selected=true]").getAttribute("data-arg");
    eq(await focused(), "civ", "pierwsza pozycja zaznaczona");
    await page.keyboard.press("ArrowDown");
    eq(await focused(), "cop", "w dół");
    await page.keyboard.press("ArrowUp");
    await page.keyboard.press("ArrowUp");
    eq(await focused(), "mech", "zawija się");
    await page.keyboard.press("ArrowRight");
    eq(await selected(), "cars", "w prawo: następna zakładka");
    await calls(page);
    await page.keyboard.press("ArrowDown");
    eq((await calls(page))[0][0], "preview", "samo zaznaczenie auta je pokazuje");
    await page.keyboard.press("Enter");
    eq(await sends(page), [], "Enter na aucie nie kupuje");
    eq(await page.evaluate(() => document.activeElement.dataset.act), "buycar", "tylko przechodzi do przycisku");
    await page.keyboard.press("ArrowLeft");
    eq(await selected(), "role", "w lewo");
    const ring = await page.evaluate(() => getComputedStyle(document.activeElement).outlineStyle);
    eq(ring, "solid", "widoczna ramka fokusu");
    await page.close();
  },

  async "menu główne: lista, skróty, Backspace i pad"() {
    const page = await open();
    await fill(page);
    const pad = key => emit(page, "pad", { key });
    const focused = () => page.evaluate(() => document.activeElement.dataset.arg);
    await pad("ArrowDown"); // bez menu nic nie robi
    await emit(page, "open", { menu: "main", pad: true });
    eq([await focused(), await page.locator("main").count()], ["profile", 0], "lista działów");
    ok(!(await text(page, ".hints")).includes("Enter"), "podpowiedzi pada");
    eq(await page.locator(".hints kbd svg.glyph").evaluateAll(icons => icons.map(i => i.parentElement.getAttribute("aria-label"))),
      ["↑", "↓"], "kierunki listy jako SVG");
    ok(await page.locator(".hints").evaluate(el => {
      const key = el.querySelector("kbd:not([aria-label])");
      return [...el.querySelectorAll("svg")].every(icon => {
        const a = icon.getBoundingClientRect(), b = icon.parentElement.getBoundingClientRect();
        return Math.abs(b.height - key.offsetHeight) < 1 && Math.abs(b.width - key.offsetWidth) < 1 &&
          Math.abs(a.left + a.right - b.left - b.right) < 1 && Math.abs(a.top + a.bottom - b.top - b.bottom) < 1 &&
          getComputedStyle(icon).stroke === getComputedStyle(key).color;
      });
    }), "wysokość strzałek jak innych klawiszy");
    await emit(page, "state", state({ money: 5 }));
    await pad("ArrowDown");
    await emit(page, "state", state());
    eq(await focused(), "gear", "w dół o jeden, nowe dane nie ruszają zaznaczenia");
    const walk = async (...keys) => { for (const k of keys) await pad("Arrow" + k); return focused(); };
    eq(await walk("Up", "Up"), "test", "z góry na dół");
    eq(await walk("Down"), "profile", "za ostatnim jest pierwszy");
    eq(await walk("Up", "Up", "Up"), "settings", "krzyżakiem do ustawień");
    await pad("Enter");
    eq(await text(page, "h1"), lua.pl.ui_tab_settings, "A otwiera dział");
    ok(await page.evaluate(() => !!document.activeElement.closest("main")), "fokus w dziale");
    await page.fill("[name=p0]", "ab");
    await page.keyboard.press("Backspace");
    eq(await page.locator("[name=p0]").inputValue(), "a", "Backspace w polu kasuje literę");
    ok((await text(page, ".hints")).includes("Backspace"), "klawiatura zmienia podpowiedzi");
    await pad("Backspace");
    eq([await focused(), await page.locator("main").count()], ["settings", 0], "B wraca na ten sam wiersz");
    await calls(page);
    await page.keyboard.press("Backspace");
    eq([await calls(page), await page.locator(".panel").count()], [[["close"]], 0], "z listy zamyka");

    await emit(page, "open", { menu: "main" });
    await page.keyboard.press("7");
    eq(await text(page, "h1"), lua.pl.ui_classic_garage, "7 otwiera garaż");
    await page.keyboard.press("Backspace");
    eq(await focused(), "mycars", "powrót na garaż");
    await page.hover(".root [data-arg=party]");
    await page.mouse.move(300, 300);
    await page.hover(".root [data-arg=party]");
    eq([await focused(), await text(page, "[data-arg=party] .count")], ["party", "3"], "mysz zaznacza, licznik w rogu");
    for (const n of [9, 10, 11, 12, 13]) {
      await page.evaluate(n => {
        TABS.main = ["profile", "daily", "achievements", "work", "fun", "mycars", "party", "wanted", "settings", "admin", "test", "bank", "gear"].slice(0, n);
        render();
      }, n);
      eq(await page.evaluate(() => {
        const nav = document.querySelector(".root");
        return [nav.children.length, nav.scrollHeight <= nav.clientHeight,
          [...nav.children].every(b => b.scrollWidth <= b.clientWidth)];
      }), [n, true, true], "lista bez przewijania i przycięć: " + n);
      if (shots) await page.screenshot({ path: path.join(shots, `root-${n}.png`), animations: "disabled" });
    }
    await menu(page);

    await emit(page, "open", { menu: "dealer", pad: true });
    await page.click(".pick [data-arg=manana]");
    await pad("Enter");
    eq(await page.evaluate(() => document.activeElement.dataset.act), "buycar", "A na aucie idzie do kupna");
    eq(await sends(page), [], "i jeszcze nie kupuje");
    await pad("Enter");
    eq((await sends(page)).length, 1, "drugie A kupuje raz");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "tabela graczy pod klawiszem"() {
    const page = await open();
    await fill(page, { players: [{ id: 1, name: "Niko", role: "civ", level: 8, tag: "LCK", stars: 2, admin: true, kills: 12, deaths: 5, runs: 31, ping: 40 },
      { id: 4, name: "Brucie", role: "cop", level: 21, stars: 0, kills: 3, deaths: 9, runs: 0, ping: 55 },
      { id: 5, name: XSS, role: "", level: 1, stars: 0, kills: 0, deaths: 0, runs: 0, ping: 70 }] });
    eq(await page.locator(".board").count(), 0, "ukryta");
    await emit(page, "board", { on: true });
    eq(await page.locator(".board tbody tr").count(), 3, "wszyscy");
    ok((await text(page, ".board tbody tr:first-child")).includes("Brucie"), "najwyższy poziom na górze");
    eq((await page.locator(".board tbody tr:nth-child(2) td").allInnerTexts()).slice(2), ["8", "12", "5", "31", "40"], "statystyki");
    eq(await page.locator(".board tr.mine").evaluate(e => getComputedStyle(e).position), "static", "własny wiersz stoi w tabeli");
    if (shots) await page.screenshot({ path: path.join(shots, "tabela.png") });
    await menu(page, "main");
    eq(await page.locator(".board").count(), 0, "w menu nie ma tabeli");
    await menu(page);
    await emit(page, "players", Array.from({ length: 32 }, (_, i) => ({ id: i + 1, name: "Gracz" + i, role: "civ", level: i, kills: 0, deaths: 0, runs: 0, ping: 200 })));
    eq(await page.locator(".board").evaluate(e => e.scrollHeight <= e.clientHeight + 1), true, "pełny serwer mieści się w tabeli");
    await emit(page, "board", { on: false });
  },

  async "HUD: panel zadań i klawisze"() {
    const page = await open();
    await fill(page, { job: {} });
    const goals = () => page.locator(".goals").count();
    ok(await goals() === 0 && (await text(page, ".me .todo")).includes("0/1") && (await text(page, ".me .todo kbd")) === catalog.tasksKey, "domyślnie jedna linijka obok radaru");
    const edges = await page.locator(".todo b, .saved b, .cash b").evaluateAll(nodes => nodes.map(n => n.getBoundingClientRect().right));
    ok(edges.length === 3 && Math.max(...edges) - Math.min(...edges) < 1, "licznik i kwoty wyrównane do prawej");
    eq(await page.locator(".keyline kbd").allInnerTexts(), [catalog.menuKey, catalog.useKey, catalog.medkitKey, catalog.vestKey, catalog.chatKey, catalog.boardKey, catalog.tasksKey, catalog.wheelKey], "po wejściu lista klawiszy");
    ok((await text(page, ".keyline")).includes("/discord"), "komendy na stałe");
    await emit(page, "command", { text: "/rob: napad" });
    ok((await text(page, ".bottom .command")).includes("/rob"), "komenda tego miejsca");
    await emit(page, "command", {});
    await emit(page, "tasks", {});
    eq(await page.locator(".todo").count(), 0, "panel zastępuje linijkę");
    const now = () => text(page, ".goals .now");
    eq([await goals(), await page.locator(".goals li").count(), await page.locator(".goals .segs .bar").count()], [1, 3, 3], "pierwsze kroki");
    ok((await now()).includes(lua.pl.ui_job_truck) && (await text(page, ".goals .now .key")).includes(lua.pl.ui_tab_daily), "wskazówka i gdzie zacząć");
    ok((await text(page, ".goals .line")).includes("$1\u00a0000 · 100 XP"), "nagroda");
    eq(await page.locator(".hotkeys").count(), 0, "bez drugiego paska");
    eq(await page.locator(".keyline kbd:visible").allInnerTexts(),
      [catalog.menuKey, catalog.useKey, catalog.medkitKey, catalog.vestKey, catalog.chatKey, catalog.boardKey, catalog.tasksKey, catalog.wheelKey], "klawisze z katalogu");
    ok((await text(page, ".keyline")).includes(lua.pl.ui_key_tasks_hide), "F7 chowa panel");
    await emit(page, "prompt", { key: "LB", pad: true });
    eq((await page.locator(".keyline kbd:visible").allInnerTexts())[0], catalog.padMenuKey, "pad");
    await emit(page, "prompt", { key: "E", pad: false });

    const first = { ...sample.daily.first, tasks: [{ key: "car", progress: 1, goal: 1 }, { key: "truck", progress: 1, goal: 1 }, { key: "rob", progress: 0, goal: 1 }] };
    await emit(page, "daily", { ...sample.daily, first });
    eq([await page.locator(".goals .done .check svg").count(), await page.locator(".goals .now").count()], [2, 1], "zrobione odhaczone");
    ok((await now()).includes(lua.pl.ui_first_rob), "następny krok");
    const daily = { ...sample.daily, first: undefined };
    await emit(page, "daily", daily);
    ok((await text(page, ".goals h2")).toLowerCase() === lua.pl.ui_tab_daily.toLowerCase() && (await text(page, ".goals .line")).includes("180 XP"), "po pierwszych krokach wyzwania dnia");
    ok((await now()).includes("1/2"), "postęp");
    eq(await text(page, ".goals .payout"), "$700 · 100 XP", "nagroda bieżącego zadania");
    await emit(page, "daily", sample.daily);
    await emit(page, "state", state({ role: "med" }));
    eq(await page.locator(".goals .now").getAttribute("data-k"), "patient", "służba ma priorytet przed pierwszymi krokami");
    await emit(page, "state", state());
    eq(await page.locator(".goals .now").getAttribute("data-k"), "car", "powrót do pierwszych kroków");
    await emit(page, "daily", daily);
    await menu(page, "main");
    await tab(page, "daily");
    eq(await text(page, '[data-k="remaining"] b'), "$3\u00a0100 · 360 XP", "tylko otwarte zadania i premia");
    await emit(page, "daily", { ...daily, tasks: daily.tasks.map(task => ({ ...task, progress: task.goal })) });
    eq(await page.locator('[data-k="remaining"]').count(), 0, "po komplecie nie ma kwoty do zdobycia");
    await emit(page, "daily", daily);
    await menu(page);

    await emit(page, "tasks", {});
    eq([await goals(), await page.evaluate(() => JSON.parse(localStorage.getItem("cnr.hud")).tasks)], [0, "hide"], "schowany i zapamiętany");
    eq(await page.locator(".todo").count(), 1, "zostaje linijka z klawiszem");
    await menu(page, "main");
    eq([await goals(), await page.locator(".hotkeys, .keyline").count()], [0, 0], "w menu nie ma panelu ani podpowiedzi");
    await emit(page, "tasks", {}); // przy otwartym menu nic nie robi
    await tab(page, "settings");
    eq(await page.locator('[data-arg="tasks:hide"]').getAttribute("aria-pressed"), "true", "to samo ustawienie w menu");
    await page.click('[data-arg="tasks:show"]');
    await menu(page);
    eq(await goals(), 1, "włączony z ustawień");

    for (const [name, on, off] of [["race", { place: 1, of: 2, cp: 0, cps: 3, ms: 0 }, {}], ["rob", { cash: 50 }, {}],
      ["dead", { text: "x", ms: 9000 }, {}]]) {
      await emit(page, name, on);
      eq(await goals(), 0, "ukryty: " + name);
      await emit(page, "tasks", {});
      await emit(page, name, off);
      eq(await goals(), 1, "wraca, klawisz w tym czasie nic nie zmienił: " + name);
    }
    await emit(page, "timer", { key: "hill", ms: 240000 });
    eq(await goals(), 1, "zdarzenie z zegarem nie chowa zadań");
    await emit(page, "tasks", {});
    eq(await goals(), 0, "F7 działa w trakcie zdarzenia");
    await emit(page, "tasks", {});
    eq(await goals(), 1, "i pokazuje z powrotem");
    await emit(page, "timer", { key: "hill", ms: 0 });
    await page.evaluate(() => { setHud("detail:minimal"); render(); });
    eq([await goals(), await page.locator(".hotkeys").count()], [0, 0], "minimalny HUD");
    await page.evaluate(() => { setHud("detail:full"); render(); });
    await emit(page, "daily", { ...daily, tasks: daily.tasks.map(task => ({ ...task, progress: task.goal })) });
    eq([await goals(), await page.locator(".hotkeys kbd").count()], [0, 0], "wszystko zrobione");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  // Strażnik: tych rzeczy żadna zmiana HUD-u nie może schować.
  async "HUD: stałe rzeczy widać w każdym stanie"() {
    const page = await open(1280, 720, "pl");
    await emit(page, "state", state());
    await emit(page, "daily", sample.daily);
    const check = async (name, full = true) => {
      eq(await page.locator(".keyline kbd:visible, .todo kbd:visible, .goals kbd:visible, .hotkeys kbd:visible").allInnerTexts(),
        full ? [catalog.menuKey, catalog.useKey, catalog.medkitKey, catalog.vestKey, catalog.chatKey, catalog.boardKey, catalog.tasksKey, catalog.wheelKey] : [catalog.menuKey],
        "każdy klawisz raz: " + name);
      for (const part of [".me .self", ".me .saved", ".me .cash", '.keyline [data-k=ui_key_menu]', ...full ? [".me .xpline", '.keyline [data-k=help]'] : []])
        ok(await page.locator(part).isVisible(), name + ": " + part);
    };
    for (const tasks of ["hide", "show"]) {
      await page.evaluate(v => { setHud("tasks:" + v); render(); }, tasks);
      await check("zadania " + tasks);
      if (shots) await page.screenshot({ path: path.join(shots, "hud-" + tasks + ".png"), animations: "disabled" });
      for (const [name, on, off] of [["rob", { cash: 50 }, {}], ["race", { place: 1, of: 2, cp: 0, cps: 3, ms: 0 }, {}],
        ["timer", { key: "ticket", ms: 9000 }, { key: "ticket", ms: 0 }]]) {
        await emit(page, name, on);
        await check(tasks + " " + name);
        await emit(page, name, off);
      }
      await emit(page, "state", state({ cash: 0 }));
      await check(tasks + " bez gotówki");
      await emit(page, "state", cop());
      await check(tasks + " policjant");
      await emit(page, "state", state());
    }
    await page.evaluate(() => { setHud("detail:minimal"); render(); });
    await check("minimalny", false);
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "HUD: panel zadań na nic nie wchodzi"() {
    for (const [w, h] of [[1280, 720], [1920, 1080], [3440, 1440]]) for (const lang of ["pl", "en"]) for (const size of ["100", "115"]) {
      const page = await open(w, h, lang);
      await page.evaluate(size => { setHud("size:" + size); setHud("tasks:show"); }, size);
      await fill(page, { job: {}, state: state({ money: 1284350, cash: 6400, stars: 3 }),
        party: { ...sample.party, members: [...sample.party.members, { id: 8, name: "Packie", role: "civ", level: 5, stars: 2, dead: false, distance: 90 }] } });
      const check = async (what, visible) => {
        const seen = await page.evaluate(() => {
          const box = q => [...document.querySelectorAll("#app " + q)].map(e => [q, e.getBoundingClientRect()]).filter(([, r]) => r.width);
          const keys = box(".keyline");
          const mine = [...box(".goals"), ...keys, ...box(".me")], out = [];
          for (const [a, r] of mine) for (const [b, o] of [...box(".mates"), ...box(".toast"), ...box(".objective"), ...box(".prompt"), ...box(".invite"), ...mine]) {
            if (a !== b && r.left < o.right - 1 && o.left < r.right - 1 && r.top < o.bottom - 1 && o.top < r.bottom - 1) out.push(a + b);
          }
          return [out, box(".goals").length, keys.length];
        });
        const where = `${what} ${w}x${h} ${lang} ${size}%`;
        eq(seen[2], 1, "widać pasek klawiszy: " + where);
        eq(seen[0], [], where);
        if (visible !== undefined) eq(seen[1], visible, "widać panel: " + where);
        await noOverflow(page, where);
        if (shots) await page.evaluate(css => { document.documentElement.style.background = css; }, BG[size === "115" ? "bright" : "dark"]);
        if (shots) await page.waitForTimeout(250);
        if (shots) await page.screenshot({ path: path.join(shots, `goals-${what}-${w}-${lang}-${size}.png`) }); // z wyłączonymi animacjami powiadomienia są już wygaszone
      };
      await emit(page, "prompt", { text: lua[lang].ui_talk.replace("%s", lua[lang].place_food) + " · " + lua[lang].ui_rob_hint, key: "E", pad: false });
      await emit(page, "invite", { id: 4, name: "Brucie", ms: 60000 });
      await check("party", 1);
      await emit(page, "party", {});
      await emit(page, "invite", {});
      await check("solo", 1);
      ok(!await page.locator(".goals.tight").count(), "bez tłoku cały panel " + w);
      await emit(page, "job", { kind: "patrol", text: lua[lang].ui_first_note });
      await emit(page, "prompt", { text: lua[lang].ui_first_note, key: "LB", pad: true });
      await check("job");
      ok(await page.evaluate(() => {
        const rect = q => document.querySelector(q).getBoundingClientRect();
        const center = r => (r.left + r.right) / 2;
        return [rect(".objective"), rect(".prompt")].every(r =>
          Math.abs(center(r) - center(rect(".keyline"))) < 1 && r.left >= rect(".me").right);
      }), "cel i podpowiedź na osi klawiszy, poza kartą gracza");
      await emit(page, "job", {});
      for (let i = 1; i <= 5; i++) await emit(page, "toast", { text: `{55FF55}${i}. ` + lua[lang].ui_wearing });
      await check("notes5short");
      await page.evaluate(() => { S.notes = []; });
      for (let i = 1; i <= 5; i++) await emit(page, "toast", { text: `{55FF55}${i}. ` + lua[lang].ui_first_rob });
      await check("notes5");
      if (w === 1280 && lang === "pl" && size === "115") {
        ok(await page.locator(".notes").evaluate(notes =>
          notes.getBoundingClientRect().bottom < document.querySelector(".prompt").getBoundingClientRect().top),
        "powiadomienia nad podpowiedzią bez aktywnego zadania");
        await emit(page, "job", sample.job);
        ok(await page.locator(".notes").evaluate(notes => {
          const r = notes.getBoundingClientRect();
          return notes.childElementCount < 5 && notes.lastElementChild.innerText.includes("5. ") &&
            [".objective", ".prompt", ".keyline"].every(q => r.bottom < document.querySelector(q).getBoundingClientRect().top);
        }), "długie powiadomienia kończą się nad celem, najnowsze zostaje");
        ok(await page.evaluate(() => {
          const seen = new Set();
          while (S.notes.length) {
            for (const el of document.querySelectorAll(".toast")) seen.add(el.dataset.k);
            const waiting = S.notes.filter(n => !n.until);
            if (waiting.length === S.notes.length) return false;
            S.notes = waiting;
            render();
          }
          return seen.size === 5;
        }), "po zwolnieniu miejsca wracają starsze powiadomienia");
        await emit(page, "job", {});
      }
      await page.evaluate(() => { S.notes = []; render(); });
      await check("after", 1);
      ok(!await page.locator(".goals.tight, .goals.away").count(), "po powiadomieniach wraca cały " + w);
      eq(page.errors, [], "błędy JS");
      await page.close();
    }
  },

  async "HUD: klawisze apteczki i kamizelki, zmiana w ustawieniach"() {
    const reload = async (page, lang = "pl") => {
      await page.reload();
      await emit(page, "catalog", { ...catalog, colours: catalog.colours.map(c => ({ 1: c[0], 2: c[1] })) });
      await emit(page, "texts", { lang, list: lua[lang] });
    };
    const page = await open(1280, 720, "pl");
    await fill(page, { job: {} });
    await emit(page, "kits", { list: { medkit: 2 } });
    await emit(page, "vests", { list: { light: 1 } });
    const hint = async sel => (await page.locator(`.keyline [data-k=${sel}]`).innerText()).replace(/\s+/g, " ").trim();
    eq(await hint("ui_key_medkit"), "J Apteczka ×2", "podpowiedź apteczki z liczbą");
    eq(await hint("ui_key_vest"), "K Kamizelka ×1", "podpowiedź kamizelki z liczbą");
    await emit(page, "kits", { list: {} });
    await emit(page, "vests", { list: {} });
    eq([await hint("ui_key_medkit"), await hint("ui_key_vest")], ["J Apteczka ×0", "K Kamizelka ×0"], "także zerowe");
    await emit(page, "vests", { list: { light: 1, heavy: 2 } });
    ok((await hint("ui_key_vest")).includes("×3"), "suma kamizelek");
    if (shots) await page.screenshot({ path: path.join(shots, "keys-hud.png"), animations: "disabled" });

    await menu(page, "main");
    await tab(page, "settings");
    const btn = arg => page.locator(`[data-act=bind][data-arg=${arg}]`), key = arg => page.locator(`[data-k=key-${arg}]`);
    eq([await key("medkit").innerText(), await key("vest").innerText()], ["J", "K"], "klawisze na liście");
    eq(await btn("vest").innerText(), lua.pl.ui_key_change, "przycisk zmiany");
    await calls(page);
    await page.click('[data-act=bind][data-arg=medkit]');
    eq(await btn("medkit").innerText(), lua.pl.ui_key_press, "czeka na klawisz");
    await page.keyboard.press("y");
    eq(await key("medkit").innerText(), "Y", "nowy klawisz apteczki");
    eq(await page.evaluate(() => JSON.parse(localStorage.getItem("cnr.keys"))), { medkit: "Y", vest: "K" }, "zapis");
    ok((await calls(page)).some(c => c[0] === "keys" && c[1] === "Y" && c[2] === "K"), "wybór idzie do klienta");

    await calls(page);
    await page.click('[data-act=bind][data-arg=vest]');
    eq(await btn("vest").innerText(), lua.pl.ui_key_press, "czeka na klawisz kamizelki");
    await page.keyboard.press("Escape");
    eq([await key("vest").innerText(), await page.locator("main[data-k=body-settings]").count()], ["K", 1], "Esc anuluje i zostaje w ustawieniach");
    eq(await calls(page), [], "anulowanie nic nie wysyła");
    await page.click('[data-act=bind][data-arg=vest]');
    await page.keyboard.press("Backspace");
    eq([await key("vest").innerText(), await page.locator("main[data-k=body-settings]").count()], ["K", 1], "Backspace anuluje i zostaje w ustawieniach");

    await page.click('[data-act=bind][data-arg=vest]');
    await page.keyboard.press("q");
    const bad = await page.locator("[data-k=keyerr]").innerText();
    ok(bad.includes(lua.pl.ui_key_bad.split("%s")[0]) && bad.includes("B, I, J, K, L, O, U, Y"), "komunikat z listą dozwolonych");
    eq(await btn("vest").innerText(), lua.pl.ui_key_press, "nadal czeka");
    await page.keyboard.press("u");
    eq(await key("vest").innerText(), "U", "po złym klawiszu dobry działa");

    await page.click('[data-act=bind][data-arg=medkit]');
    await page.keyboard.press("u");
    eq([await key("medkit").innerText(), await key("vest").innerText()], ["U", "Y"], "zamiana klawiszy");
    eq(await page.evaluate(() => JSON.parse(localStorage.getItem("cnr.keys"))), { medkit: "U", vest: "Y" }, "zapis po zamianie");

    await page.click('[data-act=bind][data-arg=reset]');
    eq([await key("medkit").innerText(), await key("vest").innerText()], ["J", "K"], "domyślne");
    eq(await page.evaluate(() => JSON.parse(localStorage.getItem("cnr.keys"))), { medkit: "J", vest: "K" }, "domyślne zapisane");

    await page.click('[data-act=bind][data-arg=medkit]');
    await page.keyboard.press("y");
    if (shots) await page.screenshot({ path: path.join(shots, "keys-settings.png"), animations: "disabled" });
    await menu(page);
    await emit(page, "kits", { list: { medkit: 1 } });
    await emit(page, "vests", { list: { light: 1 } });
    eq(await hint("ui_key_medkit"), "Y Apteczka ×1", "HUD po zmianie");

    await reload(page);
    ok((await calls(page)).some(c => c[0] === "keys" && c[1] === "Y" && c[2] === "K"), "po przeładowaniu wybór wysłany");
    await emit(page, "state", state());
    await emit(page, "kits", { list: { medkit: 1 } });
    await emit(page, "vests", { list: { light: 1 } });
    eq(await hint("ui_key_medkit"), "Y Apteczka ×1", "odczyt po przeładowaniu");

    await page.evaluate(() => localStorage.setItem("cnr.keys", JSON.stringify({ medkit: "Q", vest: "K" })));
    await reload(page);
    await emit(page, "state", state());
    await emit(page, "kits", { list: { medkit: 1 } });
    eq((await hint("ui_key_medkit")).split(" ")[0], "J", "zła nazwa z pamięci daje domyślny");
    await page.evaluate(() => localStorage.setItem("cnr.keys", JSON.stringify({ medkit: "Y", vest: "Y" })));
    await reload(page);
    await emit(page, "state", state());
    eq([(await hint("ui_key_medkit")).split(" ")[0], (await hint("ui_key_vest")).split(" ")[0]], ["J", "K"], "ten sam klawisz z pamięci daje domyślne");

    for (const lang of ["pl", "en"]) {
      const p = await open(1280, 720, lang);
      await fill(p, { job: {}, state: state() });
      await emit(p, "kits", { list: { medkit: 2 } });
      await emit(p, "vests", { list: { light: 1, heavy: 2 } });
      await p.evaluate(() => { setHud("size:115"); setHud("tasks:show"); render(); });
      ok(await p.locator(".keyline").evaluate(el => {
        const r = el.getBoundingClientRect(), rows = new Set([...el.children].map(e => e.offsetTop));
        return rows.size <= 2 && r.left >= 0 && r.right <= innerWidth && r.bottom <= innerHeight &&
          [...el.children].every(e => { const b = e.getBoundingClientRect(); return b.left >= -1 && b.right <= innerWidth + 1 && b.top >= r.top - 1 && b.bottom <= r.bottom + 1; }) &&
          document.documentElement.scrollWidth <= innerWidth;
      }), "pasek klawiszy mieści się przy 1280 i 115% " + lang);
      await noOverflow(p, "klawisze " + lang);
      eq(p.errors, [], "błędy JS " + lang);
      await p.close();
    }
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "czat: wiadomości od dołu i odstęp od karty gracza"() {
    for (const [w, h] of [[640, 480], [800, 600], [1280, 720], [1920, 1080], [3440, 1440]]) {
      const page = await open(w, h, "pl", "chat.html");
      const rows = () => page.locator("#log p").evaluateAll(ps => ps.map(p => {
        const { top, bottom } = p.getBoundingClientRect();
        return { top, bottom };
      }));
      const edge = await page.locator("#log").evaluate(el => el.getBoundingClientRect().bottom - parseFloat(getComputedStyle(el).paddingBottom));
      await emit(page, "line", { text: "Niko" });
      const [first] = await rows();
      ok(Math.abs(first.bottom - edge) < 1, "pierwsza wiadomość na dole");
      await emit(page, "line", { text: "Roman" });
      const [older, newer] = await rows();
      ok(older.top < first.top && older.bottom <= newer.top && Math.abs(newer.bottom - edge) < 1, "druga pod pierwszą");
      const hints = Array.from({ length: 5 }, (_, i) => ({ name: "/" + i, text: "test" }));
      await emit(page, "open", { text: "/", hints, max: 120 });
      eq(await rows(), [older, newer], "pole pisania nie przesuwa wiadomości");
      eq(await page.locator("#hints p:visible").count(), 5, "pięć podpowiedzi");
      ok((await page.locator("#hints").boundingBox()).y >= 0, "podpowiedzi mieszczą się na ekranie");
      const chat = await page.locator("#chat").boundingBox();
      const hud = await open(w, h);
      await fill(hud, { state: state({ stars: 3 }) });
      for (const size of [85, 100, 115]) {
        await hud.evaluate(size => { setHud("size:" + size); render(); }, size);
        const me = await hud.locator(".me").boundingBox();
        ok(chat.y + chat.height <= me.y, `czat nad kartą gracza ${w}x${h} ${size}%`);
      }
      await hud.close();
      await page.close();
    }
  },

  async "czat: wiersze, podpowiedzi, historia, wysyłka"() {
    const page = await open(1280, 720, "pl", "chat.html");
    const say = line => emit(page, "line", { text: line }), value = () => page.inputValue("#input");
    const hints = { 1: { name: "/rob", text: "(napad)" }, 2: { name: "/role", text: "civ|cop" }, 3: { name: "/ticket", text: "[ID]" } };
    const show = value => emit(page, "open", { text: value, hints, max: 120 });
    await say("{6FB2FF}Niko: {FFFFFF}" + XSS);
    eq(await text(page, "#log"), "Niko: " + XSS, "treść od gracza to tekst");
    eq(await page.locator("#log span").first().evaluate(e => getComputedStyle(e).color), "rgb(111, 178, 255)", "kolor roli");
    await emit(page, "line", { text: "{FFCA80}Boss: {FFFFFF}siema", kind: "admin", badge: "Admin" });
    eq(await page.locator("#log .admin i").textContent(), "Admin", "plakietka admina");
    eq(await page.locator("#log i").count(), 1, "zwykły wiersz bez plakietki");
    eq(await page.locator("#write").isVisible(), false, "pole schowane");
    await page.keyboard.press("Enter");
    eq(await calls(page), [], "zamknięty czat nie łapie klawiszy");
    await show("/");
    eq(await page.locator("#hints p").count(), 3, "wszystkie komendy");
    await page.keyboard.type("ro");
    eq(await page.locator("#hints b").allInnerTexts(), ["/rob", "/role"], "pasujące");
    await page.keyboard.press("Tab"); await page.keyboard.press("Tab");
    eq(await value(), "/role", "Tab idzie po kolei");
    await page.keyboard.type(" cop");
    eq(await text(page, "#hints"), "/role civ|cop", "po spacji zostaje jedna");
    await page.keyboard.press("Enter");
    eq(await calls(page), [["send", "/role cop"]], "wysłane");
    await emit(page, "close", {});
    await show("");
    eq(await page.locator("#hints").isVisible(), false, "zwykły tekst bez podpowiedzi");
    await page.keyboard.press("ArrowUp");
    eq(await value(), "/role cop", "historia");
    await page.keyboard.press("ArrowDown");
    eq(await value(), "", "powrót do pustego");
    await page.keyboard.press("Escape");
    eq(await calls(page), [["cancel"]], "Esc");
    for (let i = 0; i < 100; i++) await say("wiersz " + i);
    const seen = () => page.evaluate(() => { const b = log.getBoundingClientRect(), r = log.lastElementChild.getBoundingClientRect(); return r.bottom <= b.bottom + 1 && r.top >= b.top; });
    ok(await page.locator("#log p").count() === 80 && await seen(), "limit i najnowszy na dole");
    await page.keyboard.press("PageUp");
    await say("nowy");
    eq(await seen(), false, "czytania starych nic nie przewija");
    if (shots) await page.screenshot({ path: path.join(shots, "chat.png") });
    await emit(page, "close", {});
    ok(await seen(), "po zamknięciu znów najnowsze");
    await page.waitForTimeout(12800);
    eq(await page.locator("#log p:visible").count(), 0, "wiersze gasną same");
    await show("");
    ok(await page.locator("#log p:visible").count() === 80, "otwarty czat pokazuje je znowu");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "HUD: koniec odliczania między pełnymi sekundami"() {
    const page = await open();
    const counts = await page.evaluate(() => {
      const original = Date.now;
      let now = 10100;
      Date.now = () => now;
      try {
        updateClocks();
        window.__emit("open", { menu: "login" });
        window.__emit("lobby", { ms: 200 });
        window.__emit("dead", { text: "/respawn", ms: 200 });
        const visible = () => document.querySelectorAll(".lobby .event, .dead strong").length;
        const before = visible();
        now += 250;
        updateClocks();
        return [before, visible()];
      } finally {
        Date.now = original;
      }
    });
    eq(counts, [2, 0], "oba liczniki znikają w pierwszym odświeżeniu po terminie");
    await page.close();
  },

  async "HUD: gwiazdki, kasa, poziom, odliczania, nakładki"() {
    const page = await open();
    await fill(page, { job: {}, party: {} });
    eq(await page.locator("#app .stars, #app .money").count(), 0, "gwiazdki i kasę rysuje gra");
    ok((await text(page, ".me .cash")).includes("$1\u00a0280"), "gotówka przy sobie");
    ok((await text(page, ".me .saved")).includes("$24\u00a0350"), "pieniądze w banku");
    eq(await page.locator(".flee").count(), 0, "rada tylko z gwiazdkami");
    await emit(page, "state", state({ stars: 3, money: 24550, xp: 3250 }));
    eq(await text(page, ".delta"), "+$200", "zmiana kasy");
    ok((await text(page, ".me .self")).includes("3250 / 3600 XP"), "XP po zmianie");
    ok((await text(page, ".me .self.civ")).includes("Cywil"), "nazwa roli cywila");
    eq(await page.locator(".me .self").evaluate(el => getComputedStyle(el).color), "rgb(232, 234, 238)", "kolor cywila");
    eq(await page.locator(".flee").count(), 1, "rada pod gwiazdkami");
    await page.waitForTimeout(2700);
    eq(await page.locator(".delta").count(), 0, "zmiana znika");
    await emit(page, "state", state({ money: 25830, cash: 0 }));
    await emit(page, "state", state({ money: 24550, cash: 1280 }));
    eq(await page.locator(".delta").count(), 0, "samo przesunięcie z ręki do banku nie jest zyskiem");
    await emit(page, "timer", { key: "rob", ms: 1500 });
    ok((await text(page, ".strips")).includes("0:02"), "odliczanie");
    await page.waitForTimeout(8200);
    eq(await page.locator(".flee").count(), 0, "rada znika sama");
    eq(await page.locator(".self .xpline .bar, .todo").count(), 2, "XP z paskiem i zadanie zostają");
    ok((await text(page, ".me .self .bonus")).length > 0, "bonus dnia");
    ok((await text(page, ".me .self")).includes("poz. "), "rola i poziom zostają");
    ok((await text(page, ".me")).includes("$1\u00a0280"), "gotówka zostaje");
    await emit(page, "timer", { key: "rob", ms: 1500 });
    await page.waitForTimeout(1900);
    eq(await page.locator(".strip").count(), 0, "koniec odliczania");
    await emit(page, "prompt", { text: "Porozmawiaj: Bar", key: "E" });
    eq(await text(page, ".prompt kbd"), "E", "klawisz");
    await emit(page, "prompt", { key: "E" });
    eq(await page.locator(".prompt").count(), 0, "bez tekstu nie ma podpowiedzi");
    eq(await page.evaluate(() => getComputedStyle(document.querySelector(".me")).pointerEvents), "none", "HUD nie łapie myszy");
    eq(page.errors, [], "błędy JS");
    await page.close();
  },

  async "baza: przypisany klawisz i wybór stroju strzałkami"() {
    for (const lang of ["pl", "en"]) {
      const page = await open(1280, 720, lang);
      await fill(page);
      await emit(page, "catalog", { ...catalog, useKey: "F7" });
      await menu(page, "main");
      await tab(page, "profile");
      ok((await text(page, "main")).includes(lua[lang].ui_base_use.replace("%s", "F7")), "profil");
      await tab(page, "mycars");
      ok((await text(page, "main")).includes(lua[lang].ui_base_cars.replace("%s", "F7")), "moje auta");
      await emit(page, "state", state({ stars: 1 }));
      eq(await page.locator("main [data-k=base]").count(), 0, "pościg");
      await emit(page, "state", state());
      await menu(page, "base");
      await tab(page, "outfits");
      await calls(page);
      await page.keyboard.press("ArrowDown");
      await page.keyboard.press("Enter");
      eq(await calls(page), [], "Enter na liście tylko zaznacza");
      ok((await text(page, ".controls")).includes(lua[lang].ui_camera_keys), "stała instrukcja");
      eq(await page.evaluate(() => document.activeElement.dataset.act), "skin", "Enter przechodzi do przycisku");
      await page.keyboard.press("Enter");
      eq(await sends(page), [["cnr:skin", 2]], "założenie w bazie");
      await page.close();
    }
  },

  async "nitro: HUD i kupno w warsztacie"() {
    const page = await open();
    await fill(page, { job: {} });
    await emit(page, "nitro", { shots: 3, max: catalog.nitro.shots, key: catalog.nitro.key.name });
    const strip = (await text(page, ".strip[data-k=nitro]")).toLowerCase();
    ok(strip.includes("nitro") && strip.includes("x") && strip.includes("3/5"), "HUD nitro z klawiszem i strzałami");
    await emit(page, "nitro", {});
    eq(await page.locator(".strip[data-k=nitro]").count(), 0, "bez nitro pasek znika");
    await menu(page, "garage");
    await page.locator("main [data-k=nitro]").click();
    eq((await calls(page)).pop(), ["nitro"], "kupno nitro z warsztatu");
    eq(await page.locator("main [data-k=nitro]").getAttribute("aria-disabled"), null, "stać na nitro");
    await emit(page, "nitro", { shots: catalog.nitro.shots, max: catalog.nitro.shots, key: catalog.nitro.key.name });
    eq(await page.locator("main [data-k=nitro]").getAttribute("aria-disabled"), "true", "pełne nitro");
    await emit(page, "nitro", { shots: 1, max: catalog.nitro.shots, key: catalog.nitro.key.name });
    await emit(page, "state", state({ money: 0 }));
    eq(await page.locator("main [data-k=nitro]").getAttribute("aria-disabled"), "true", "brak kasy");
    await noMissing(page, "nitro");
    await noOverflow(page, "nitro");
    eq(page.errors, [], "błędy strony");
    await page.close();
  },
};

// każda rozdzielczość i język osobno, żeby dało się je puścić równolegle
for (const [w, h, suffix] of [[1280, 720, ""], [3440, 1440, "-wide"], [3840, 2160, "-4k"]]) {
  for (const lang of ["pl", "en"]) {
    tests[`układ ${w}x${h} ${lang} oraz zrzuty`] = async () => {
      const page = await open(w, h, lang);
      const pic = name => lang === "en" ? shoot(page, name + suffix) : null;
      await fill(page, { job: { kind: "truck", text: lua[lang].ui_job_truck } });
      await emit(page, "state", state({ money: 1284350, cash: 6400, stars: 3 }));
      await emit(page, "timer", { key: "rob", ms: 42000 });
      await emit(page, "timer", { key: "ticket", ms: 12000 });
      await emit(page, "rob", { cash: 2450 });
      await emit(page, "prompt", { text: lua[lang].ui_talk.replace("%s", lua[lang].place_bar), key: "E" });
      for (const bg of Object.values(BG)) {
        await page.evaluate(css => { document.documentElement.style.background = css; }, bg);
        ok(await page.evaluate(() => [".mates", ".objective", ".me"].every(sel =>
          getComputedStyle(document.querySelector(sel)).textShadow.split("rgb").length > 3)), "obrys napisów " + w);
        await noOverflow(page, "HUD " + w);
      }
      await pic("hud");
      await emit(page, "levelup", { level: 9, reward: 900, new: [{ key: "cavalcade", kind: "car" }, { key: "shotgun", kind: "weapon" }, { key: "M_Y_SWAT", kind: "skin" }] });
      await emit(page, "invite", { id: 4, name: "Brucie", ms: 60000 });
      await noOverflow(page, "baner " + w);
      await pic("hud-levelup");
      await emit(page, "dead", { text: lua[lang].med_wait.replace("%s", "Roman"), ms: 29000 });
      await pic("hud-dead");
      await emit(page, "dead", { text: lua[lang].med_down });
      eq(await page.locator(".dead p").count(), 0, "tytuł się nie powtarza");
      await emit(page, "prompt", { text: lua[lang].ui_talk.replace("%s", lua[lang].place_food) + " · " + lua[lang].ui_rob_hint, key: "E" });
      eq(await page.locator(".prompt").evaluate(e => e.offsetHeight < 2.4 * parseFloat(getComputedStyle(e).fontSize)), true, "podpowiedź w jednej linii");
      await noOverflow(page, "długa podpowiedź " + w);
      await emit(page, "dead", {});
      await emit(page, "invite", {});
      for (const name of MENUS) {
        await menu(page, name);
        const tabs = await page.locator("nav [data-act=tab]").evaluateAll(els => els.map(e => e.dataset.arg));
        for (const t of tabs.length ? tabs : [null]) {
          if (t) await tab(page, t);
          await noOverflow(page, `${w} ${lang} ${name}/${t}`);
          if (t === "cars") {
            ok(await page.locator(".pick").evaluate(el => {
              const rows = el.clientHeight / el.firstElementChild.getBoundingClientRect().height;
              return rows >= 3 && Math.abs(rows - Math.round(rows)) < .02;
            }), "pełne wiersze aut " + w);
          }
          // wszystkie zakładki raz; powtórki (food/shop/bar...) i 4K tylko dla przeglądu
          if (!["shop", "bar", "club"].includes(name) && (!suffix || ["main", "dealer"].includes(name))) await pic(`${name}-${t || "one"}`);
        }
        if (name === "base" && lang === "pl") {
          ok(await page.locator("nav").evaluate(nav => nav.firstChild.offsetTop === nav.lastChild.offsetTop),
            "wszystkie zakładki w jednym wierszu " + w);
        }
        await menu(page);
      }
      const fresh = await open(w, h, lang); // przed zalogowaniem: bez HUD
      await menu(fresh, "login");
      await emit(fresh, "account", { name: "Niko", exists: true });
      await noOverflow(fresh, "login " + w);
      if (lang === "en") await shoot(fresh, "login" + suffix);
      await emit(fresh, "account", { name: "Niko", exists: false });
      if (lang === "en") await shoot(fresh, "register" + suffix);
      eq(fresh.errors, [], "błędy JS logowania");
      await fresh.close();
      eq(page.errors, [], "błędy JS " + w);
      await page.close();
    };
  }
}

(async () => {
  if (shots) mkdirSync(shots, { recursive: true });
  browser = await chromium.launch({ executablePath: process.env.CNR_CHROMIUM });
  let failed = 0;
  for (const [name, fn] of Object.entries(tests)) {
    const before = checks;
    try {
      await fn();
      console.log(`ok   ${name} (${checks - before})`);
    } catch (e) {
      failed++;
      console.log(`FAIL ${name}: ${e.message}`);
      for (const context of browser.contexts()) await context.close().catch(() => {});
    }
  }
  await browser.close();
  process.exit(failed ? 1 : 0);
})();
