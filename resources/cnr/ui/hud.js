"use strict";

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

function liveInvite() {
  const i = filled(S.invite);
  return i && Date.now() < S.inviteEnds ? i : null;
}

function hud() {
  const s = S.state;
  if (!s) return null;
  const x = xpInfo(), day = obj(obj(S.daily).day), p = obj(S.party), tasks = !S.menu && hudPrefs.tasks !== "show" && hudTasks();
  const mates = list(p.members).filter(m => m.id !== p.me);
  return [
    h("div.me", { "data-k": "me" },
      S.delta.map(d => h("b.delta", { "data-k": "d" + d.id, class: d.value < 0 ? "down" : "up" }, (d.value > 0 ? "+" : "") + money(d.value))),
      S.showFlee && s.stars > 0 && s.role === "civ" && h("p.flee", { "data-k": "flee" }, t("ui_flee")),
      tasks && h("div.todo", { "data-k": "todo" },
        h("strong", null, h("kbd", null, S.catalog.tasksKey), tasks.title, h("b", null, taskProgress(tasks.now))),
        taskName(tasks.now)),
      h("div.self", { "data-k": "self", class: s.role },
        h("div.identity-line", null, roleName(s.role), h("span", null, t("ui_level_short", s.level))),
        h("small.xpline", { "data-k": "xp" }, x.max ? t("ui_max_level") : `${num(s.xp)} / ${num(s.nextXp)} XP`, bar(x.ratio)),
        day.key && h("small.bonus", { "data-k": "bonus" }, `${t("day_" + day.key)} x${dec(day.bonus)}`),
        h("div.saved", null, t("ui_bank"), h("b", null, money(s.money))),
        h("div.cash", { class: s.cash > 0 && "risk" }, t(s.cash > 0 ? "ui_at_risk" : "ui_cash"), h("b", null, money(s.cash))))),
    mates.length ? h("ul.mates", { "data-k": "mates" }, mates.map(m => h("li", { "data-k": "m" + m.id, class: m.dead ? "hurt" : "" },
      h("bdi", null, m.name),
      h("small", null, m.dead ? t("ui_dead_short") + " " : m.stars > 0 ? `${t("ui_wanted_short")} ${m.stars} ` : "", distance(m.distance))))) : null,
  ];
}

const taskProgress = task => `${num(task.progress)}/${num(task.goal)}`;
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
    h("h2", null, g.title),
    h("div.segs", null, g.tasks.map(task => bar(task.progress / task.goal))),
    h("ul", null, g.tasks.map(task => h("li", { "data-k": task.key, class: task === g.now ? "now" : task.progress >= task.goal ? "done" : "" },
      h("i.check", null, task.progress >= task.goal && glyph("ok")),
      h("div", null, taskName(task),
        task === g.now && task.money != null && h("small.payout", null, rewardText(task)),
        task === g.now && (g.hint || g.tab) && h("small", null, g.hint,
          g.tab && h("span.key", null, t("ui_key_menu") + " · " + t("ui_tab_" + g.tab)))),
      h("b", null, taskProgress(task))))),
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
  const strip = (k, name, label, value) => h("div.strip", { "data-k": k },
    tile(name), h("span", null, label), h("b", null, value));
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
      S.drop && strip("drop", "pin", [t("ui_drop") + " · ", h("i", null, distance(S.drop.distance))], `${money(S.drop.cash)} · ${clock(S.drop.ms)}`),
      Object.entries(S.timers).map(([key, ends]) =>
        strip("t" + key, topic(key, "clock"), t("timer_" + key), clock(ends - now))),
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
