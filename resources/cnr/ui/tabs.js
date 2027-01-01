"use strict";
// Treść zakładek menu i logowania: VIEWS[zakładka]() zwraca elementy.

const st = () => S.state || {};
const roleName = role => t("role_" + (role || "none"));
const needClean = () => st().stars > 0 ? t("ui_need_clean") : null;
function xpInfo(level = st().level, xp = st().xp, from = st().levelXp, to = st().nextXp) {
  const max = level >= num(S.catalog.maxLevel);
  return { max, ratio: max ? 1 : (xp - from) / (to - from), left: Math.max(0, to - xp) };
}
// poziom od mundurów: u cywila poziom konta, w służbie poziom służby
const skinLevel = () => num(st().rank || st().level);

function carName(car) {
  return [t("item_" + car.key), car.episode && h("span.episode", null, car.episode)];
}

function starterChoice() {
  const { owned, free } = carInfo();
  const keys = list(S.catalog.starterCars).filter(key => !owned.some(car => car.key === key));
  if (!S.cars || S.cars.starter || !keys.length || st().role !== "civ") return null;
  return h("div.starter", { "data-k": "starter" },
    h("div.line", null, t("ui_starter"), h("small", null, t("ui_starter_note"))),
    h("div.acts", null, keys.map(key =>
      button(t("item_" + key), "starter", key, { desc: t("ui_starter_note"), reason: free ? null : t("ui_need_slot") }))));
}

function carInfo() {
  const owned = list(obj(S.cars).list);
  const base = obj(S.catalog.slots);
  const slots = num(obj(S.cars).slots) || num(base.base) + (base.every ? Math.floor(num(st().level) / base.every) : 0);
  return { owned, slots, free: Math.max(0, slots - owned.length), has: key => owned.some(c => c.key === key) };
}

// czemu nie można czegoś kupić (null = można)
function buyReason(thing, level = num(st().level), need = "ui_need_level") {
  const s = st();
  if (level < thing.level) return t(need, thing.level);
  if (num(s.money) < thing.price) return t("ui_need_money", money(thing.price - num(s.money)));
  return null;
}

// cel panelu testowego: wybrany gracz, a gdy wyszedł, Ty
function testWho() {
  const d = obj(S.test), players = list(d.players);
  return players.find(p => p.id === S.who) || players.find(p => p.id === d.me) || { id: d.me };
}

const skinUnlocks = role => list(obj(S.catalog.skins)[role]).map(skin => ({ level: skin.level, name: t("skin_" + skin.model) }));

function rankBlock(s) {
  const x = xpInfo(s.rank, s.rankXp, s.rankLevelXp, s.rankNextXp);
  const all = [...skinUnlocks(s.role), ...list(obj(S.catalog.serviceCars)[s.role]).map(car => ({ level: car.level, name: t("service_" + car.model) }))];
  const next = Math.min(...all.filter(e => e.level > s.rank).map(e => e.level));
  return [levelBlock(t("ui_rank"), s.rank, s.rankXp, x, "service"),
    Number.isFinite(next) && [head(t("ui_rank_next")), unlockList(all.filter(e => e.level === next), s.rank, "rank")]];
}

function levelBlock(title, level, xp, x, k) {
  return h("div.rank", { "data-k": k },
    h("div", null, h("h2", null, title), h("strong.big", null, t("ui_level", level))),
    h("div.progress", null,
      h("div.line", null, h("b", null, xp + " XP"), h("small", null, x.max ? t("ui_max_level") : t("ui_next_xp", x.left))), bar(x.ratio)));
}

// wszystko, co odblokowuje poziom: [{level, name}]
function unlocks() {
  const c = S.catalog, role = st().role || "civ", out = [];
  for (const items of [c.cars, c.weapons, c.goods]) {
    for (const thing of list(items)) out.push({ level: thing.level, name: t("item_" + thing.key) });
  }
  if (role === "civ") out.push(...skinUnlocks(role));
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

function purchaseLock(level) {
  const s = st();
  if (!s.level || s.level >= level) return null;
  // Jak w CnR.xpFor, krok wynika z progów bieżącego poziomu.
  const step = (s.nextXp - s.levelXp) / (2 * s.level);
  return [lock(level), h("small", null, t("ui_missing_xp", step * level * (level - 1) - s.xp))];
}

function xpHint(items) {
  return items.some(item => item.level > st().level) && note(t("ui_xp_hint"), "xp");
}

function shelf(things, kind, blocked) {
  return h("ul.items", { "data-k": kind }, things.map(thing => {
    const pack = kind === "weapon" && obj(S.ammo)[thing.key];
    if (pack) thing = { ...thing, price: S.menu === "market" ? pack.market : pack.price };
    const reason = blocked || (pack && pack.reason && t(pack.reason)) || buyReason(thing);
    const name = t("item_" + thing.key);
    return item(thing.key, kind, thing.key, pack && !pack.reason ? t("ui_ammo_pack", name, pack.count) : name,
      [kind === "weapon" ? purchaseLock(thing.level) : num(st().level) < thing.level && lock(thing.level), h("b", null, pack && pack.reason ? t(pack.reason) : money(thing.price))],
      { reason, desc: t("ui_hint_" + kind) });
  }));
}

const unfinished = task => num(task.progress) < num(task.goal);
const rewardText = reward => `${money(reward.money)} · ${num(reward.xp)} XP`;

function remainingReward(tasks, bonus) {
  const open = list(tasks).filter(unfinished);
  if (!open.length) return null;
  let cash = bonus.done ? 0 : num(bonus.money), xp = bonus.done ? 0 : num(bonus.xp);
  for (const task of open) {
    cash += num(task.money);
    xp += num(task.xp);
  }
  return rewardText({ money: cash, xp });
}

// wiersz wyzwania albo osiągnięcia z paskiem postępu
const taskRow = (task, label) => h("li.task", { "data-k": task.key, class: task.progress >= task.goal ? "done" : "" },
  h("div.line", null, h("span", null, label), h("b", null, t("ui_progress", task.progress, task.goal))),
  h("div.line", null, bar(task.progress / task.goal), h("small", null, rewardText(task))));

function gearItem() {
  return item("gear", "gear", "", t("ui_gear"), null, { desc: t("ui_gear_note") });
}

function serviceBlock() {
  const role = st().role;
  const reason = !role ? t("ui_need_role") : role === "civ" && !["taxi", "taxidrop"].includes(obj(S.job).kind) ? t("ui_service_note") : null;
  return h("ul.items", { "data-k": "service" },
    role === "cop" && (S.menu === "police" || S.menu === "base") && gearItem(),
    list(obj(S.catalog.serviceCars)[role === "civ" ? "taxi" : role]).map(car => {
      const locked = role !== "civ" && num(st().rank) < car.level;
      return item("s:" + car.model, "service", car.model, t("service_" + car.model), locked && lock(car.level),
        { reason: reason || (locked ? t("ui_need_rank", car.level) : null), desc: t("ui_service_note") });
    }));
}

// Podpowiedź wynika z tego samego postępu, który serwer wysyła do Wyzwań.
function firstStep() {
  const tasks = list(S.daily?.first?.tasks);
  const needs = key => tasks.some(task => task.key === key && unfinished(task));
  const job = filled(S.job);
  if (st().role !== "civ") return {};
  if (!job && (needs("truck") || needs("car"))) return {
    text: t("ui_job_truck"), action: button(t("ui_first_start"), "trucker", "", { reason: needClean() }),
  };
  if (["truck", "truckload"].includes(job?.kind)) return {
    text: t(job.kind === "truck" ? "ui_first_drive" : "ui_first_load"), action: button(t("place_trucker"), "trucker", ""),
  };
  if (!job && needs("rob")) return { text: t("ui_first_rob"), action: button(t("ui_guide"), "guide", "") };
  return {};
}

// Napad także z menu miejsca: pad nie ma jak wpisać /rob.
const robButton = () => st().role === "civ" && S.tab !== "cars" && list(S.catalog.robKinds).includes(S.menu) // przy autach zabiera miejsce liście
  && button(t("ui_rob_here"), "rob", "", { cls: "danger" });

// Zadania na HUD: pierwsze kroki, a po nich wyzwania dnia. null = nie ma czego pokazać.
function hudTasks() {
  const d = obj(S.daily), role = st().role;
  if (hudPrefs.detail === "minimal" || S.race || S.drift || S.driftEnd || S.dead || filled(S.rob)) return null; // sam zegar nie chowa: pasek zdarzenia trwa kilka minut
  const starter = list(d.first?.tasks), daily = list(d.tasks);
  // Na służbie najpierw pokaż zadanie dla aktualnej roli.
  const duty = role !== "civ" && daily.find(task => task.key === JOBS[role] && unfinished(task));
  const first = !duty && starter.some(unfinished);
  const tasks = first ? starter : daily;
  const now = duty || tasks.find(unfinished);
  if (!now) return null;
  const step = first ? firstStep() : {};
  const work = !first && !filled(S.job) && [JOBS[role], SERVICE_JOBS[role], role === "civ" && "export"].includes(now.key);
  return { tasks, now, reward: obj(first ? d.first : d.all), title: t(first ? "ui_first" : "ui_tab_daily"),
    note: t(first ? "ui_first_all" : "ui_set_bonus"), hint: step.text, tab: step.action ? "daily" : work && "work" };
}

function hudSettings(key) {
  return h("div.setting", { "data-k": key }, head(t("ui_hud_" + key)), h("div.seg", { "data-k": "hud-" + key },
    HUD_OPTIONS[key].map(v => button(key === "size" ? v + "%" : t("ui_hud_" + v), "hud", key + ":" + v,
      { pressed: hudPrefs[key] === v }))));
}

// warsztat: S.paint = wybór (-1 = bez zmian), look z gry = to, co auto ma teraz
const paintNow = i => S.paint[i] >= 0 ? S.paint[i] : num(list(obj(S.workshop).look)[i]);
function setPaint(i, value) {
  S.paint[i] = value === num(list(obj(S.workshop).look)[i]) ? -1 : value;
  call("workshop", "look", ...S.paint);
}

const VIEWS = {
  workshop() {
    const d = filled(S.workshop), cfg = obj(S.catalog.workshop), hiding = obj(cfg.stars), s = st();
    const nitro = obj(S.catalog.nitro);
    const repair = shelf(list(S.catalog.goods).filter(g => obj(g.places)[S.menu]), "goods");
    if (!d) return [note(t("ui_workshop_none"), "none"), repair];
    const [c1, c2, gloss, livery, extras] = S.paint, painted = c1 >= 0 || c2 >= 0;
    const price = (painted && cfg.paint) + (gloss >= 0 && cfg.gloss) + (livery >= 0 && cfg.livery) + (extras >= 0 && cfg.extras);
    const full = price + num(s.stars) * hiding.price, own = d.car !== "-";
    const poor = sum => num(s.money) < sum ? t("ui_need_money", money(sum - num(s.money))) : null;
    const reason = price ? poor(price) : t("ui_workshop_pick");
    const hide = s.stars > hiding.max ? t("ui_workshop_hot", hiding.max) : painted ? poor(full) : t("ui_workshop_pick");
    return [
      head(t(own ? "item_" + d.car : "ui_workshop_other"), money(s.money)),
      repair,
      !own && note(t("ui_workshop_unsaved"), "unsaved"),
      h("div.seg", { "data-k": "part" }, [0, 1, 2].map(i => button(t("ui_paint_" + i), "part", i, { pressed: S.part === i }))),
      h("div.swatches", { "data-k": "paints" }, list(S.catalog.colours).map(([n]) => h("button.swatch", {
        type: "button", "data-act": "paint", "data-arg": n, "data-k": "p" + n, "aria-pressed": String(n === paintNow(S.part)),
        "aria-label": `${t("ui_workshop_paint")} ${n}`, style: `--c:${colourHex(n)}`,
      }))),
      num(d.liveries) > 0 && [h("small", { "data-k": "livery" }, t("ui_livery")),
        h("div.seg", { "data-k": "liveries" }, Array.from({ length: num(d.liveries) }, (_, i) =>
          button(i + 1, "livery", i, { pressed: paintNow(3) === i })))],
      list(d.extras).length > 0 && [h("small", { "data-k": "extra" }, t("ui_extras")),
        h("div.seg", { "data-k": "extras" }, list(d.extras).map(i =>
          button(i, "extra", i, { pressed: (paintNow(4) >> i - 1 & 1) === 1 })))],
      button(`${t("ui_workshop_buy")} · ${money(price)}`, "workshop", 0, { reason, cls: "wide", k: "order" }),
      num(s.stars) > 0 && s.role === "civ" && [
        button(`${t("ui_workshop_hide")} · ${money(full)}`, "workshop", 1, { reason: hide, cls: "wide", k: "hide" }),
        note(hide || t("ui_workshop_hide_note", Math.round(hiding.cooldown / 60000)), "hide-note")],
      nitro.price && [
        button(`${t("ui_nitro_buy")} · ${money(nitro.price)}`, "nitro", "",
          { reason: poor(nitro.price) || (S.nitro && num(S.nitro.shots) >= num(nitro.shots) ? t("ui_nitro_full") : null), cls: "wide", k: "nitro" }),
        note(t("ui_nitro_note", String(obj(nitro.key).name || "X")), "nitro-note")],
    ];
  },

  profile() {
    const s = st(), x = xpInfo(), all = unlocks(), step = firstStep(), job = filled(S.job);
    const next = Math.min(...all.filter(e => e.level > s.level).map(e => e.level));
    const action = job ? "work" : step.text ? "daily" : s.role === "cop" ? "wanted" : "work";
    const location = !s.stars && S.catalog.useKey && S.texts.ui_base_use && t("ui_base_use", S.catalog.useKey).trim();
    const hint = step.text || job?.text || (JOBS[s.role] ? t("ui_job_" + JOBS[s.role]) : t("ui_need_role"));
    return [
      levelBlock(roleName(s.role), s.level, s.xp, x, "level"),
      s.rank && rankBlock(s),
      h("div.mission", { "data-k": "mission" },
        h("h2", null, glyph(job ? "pin" : "daily"), t(job ? "ui_job_now" : "ui_next_action")),
        h("p", null, rich(hint)),
        step.action || button([t("ui_tab_" + action), glyph("arrow")], "tab", action)),
      h("div.line.disclosure", null, h("h2", null, t(S.expanded ? "ui_all_unlocks" : "ui_next_unlocks")),
        button(t(S.expanded ? "ui_next_unlocks" : "ui_all_unlocks"), "unlocks", "", { pressed: !!S.expanded })),
      S.expanded || !Number.isFinite(next) ? unlockList(all, s.level, "all") : unlockList(all.filter(e => e.level === next), s.level, "next"),
      location && h("p.location", { "data-k": "base" }, glyph("pin"), location),
    ];
  },

  gear() {
    const d = S.inventory, cop = st().role === "cop", rank = num(st().rank);
    if (!d) return [note(t("ui_loading"), "loading")];
    const armour = num(d.armour), weapons = list(d.weapons);
    const spare = list(S.catalog.goods).filter(g => g.armour && num(obj(S.vests)[g.key]) > 0);
    const kits = list(S.catalog.goods).filter(g => g.kit && num(obj(S.kits)[g.key]) > 0);
    const medkits = list(S.catalog.goods).filter(g => g.medkit && num(obj(S.kits)[g.key]) > 0);
    const locked = level => rank < level;
    const arms = list(obj(S.catalog.police).arms), vests = list(obj(S.catalog.police).vests);
    return [
      h("div.line", { "data-k": "armour" }, h("span", null, t("ui_armour")), h("b", null, `${armour}%`)),
      bar(armour / 100),
      head(t("ui_vests"), `${spare.reduce((sum, v) => sum + num(obj(S.vests)[v.key]), 0)} / ${num(S.catalog.vestLimit)}`),
      !spare.length && note(t("ui_vest_none"), "novests"),
      spare.length > 0 && h("ul.items", { "data-k": "vests" }, spare.map(v => item("vest-" + v.key, "vest", v.key, t("item_" + v.key),
        h("b", null, `×${num(obj(S.vests)[v.key])}`), { reason: armour >= v.armour ? t("ui_vest_worn") : null, desc: t("ui_vest_hint", keyPrefs.vest) }))),
      head(t("ui_kits"), `${kits.reduce((sum, k) => sum + num(obj(S.kits)[k.key]), 0)} / ${num(S.catalog.kitLimit)}`),
      !kits.length && note(t("ui_kit_none"), "nokits"),
      kits.length > 0 && h("ul.items", { "data-k": "kits" }, kits.map(k => item("kit-" + k.key, "kit", k.key, t("item_" + k.key),
        h("b", null, `×${num(obj(S.kits)[k.key])} · ${t("ui_use")}`), { desc: t("ui_kit_hint") }))),
      head(t("ui_medkits"), `${medkits.reduce((sum, m) => sum + num(obj(S.kits)[m.key]), 0)} / ${num(S.catalog.medkitLimit)}`),
      !medkits.length && note(t("ui_medkit_none"), "nomedkits"),
      medkits.length > 0 && h("ul.items", { "data-k": "medkits" }, medkits.map(m => item("medkit-" + m.key, "medkit", m.key, t("item_" + m.key),
        h("b", null, `×${num(obj(S.kits)[m.key])} · ${t("ui_use")}`), { desc: t("ui_medkit_hint", keyPrefs.medkit) }))),
      !weapons.length && note(t("ui_no_weapons"), "none"),
      weapons.length > 0 && h("ul.items", { "data-k": "weapons" }, weapons.map(w => {
        const icon = weaponIcon(w.key);
        return item(w.key, "hold", w.key, [icon, icon && " ", t("item_" + w.key)],
          [w.held && h("em.own", null, t("ui_weapon_held")), w.key !== "bat" && w.key !== "knife" && h("b", null, num(w.ammo))],
          { pressed: !!w.held, desc: t("ui_hint_hold") });
      })),
      cop && [
        head(t("ui_police_arms")),
        h("ul.items", { "data-k": "arms" }, [
          ...arms.map(a => item("arm:" + a.key, "none", "", t("item_" + a.key),
            locked(a.rank) ? lock(a.rank) : null, { off: locked(a.rank), desc: locked(a.rank) ? t("ui_need_rank", a.rank) : null })),
          ...vests.map(v => item("vest:" + v.armour, "none", "", `${t("ui_armour")} ${v.armour}`,
            locked(v.rank) ? lock(v.rank) : null, { off: locked(v.rank), desc: locked(v.rank) ? t("ui_need_rank", v.rank) : null })),
        ]),
        (S.menu === "police" || S.menu === "base") && h("ul.items", { "data-k": "gear" }, gearItem()),
      ],
    ];
  },

  daily() {
    const d = S.daily;
    if (!d) return [note(t("ui_loading"))];
    const day = obj(d.day), all = obj(d.all), first = filled(d.first);
    const step = firstStep(), remaining = remainingReward(d.tasks, all);
    return [
      first && [
        head(t("ui_first")), note(step.text || S.job?.text || t("ui_first_note"), "first"),
        step.action,
        h("ul.tasks", { "data-k": "firsttasks" }, list(first.tasks).map(task => taskRow(task, t("daily_" + task.key, task.goal)))),
        h("div.line", { "data-k": "firstall" }, h("span", null, t("ui_first_all")), h("b", null, rewardText(first))),
        head(t("ui_today")),
      ],
      h("div.hero", null,
        h("strong.big", null, `x${dec(num(day.bonus))}`),
        h("span", null, h("small", null, t("ui_bonus_today")), t("day_" + day.key))),
      h("ul.tasks", null, list(d.tasks).map(task => taskRow(task, t("daily_" + task.key, task.goal)))),
      h("div.task.set", { class: all.done ? "done" : "" },
        h("div.line", null, h("span", null, t("ui_set_bonus")), h("b", null, all.done ? t("ui_set_done") : rewardText(all))),
        h("small", null, t("ui_streak", num(d.streak)))),
      remaining && h("div.line", { "data-k": "remaining" }, h("span", null, t("ui_remaining_daily")), h("b", null, remaining)),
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
    const ev = S.events, rec = filled(obj(ev).record), rz = S.redzones, left = (ends, unit) => Math.ceil(Math.max(0, ends - Date.now()) / unit);
    return [
      head(t("ui_fun_events")),
      h("p.lead", { "data-k": "now" }, !ev ? t("ui_loading") : rich(ev.kind
        ? t("events_now", t("activity_" + ev.kind), left(S.eventsEnds, 60000))
        : t("events_next", Math.max(1, left(S.eventsEnds, 60000))))),
      ev && note(t("ui_fun_hour", num(ev.hour), num(ev.bonus)), "hour"),
      head(t("ui_fun_start")),
      h("ul.items.two", { "data-k": "fun" },
        S.timers.race ? item("race", "fun", "cnr:race:quit", t("ui_fun_race_quit"), null)
          : item("race", "fun", "cnr:race", t("ui_fun_race"), null, { reason: civ, desc: t("ui_fun_race_note") }),
        !S.timers.waves && item("waves", "fun", "cnr:waves", t("ui_fun_waves"), null, { reason: start, desc: t("ui_fun_waves_note") }),
        item("mission", "fun", "cnr:mission", t("ui_fun_mission"), null, { desc: t("ui_fun_mission_note") }),
        item("jump", "fun", "cnr:jump", t("ui_fun_jump"), null, { desc: t("ui_fun_jump_note") }),
        item("bike", "fun", "cnr:bike", t("ui_fun_bike"), null, { desc: t("ui_fun_bike_note") })),
      head(t("ui_fun_find")),
      h("ul.items.two", { "data-k": "find" },
        item("hill", "fun", "cnr:hill", t("ui_fun_hill"), null),
        item("stash", "fun", "cnr:stash", t("ui_fun_stash"), null, { desc: t("ui_fun_stash_note") }),
        item("meet", "fun", "cnr:meet", t("ui_fun_meet"), null, { desc: t("ui_fun_meet_note") }),
        item("club", "fun", "cnr:club", t("ui_fun_club"), null, { desc: t("ui_fun_club_note") }),
        item("case", "fun", "cnr:case", t("ui_fun_case"), null),
        item("market", "fun", "cnr:blackmarket", t("ui_fun_market"), null),
        item("manhunt", "fun", "cnr:manhunt", t("ui_fun_manhunt"), null, { desc: t("ui_fun_manhunt_note") })),
      rec && note(rec.name ? t("ui_fun_record", rec.name, rec.time) : t("ui_fun_record_none"), "record"),
      ev?.drift && [
        head(t("ui_fun_drift")),
        note(t("ui_fun_drift_note"), "drift"),
        h("div.line", { "data-k": "drift-me" }, h("span", null, t("ui_fun_drift_mine")), h("b", null, points(ev.drift.best))),
        list(ev.drift.top).length ? list(ev.drift.top).map((r, i) => h("div.line", { "data-k": "drift" + i },
          h("bdi", null, `${i + 1}. ${r.name}`), h("b", null, points(r.score)))) : note(t("ui_fun_drift_empty"), "drift-none"),
      ],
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

  // NIESPRAWDZONE w grze: tablica dyspozytora.
  trucker() {
    const d = obj(S.trucker), r = d.run, s = d.stats, rows = list(d.orders);
    const back = r?.kind === "truckback";
    return [
      s && note(t("truck_stats", s.runs, distance(s.metres), money(s.earned), money(s.best)), "stats"),
      r && [head(t(r.van ? "truck_van" : "truck_big") + " · " + t("cargo_" + r.cargo), back ? money(d.back) : money(r.pay)),
        note(t("truck_active", r.health, distance(r.metres), r.count, r.extra), "state"),
        h("p.lead", null, t("job_short_" + r.kind), r.left && " · " + clock(r.left * 1000))],
      !r && note(t("truck_tip"), "tip"),
      rows.length > 0 && [head(t(d.ready ? "truck_choose" : back ? "job_short_truck" : "truck_here"), t("truck_pay")),
        h("ul.items.dispatch", { "data-k": "orders" }, rows.flatMap(o => {
          const car = d.fleet?.[o.key], opts = { reason: st().level < o.level ? t("ui_need_level", o.level) : null, off: !d.ready };
          return [item("order" + o.id, r?.own ? "ownTruck" : "loadTruck", o.id,
          [h("b", null, o.model ? t("co_title") + " · " + o.model : t(o.van ? "truck_van" : "truck_big"), " · ", t("cargo_" + o.cargo), " · ", distance(o.metres)),
            h("small", null, t("depot_" + o.from), " → ", t("depot_" + o.to)),
            h("small", null, t("truck_row", o.level, t("risk_" + o.cargo, o.limit && clock(o.limit * 1000)), clock(o.left * 1000)))],
          h("b", null, t(r?.own ? "truck_own" : "truck_rent"), " ", money(r?.own ? o.ownPay : o.pay)), opts),
          !r && car && item("own" + o.id, "ownTruck", o.id,
            t("truck_own") + " · " + t("item_" + o.key) + (!car.owned ? " · " + t("truck_missing") : ""),
            money(o.ownPay), { ...opts, off: !d.ready || !car.owned || car.wreck })];
        }))],
      (!r || r.kind === "trucklost") && d.fleet && [head(t("ui_trucks")),
        h("ul.items", { "data-k": "fleet" }, Object.entries(d.fleet).map(([key, car]) =>
          (!car.owned || car.wreck) && item(key, car.wreck ? "recoverTruck" : "buyTruck", key,
            t(car.wreck ? "truck_recover" : "ui_buy") + " · " + t("item_" + key) + " · " + t("ui_level_short", car.level),
            money(car.wreck ? car.recovery : car.price), { off: !d.desk })))],
      r && h("ul.items", { "data-k": "end" },
        back && item("back", "truckBack", "", t("truck_back", money(d.back))),
        item("quit", "quit", "", t(back ? "truck_finish" : "ui_job_quit"))),
      d.company && h("section", { "data-k": "company" }, companyPanel(d.company)),
    ];
  },

  work() {
    const s = st(), kind = JOBS[s.role], job = filled(S.job);
    if (!kind) return [note(t("ui_need_role"))];
    return [
      head(t("ui_job_now")),
      h("p.lead", null, job ? rich(job.text) : t("ui_job_" + kind)),
      h("ul.items", { "data-k": "job" },
        s.role === "civ" && (!job || job.kind?.startsWith("truck")) && item("trucker", "trucker", "", t("ui_first_start"), null),
        job ? item("job", "quit", "", t("ui_job_quit"), null)
        : [s.role !== "civ" && kind, SERVICE_JOBS[s.role]].filter(Boolean).map(k => item(k === kind ? "job" : k, "job", k,
          t(k === kind ? "ui_job_start" : "ui_job_" + k), null, { reason: needClean() })),
        s.role === "civ" && !job && item("smuggle", "smuggle", "", t("ui_smuggle"), null, { reason: needClean() })),
      (s.role !== "civ" || ["taxi", "taxidrop"].includes(job?.kind)) && [head(t("ui_tab_service")), serviceBlock()],
      s.role === "civ" && [
        head(t("ui_export")),
        filled(S.export)
          ? [h("p.lead", null, t("ui_export_wanted", S.export.model)), note(t("ui_reward", money(S.export.reward)), "reward")]
          : note(t("ui_export_none"), "noexport"),
      ],
    ];
  },

  service: () => [serviceBlock()],

  // Auta są pierwsze na liście, więc strzałka w dół i Enter od razu przywołują wybrane.
  mycars() {
    const s = st(), { owned, slots, free } = carInfo(), civ = s.role === "civ";
    const sellable = owned.filter(car => car.key !== S.cars?.starter);
    const canSell = S.menu === "dealer" || S.menu === "base";
    const reason = civ ? null : t("ui_need_civ"), out = S.activeCar && owned.some(car => car.key === S.activeCar);
    const model = car => list(S.catalog.cars).find(c => c.key === car.key);
    return [
      head(t("ui_tab_mycars"), t("ui_slots", free, slots)),
      !civ && note(reason, "civ"),
      !owned.length && (starterChoice() || note(t("ui_no_cars"), "none")),
      owned.length > 0 && h("ul.items.fleet", { "data-k": "fleet" }, owned.flatMap(car => {
        const active = S.activeCar === car.key, group = model(car)?.group;
        const state = car.health === undefined ? 100 : Math.max(0, Math.min(100, Math.round(num(car.health))));
        const row = item(car.key, "callcar", car.key, [h("i.dot", { style: "background:" + colourHex(car.colour) }), carName(model(car) || car)],
          [group && h("small", null, t("ui_" + group)), h("small", { "data-k": "state-" + car.key }, t("ui_car_state", state)),
            h("span.status", null, t(active ? "ui_out" : "ui_parked"))],
          { reason, desc: t(active ? "ui_recall" : "ui_call"), cls: active ? "outside" : "" });
        const insure = num(car.insurance) > 0 && item("insure-" + car.key, "insurecar", car.key,
          t("ui_insurance", money(car.insurance)), null, { reason, desc: t("ui_insurance_note") });
        return insure ? [row, insure] : [row];
      })),
      owned.length > 0 && starterChoice(),
      h("ul.items", { "data-k": "carhelp" },
        out && civ && item("park", "park", "", t("ui_park"), null, { reason: needClean() }),
        civ && owned.length > 0 && item("garage", "garage", "", t("ui_garage"), null, { desc: t("ui_garage_note") }),
        item("mechanic", "fun", "cnr:mech:request", t("ui_mechanic"), null, { desc: t("ui_mechanic_note") })),
      !canSell && civ && free > 0 && !s.stars && S.catalog.useKey && note(t("ui_base_cars", S.catalog.useKey), "base"),
      canSell && sellable.length > 0 && [head(t("ui_sell")), h("ul.items", { "data-k": "sell" }, sellable.flatMap(car => {
        const price = money(Math.floor(num(model(car)?.price) * num(S.catalog.sell)));
        return [item("sell-" + car.key, "confirm", "sell:" + car.key, carName(model(car) || car), price, { reason }),
          S.confirm === "sell:" + car.key && h("li.sure", { "data-k": "sure" }, h("p", null, t("ui_sell_confirm", price)),
            button(t("ui_sell"), "sell", car.key, { cls: "danger" }), button(t("ui_cancel"), "unconfirm", ""))];
      }))],
      !canSell && sellable.length ? note(t("ui_sell_where"), "where") : null,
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
      starterChoice(),
      xpHint(cars.filter(c => !has(c.key))),
      h("ul.items.pick", { "data-k": "pick-" + S.filter }, cars.map(c => item(c.key, "car", c.key, carName(c),
        has(c.key) ? [h("em.own", null, t("ui_owned")), h("b", null, money(c.price))]
          : [purchaseLock(c.level), h("b", null, money(c.price))],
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
    return [head(t("ui_tab_weapons"), money(st().money), xpHint(list(S.catalog.weapons))),
      S.menu === "market"
        ? shelf(list(S.catalog.weapons).map(w => ({ ...w, price: Math.floor(w.price * S.catalog.market.price) })), "weapon",
          st().stars > S.catalog.market.stars ? t("ui_need_market", S.catalog.market.stars) : null)
        : shelf(list(S.catalog.weapons), "weapon", st().role === "civ" ? needClean() : t("ui_need_civ"))];
  },

  goods() {
    const here = list(S.catalog.goods).filter(g => S.menu === "base" || obj(g.places)[S.menu]);
    return [head(t("ui_tab_goods"), money(st().money)), shelf(here, "goods"),
      S.menu === "club" && h("ul.items", { "data-k": "dance" }, item("dance", "fun", "cnr:dance", t("ui_dance"), null))];
  },

  outfits() {
    const role = st().role;
    if (!role) return [note(t("ui_need_role"))];
    const current = obj(S.skin).role === role ? S.skin.id : null;
    if (S.menu === "police" && role !== "cop") return [note(t("ui_need_cop"))];
    const onlyBase = role !== "civ" && S.menu !== "base" && S.menu !== "police" ? t("ui_need_base") : null;
    const skins = list(obj(S.catalog.skins)[role]);
    const chosen = skins.find(s => s.id === S.outfit) || skins[0];
    const reason = skin => skin.id === current ? t("ui_wearing") : onlyBase || buyReason(skin, skinLevel(), st().rank ? "ui_need_rank" : "ui_need_level");
    const hint = t(role === "civ" ? "ui_hint_outfit" : "ui_hint_uniform");
    const price = skin => skin.price ? money(skin.price) : t("ui_free");
    return [
      head(t("ui_tab_outfits"), money(st().money)),
      h("ul.items.pick", null, skins.map(skin => {
        const worn = skin.id === current;
        return item("s" + skin.id, "outfit", skin.id, t("skin_" + skin.model),
          worn ? h("em.own", null, t("ui_wearing"))
            : [skinLevel() < skin.level && lock(skin.level), h("b", null, price(skin))],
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
      h("ul.items.roles", null, (S.menu === "police" ? ["civ", "cop"] : ["civ", "cop", "med", "mech"]).map(role => item(role, "role", role,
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
      inParty && note(t("ui_party_driver"), "driver"),
      inParty && h("form.chat", { "data-form": "chat", "data-k": "chat", autocomplete: "off" },
        h("input", { name: "chat", maxlength: 120, placeholder: t("ui_chat"), "aria-label": t("ui_chat") }),
        button(t("ui_send"), "none", "", { submit: true }),
        S.confirm !== "leave" && button(t("ui_leave"), "confirm", "leave")),
      inParty && S.confirm === "leave" && h("div.actions.sure", { "data-k": "leave" },
        h("p", null, t("ui_leave_confirm")), button(t("ui_leave"), "leave", "", { cls: "danger" }), button(t("ui_cancel"), "unconfirm", "")),
      head(t("ui_players")),
      !others.length && note(t("ui_no_players"), "nobody"),
      h("ul.rows", { "data-k": "players" }, others.map(q => row("p" + q.id, h("bdi", null, q.name),
        `${roleName(q.role)} · ${t("ui_level_short", q.level)}`,
        q.party ? h("span.tag", null, t("ui_in_party"))
          : (!inParty || leader) && room && button(t("ui_invite_btn"), "invite", q.id)))),
    ];
  },

  // Panel testowy: tylko nicki z admins.txt. O wszystkim decyduje server/dev.lua.
  test() {
    const d = obj(S.test), sub = S.sub || "player", who = testWho(), c = S.catalog;
    const act = (label, arg, opts) => button(label, "test", arg, opts);
    const group = (title, ...buttons) => [head(title), h("div.actions.tight", { "data-k": "a:" + title }, buttons)];
    const things = (title, items, action, ...more) =>
      group(title, more, list(items).map(i => act(t("item_" + i.key), `${action}:${i.key}`)));
    const views = {
      player: () => [
        group(t("ui_test_money"), [1000, 10000, 100000].map(n => act("+" + money(n), "money:" + n)), act(t("ui_test_zero"), "money:0")),
        group(t("ui_test_cash"), [1000, 5000].map(n => act("+" + money(n), "cash:" + n)), act(t("ui_test_zero"), "cash:0")),
        group(t("ui_test_level"), [1, 5, 10, 20, 30, num(c.maxLevel)].map(n => act(String(n), "level:" + n, { pressed: who.level === n })),
          act(t("ui_test_xp", 500), "xp:500")),
        group(t("ui_test_stars"), Array.from({ length: num(c.maxStars) + 1 }, (_, n) => act(String(n), "stars:" + n, { pressed: who.stars === n }))),
        group(t("ui_tab_role"), ["civ", "cop", "med", "mech"].map(r => act(roleName(r), "role:" + r, { pressed: who.role === r }))),
        group(t("ui_test_state"), act(t("ui_test_heal"), "heal"), act(t("ui_test_kill"), "kill"),
          act(t("ui_test_god"), "god", { pressed: !!who.god }),
          act(t("ui_test_nowanted"), "nowanted", { pressed: !!who.noWanted }), act(t("ui_test_reset"), "reset")),
      ],
      travel: () => [
        h("div.actions.tight", { "data-k": "go" }, act(t("ui_test_waypoint"), "waypoint"),
          who.id !== d.me && [act(t("ui_test_goto"), "goto"), act(t("ui_test_bring"), "bring")]),
        d.place ? group(t("ui_test_edit", d.place), button(t("ui_test_set"), "place", "set"), button(t("ui_test_off"), "place", "off"))
          : note(t("ui_test_edit_none"), "edit"),
        head(t("ui_test_places")),
        h("ul.rows", { "data-k": "places" }, list(S.testPlaces).map(p => row("t" + p.id, t("place_" + p.kind),
          [`ID ${p.id} · ${distance(p.distance)}`, p.off && t("ui_test_is_off")].filter(Boolean).join(" · "),
          button(t("ui_test_go"), "place", "go:" + p.id, { pressed: d.place === p.id })))),
      ],
      gear: () => [
        things(t("ui_tab_weapons"), c.weapons, "weapon", act(t("ui_test_all_weapons"), "weapon:all")),
        things(t("ui_tab_goods"), c.goods, "goods"),
        list(c.carGroups).map(g => things(t("ui_" + g), list(c.cars).filter(car => car.group === g), "car")),
      ],
      events: () => [
        note(d.event ? t("ui_test_now", t("activity_" + d.event)) : t("ui_test_nothing"), "now"),
        h("div.actions.tight", { "data-k": "ev" }, d.event ? act(t("ui_test_stop"), "stop")
          : list(d.events).map(kind => act(t("activity_" + kind), "event:" + kind))),
        group(t("ui_test_bots"), [0, 1, 2, 3, 6].map(n => button(String(n), "bots", n))),
      ],
      marks: () => [
        h("form", { "data-form": "mark", "data-k": "mark", autocomplete: "off" },
          h("label", null, h("span", null, t("ui_test_mark_text")), h("input", { name: "mark", maxlength: 60 })),
          button(t("ui_test_mark"), "", "", { submit: true, cls: "wide", k: "add" })),
        !list(d.marks).length && note(t("ui_test_no_marks"), "nomarks"),
        h("ul.rows", { "data-k": "marks" }, list(d.marks).map(m => row("m" + m.id, h("bdi", null, m.text),
          `ID ${m.id} · ${[m.x, m.y, m.z].map(v => num(v).toFixed(1)).join(" ")}`,
          act(t("ui_test_go"), "tomark:" + m.id), act(t("ui_test_delete"), "unmark:" + m.id)))),
      ],
    };
    return [
      h("div.seg", { "data-k": "sub" }, Object.keys(views).map(k => button(t("ui_test_" + k), "sub", k, { pressed: sub === k }))),
      sub !== "marks" && sub !== "events" && list(d.players).length > 1 && group(t("ui_test_who"), list(d.players).map(p =>
        button(h("bdi", null, p.id === d.me ? t("ui_test_you") : p.name), "who", p.id, { pressed: p.id === who.id }))),
      h("div", { "data-k": "sub-" + sub }, views[sub]()),
    ];
  },

  // Nazwy, tagi i nicki to tekst od graczy: tylko jako węzły tekstu. Uprawnienia i tak sprawdza serwer.
  gang() {
    const g = filled(S.gang), c = obj(S.catalog.gang), board = obj(S.gangs);
    const inv = filled(S.gangInvite), hue = v => "--c:#" + (/^[0-9A-Fa-f]{6}$/.test(v) ? v : "FFFFFF");
    const dot = v => h("i.dot.turf", { style: hue(v) });
    const turfs = [head(t("ui_gang_turfs")), note(t("ui_gang_turfs_note", num(c.hold), money(c.pay), num(c.payMinutes)), "turfnote"),
      h("ul.rows", { "data-k": "turfs" }, list(board.turfs).map(f => row("t" + f.id, [dot(f.colour), t("turf_" + f.id)],
        f.tag ? h("bdi", null, `${f.name} [${f.tag}]`) : t("turf_free"))))];
    const top = [head(t("ui_gang_top")), !list(board.top).length && note(t("ui_gang_no_gangs"), "nogangs"),
      h("ul.rows", { "data-k": "gangtop" }, list(board.top).map((q, i) => row("g" + q.tag, [dot(q.colour), h("bdi", null, `${i + 1}. ${q.name} [${q.tag}]`)],
        t("ui_gang_top_meta", num(q.level), num(q.members), num(q.turfs)))))];
    if (!g) {
      const colours = list(c.colours), colour = S.gangColour || colours[0]?.key;
      return [
        inv && h("div.invited", { "data-k": "inv" }, h("p", null, t("ui_gang_invite", inv.from, inv.name, inv.tag)), button(t("ui_accept"), "gangaccept", "")),
        head(t("ui_gang_create")),
        h("form", { "data-form": "gang", "data-k": "create", autocomplete: "off" },
          h("label", null, h("span", null, t("ui_gang_name")), h("input", { name: "name", maxlength: num(c.nameMax) })),
          h("label", null, h("span", null, t("ui_gang_tag")), h("input", { name: "tag", maxlength: 4 })),
          h("div.swatches", null, colours.map(q => h("button.swatch", { type: "button", "data-act": "gangcolour", "data-arg": q.key, "data-k": q.key,
            style: hue(q.hex), "aria-label": t("gang_colour_" + q.key), "aria-pressed": String(q.key === colour) }))),
          button(t("ui_gang_create_for", money(c.cost)), "none", "", { submit: true, reason: num(S.state.money) < num(c.cost) && t("ui_need_money", money(num(c.cost) - num(S.state.money))) })),
        turfs, top,
      ];
    }
    const members = list(g.members), me = obj(S.account).name, boss = g.rank === 3, officer = g.rank >= 2;
    const others = list(S.players).filter(q => q.name !== me && !members.some(m => m.name === q.name));
    const sure = (key, label, act, arg) => S.confirm === key ? button(t("ui_gang_sure"), act, arg, { cls: "danger" }) : button(label, "confirm", key);
    return [
      h("div.hero", { "data-k": "gang" }, dot(g.colour), h("div", null, h("b", null, h("bdi", null, `${g.name} [${g.tag}]`)),
        h("small", null, `${t("ui_gang_level", num(g.level))} · ${num(g.xp)}${g.nextXp ? " / " + g.nextXp : ""} XP`))),
      bar(g.nextXp ? (g.xp - g.levelXp) / (g.nextXp - g.levelXp) : 1),
      note(t("ui_gang_perk", num(c.bonus)), "perk"),
      head(t("ui_gang_bank"), money(g.bank)),
      h("form.chat", { "data-form": "none", "data-k": "gangbank", autocomplete: "off" },
        h("input", { name: "amount", inputmode: "numeric", maxlength: 9, placeholder: t("ui_gang_amount"), "aria-label": t("ui_gang_amount") }),
        button(t("ui_gang_deposit"), "gangbank", "deposit"), boss && button(t("ui_gang_withdraw"), "gangbank", "withdraw")),
      note(t("ui_gang_bank_note"), "banknote"),
      head(t("ui_members"), `${members.length} / ${num(c.size)}`),
      h("ul.rows", { "data-k": "members" }, members.map(m => row("m" + m.name, [h("bdi", null, m.name), m.name === me && h("span.tag", null, t("ui_you"))],
        `${t("gang_rank_" + m.rank)} · ${t(m.online ? "ui_gang_online" : "ui_gang_offline")}`,
        boss && m.rank === 1 && button(t("ui_gang_promote"), "gang", "promote:" + m.name),
        boss && m.rank === 2 && button(t("ui_gang_demote"), "gang", "demote:" + m.name),
        boss && m.rank === 2 && sure("boss:" + m.name, t("ui_gang_boss"), "gang", "boss:" + m.name),
        officer && m.rank < g.rank && sure("kick:" + m.name, t("ui_kick"), "gang", "kick:" + m.name)))),
      h("form.chat", { "data-form": "gangchat", "data-k": "gangchat", autocomplete: "off" },
        h("input", { name: "chat", maxlength: 120, placeholder: t("ui_gang_chat"), "aria-label": t("ui_gang_chat") }),
        button(t("ui_send"), "none", "", { submit: true })),
      officer && members.length < num(c.size) && [head(t("ui_players")), !others.length && note(t("ui_no_players"), "nobody"),
        h("ul.rows", { "data-k": "players" }, others.map(q => row("p" + q.id, h("bdi", null, q.name), t("ui_level_short", q.level),
          q.gang ? h("span.tag", null, t("ui_gang_has")) : button(t("ui_invite_btn"), "ganginvite", q.id))))],
      turfs, top,
      boss && note(t("ui_gang_disband_note"), "disbandnote"),
      h("div.actions", { "data-k": "gangleave" }, boss ? sure("disband", t("ui_gang_disband"), "gangdisband", g.tag)
        : sure("gangleave", t("ui_gang_leave"), "gangleave", ""), (S.confirm === "disband" || S.confirm === "gangleave") && button(t("ui_cancel"), "unconfirm", "")),
    ];
  },
  wanted() {
    const wanted = list(S.wanted), cop = st().role === "cop";
    return [
      head(t("ui_tab_wanted")),
      st().role === "cop" && h("ul.items", { "data-k": "backup" }, item("backup", "fun", "cnr:backup", t("ui_backup"), null)),
      cop && wanted.length > 0 && note(t("ui_bounty_note"), "bounty"),
      !wanted.length && note(t("ui_no_wanted"), "none"),
      h("ul.rows", null, wanted.map(w => row("w" + w.id,
        [h("i.dot", { style: /^[0-9A-Fa-f]{6}$/.test(w.colour) ? `background:#${w.colour}` : null }), h("bdi", null, w.name), h("small.id", null, "ID " + w.id)],
        [rich(w.text), cop && w.bounty > 0 && h("span.reward", null, t("ui_bounty_base") + " " + money(w.bounty)),
          w.huntPrize > 0 && h("span.reward", null, t("ui_hunt_prize") + " " + money(w.huntPrize))],
        stars(w.stars, num(S.catalog.maxStars)),
        cop && w.distance != null && [h("b", null, distance(w.distance)),
          button(t(w.tracked ? "ui_untrack" : "ui_track"), "track", w.id, { pressed: !!w.tracked })]))),
    ];
  },

  settings() {
    return [
      h("div.setting", { "data-k": "language" }, head(t("ui_language")), langSwitch()),
      Object.keys(HUD_OPTIONS).map(hudSettings),
      head(t("ui_keys")),
      h("dl.keys", null, [[S.catalog.menuKey, "ui_key_menu"], [S.catalog.useKey, "ui_key_use"],
        [S.catalog.tasksKey, "ui_hud_tasks"], [keyPrefs.medkit, "ui_key_medkit", "medkit"], [keyPrefs.vest, "ui_key_vest", "vest"],
        [S.catalog.boardKey, "ui_key_board"], [S.catalog.padMenuKey, "ui_key_pad"], ["Esc", "ui_key_close"]]
        .map(([key, label, bind]) => [h("dt", null, h("kbd", { "data-k": "key-" + (bind || label) }, key)), h("dd", { class: bind && "setting" }, t(label),
          bind && h("div.seg", null, button(t(keyWait === bind ? "ui_key_press" : "ui_key_change"), "bind", bind, { k: "bind-" + bind, pressed: keyWait === bind })))])),
      h("div.setting", { "data-k": "keyreset" }, h("div.seg", null, button(t("ui_keys_reset"), "bind", "reset", { k: "bind-reset" }))),
      keyMsg && h("p.error", { "data-k": "keyerr", role: "alert" }, keyMsg),
      head(t("ui_password_change")),
      h("form", { "data-form": "auth", "data-mode": "password", "data-k": "password", novalidate: true },
        passwordField("p0", "ui_password_old", "current-password"),
        passwordField("p1", "ui_password_new", "new-password"),
        passwordField("p2", "ui_password2", "new-password"),
        h("p.error", { "data-k": "err", role: "alert" }, S.error),
        button(t("ui_password_change"), "none", "", { submit: true })),
      button(t("ui_forget"), "forget", ""),
      head(t("ui_help")),
      h("ul.help", null, ["ui_help_menu", "ui_help_rob", "ui_help_chat", "help_basics", "help_data"].map(k => h("li", { "data-k": k }, rich(t(k))))),
      S.catalog.version && note(t("ui_version", S.catalog.version), "version"),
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

// Ekran wejścia: za nim obraz z gry, ujęcie CnR.openLoginCam.
function arrival() {
  return h("div.arrival", { "data-k": "menu-login" },
    h("section.panel.login", { role: "dialog", "aria-label": "CNR" },
      logo(), h("main", null, loginView()),
      h("div.foot", null, langSwitch(), h("details.legal", { open: document.querySelector(".login details")?.open },
        h("summary", null, t("ui_saved_data")), h("p", null, t("ui_data_info", S.catalog.keyDays))))),
    lobbyView());
}

function lobbyView() {
  const d = S.lobby, n = d?.online, link = S.catalog.discord;
  const time = d?.ends > Date.now() ? clock(d.ends - Date.now()) : "";
  const event = d?.kind ? [t("activity_" + d.kind), time] : time ? [t("ui_next_event"), time] : null;
  return h("aside.lobby", null,
    h("div.now", null,
      n && h("div.online", null, h("strong", null, n.total), h("span", null, t("ui_active_count"),
        n.total > 0 && h("small", null, ["civ", "cop", "med", "mech"].filter(role => n[role] > 0).map(role => `${t("role_" + role)} ${n[role]}`).join(" · ")))),
      event && h("div.event", null, h("strong", null, event[1]), h("span", null, event[0],
        d.hour != null && d.bonus != null && h("small", null, t("ui_fun_hour", d.hour, d.bonus))))),
    h("div.news", null, h("div", null, h("small", null, t("ui_news", S.catalog.version)),
      h("ul", null, ["car", "zone", "key"].map(k => h("li", null, t("ui_news_" + k))))),
      link && h("div.discord", null, h("span", null, t("place_discord"), h("bdi", null, link)),
        button(t(S.copy || "ui_copy"), "copy", ""))));
}

function loginView() {
  const acc = S.account;
  if (!acc) return [note(t("ui_connecting"))];
  const mode = S.mode || (acc.exists ? "login" : "register"), other = mode === "login" ? "register" : "login";
  return [
    h("div.who", null, h("small", null, t("ui_play_as")), h("bdi", null, acc.name)),
    h("form", { "data-form": "auth", "data-mode": mode, novalidate: true },
      passwordField("p1", "ui_password", mode === "login" ? "current-password" : "new-password"),
      mode === "register" && note(t("ui_pass_length", S.catalog.passwordMin, S.catalog.passwordMax) + " " + t("ui_pass_spaces"), "rules"),
      mode === "register" && passwordField("p2", "ui_password2", "new-password"),
      mode === "register" && acc.access && passwordField("access", "ui_access", "off"),
      S.adminPassword ? h("p.legal", null, t("ui_admin_password")) :
        h("label.remember", { "data-k": "remember" }, h("input", { type: "checkbox", name: "remember", checked: true }), t("ui_remember")),
      h("p.error", { "data-k": "err", role: "alert" }, S.error),
      button(t(`ui_${mode}_go`), "none", "", { submit: true, k: "go", cls: "wide" })),
    h("p.switch", { "data-k": "switch" }, t("ui_to_" + other), button(t(`ui_${other}_go`), "mode", other)),
    mode === "login" && h("p.legal", { "data-k": "forgot" }, t("ui_forgot")),
  ];
}

function companyPanel(d) {
  const c = S.catalog.company, tier = c.levels[d.level - 1], next = c.levels[d.level];
  const field = (action, label, title) => h("form.chat", { "data-form": "none", "data-k": "co_" + action, autocomplete: "off" },
    h("input", { name: "co_" + action, placeholder: label, "aria-label": label,
      maxlength: action === "create" ? S.catalog.gang.nameMax : undefined, inputmode: action === "create" ? "text" : "numeric" }),
    button(title, "company", action));
  const sure = (action, label) => S.confirm === action ? button(t("ui_gang_sure"), "company", action, { cls: "danger" })
    : button(t(label), "confirm", action);
  return [head(t("co_title"), d.name),
    !tier && [d.invite && [note(t("co_invite", d.invite), "coinvite"), button(t("ui_accept"), "company", "accept")],
      field("create", t("ui_gang_name"), t("co_create", money(c.cost), c.level))],
    tier && [
      note(t("co_level", d.level, d.xp, tier.bonus, d.share), "colevel"),
      next && note([t("co_next", next.xp, next.bonus, next.size), next.paint && !tier.paint && t("co_paint"),
        ...list(c.cargo).filter(q => q.tier === d.level + 1).map(q => q.model + " · " + t("cargo_" + q.key))].filter(Boolean).join(" · "), "conext"),
      note(t("co_gross"), "cogross"),
      head(t("ui_members"), list(d.members).length + " / " + tier.size),
      h("ul.rows", { "data-k": "coroster" }, list(d.members).map(m => row(m.name, m.name, m.boss && t("co_owner"),
        d.boss && !m.boss && sure("boss:" + m.name, "ui_gang_boss"), d.boss && !m.boss && sure("kick:" + m.name, "ui_kick")))),
      d.boss && field("invite", t("co_id"), t("ui_invite_btn")),
      head(t("ui_bank"), money(d.bank)),
      field("deposit", t("ui_gang_amount"), t("ui_gang_deposit")),
      d.boss && [field("withdraw", t("ui_gang_amount"), t("ui_gang_withdraw")), field("share", t("co_share", c.min, c.max), t("co_set"))],
      h("ul.rows", { "data-k": "colog" }, list(d.log).map((r, i) => row("log" + i, r.name,
        t(r.kind === "order" ? "co_order" : "ui_gang_" + r.kind) + " · " + money(r.amount)))),
      d.boss ? sure("close:" + d.name, "co_close") : sure("leave", "co_leave")],
    head(t("co_top")), h("ul.rows", { "data-k": "cotop" }, list(d.top).map((r, i) => row("co" + i, (i + 1) + ". " + r.name, t("co_xp", r.xp))))];
}
