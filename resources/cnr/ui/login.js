"use strict";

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
  const remaining = d ? d.ends - Date.now() : 0;
  const time = remaining > 0 ? clock(remaining) : "";
  const event = d?.kind ? t("activity_" + d.kind) : time && t("ui_next_event");
  return h("aside.lobby", null,
    h("div.now", null,
      n && h("div.online", null, h("strong", null, n.total), h("span", null, t("ui_active_count"),
        n.total > 0 && h("small", null, ["civ", "cop", "med", "mech"].filter(role => n[role] > 0).map(role => `${t("role_" + role)} ${n[role]}`).join(" · ")))),
      event && h("div.event", null, h("strong", null, time), h("span", null, event,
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
