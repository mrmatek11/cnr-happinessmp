"use strict";
// Czat. Tylko wyświetla i oddaje wpisany tekst; komendy i wysyłkę robi client/chat.lua.
const SHOW_MS = 12000, FADE_MS = 500, KEEP = 80, HINTS = 5;
const log = document.getElementById("log"), input = document.getElementById("input"), hints = document.getElementById("hints");
const call = (...args) => window.Events.Call("cnr:chat:page", args);
window.addEventListener("error", e => call("error", `chat ${e.message} (${e.lineno})`));

let commands = [], history = [], at = 0, tab = null;
const isOpen = () => document.body.classList.contains("open");
const bottom = () => { log.scrollTop = log.scrollHeight; };

// "{33CCFF}tekst" -> kolorowe kawałki; zawsze textContent, bo piszą to gracze
function line({ text, kind, badge }) {
  const row = document.createElement("p"), parts = String(text).split(/\{([0-9A-Fa-f]{6})\}/);
  if (badge) {
    const tag = document.createElement("i");
    tag.textContent = badge;
    row.className = kind;
    row.append(tag);
  }
  parts.forEach((part, i) => {
    if (i % 2 || !part) return;
    const span = document.createElement("span");
    if (i) span.style.color = "#" + parts[i - 1];
    span.textContent = part;
    row.append(span);
  });
  const follow = !isOpen() || log.scrollHeight - log.scrollTop - log.clientHeight < 40; // kto czyta stare, tego nie przewijamy
  log.append(row);
  if (log.childElementCount > KEEP) log.firstElementChild.remove();
  if (follow) bottom();
  setTimeout(() => row.classList.add("old"), SHOW_MS);
  setTimeout(() => row.classList.add("gone"), SHOW_MS + FADE_MS);
}

// Sama komenda: pasujące po początku. Po spacji: tylko ta jedna, żeby było widać, co dalej wpisać.
function matching(text) {
  if (!text.startsWith("/")) return [];
  const [word] = text.split(" ");
  return commands.filter(c => text.includes(" ") ? c.name === word : c.name.startsWith(word));
}

function suggest() {
  hints.replaceChildren(...matching(input.value).slice(0, HINTS).map(c => {
    const row = document.createElement("p"), name = document.createElement("b");
    name.textContent = c.name;
    row.append(name, " " + c.text);
    return row;
  }));
}

function fill(text) {
  input.value = text;
  suggest();
}

const RECEIVE = {
  line,
  open: d => {
    commands = Object.values(d.hints || {}); // tablice z Lua dochodzą jako obiekty
    input.maxLength = d.max;
    at = history.length;
    tab = null;
    document.body.classList.add("open");
    fill(d.text);
    input.focus();
    bottom();
  },
  close: () => {
    document.body.classList.remove("open");
    input.blur();
    bottom();
  },
};

input.addEventListener("input", () => { tab = null; suggest(); });
document.addEventListener("keydown", e => {
  if (!isOpen()) return;
  if (e.key === "Enter") {
    const text = input.value.trim();
    if (text && text !== history.at(-1)) history = [...history, text].slice(-30);
    call("send", text);
  } else if (e.key === "Escape") call("cancel");
  else if (e.key === "ArrowUp" || e.key === "ArrowDown") {
    at = Math.max(0, Math.min(history.length, at + (e.key === "ArrowUp" ? -1 : 1)));
    tab = null;
    fill(history[at] ?? "");
  } else if (e.key === "PageUp" || e.key === "PageDown") log.scrollBy(0, (e.key === "PageUp" ? -1 : 1) * log.clientHeight * .8);
  else if (e.key === "Tab") { // kolejne wciśnięcia idą po pasujących
    tab ??= { list: matching(input.value), i: -1 };
    if (tab.list.length) input.value = tab.list[tab.i = (tab.i + 1) % tab.list.length].name;
  } else return;
  e.preventDefault();
});

window.Events.Subscribe("chat", (name, data) => RECEIVE[name]?.(data));
