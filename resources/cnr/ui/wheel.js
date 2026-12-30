"use strict";
// Koło broni pod TAB: rysowane na stronie HUD. Klient wysyła listę broni i wybór zamyka koło.

const weaponFailed = new Set();
// Ikona broni; gdy pliku nie ma, pokazuje fallback (albo nic, gdy nazwa stoi obok).
function weaponIcon(key, fallback) {
  if (weaponFailed.has(key)) return fallback == null ? null : h("span.weapon-name", null, fallback);
  const img = h("img.weapon-icon", { src: "img/weapons/" + key + ".png", alt: "", draggable: "false" });
  img.addEventListener("error", () => { weaponFailed.add(key); render(); });
  return img;
}

let wheel = null; // { weapons: [{key, ammo, held}], hover }

function wheelKeyAt(x, y) {
  const dial = document.querySelector("#app .wheel .dial");
  if (!wheel || !dial) return -1;
  const r = dial.getBoundingClientRect();
  const dist = Math.hypot(x - (r.left + r.width / 2), y - (r.top + r.height / 2));
  if (dist < r.width * .24 || dist > r.width * .55) return -1;
  const step = 360 / wheel.weapons.length;
  const rot = (Math.atan2(y - (r.top + r.height / 2), x - (r.left + r.width / 2)) * 180 / Math.PI + 90 + 360) % 360;
  return Math.floor(((rot + step / 2) % 360) / step);
}

function finishWheel(select) {
  if (!wheel) return;
  const chosen = select ? wheel.weapons[wheel.hover] : null;
  wheel = null;
  call("wheel", chosen ? chosen.key : "");
  render();
}

function wheelView() {
  if (!wheel || !wheel.weapons.length) return null;
  const ws = wheel.weapons, n = ws.length, hover = wheel.hover;
  const chosen = hover >= 0 && ws[hover] ? ws[hover] : ws.find(w => w.held) || ws[0];
  const name = w => t("item_" + w.key);
  const ammo = w => w.key !== "bat" && w.key !== "knife";
  return h("div.wheel", { "data-k": "wheel" },
    h("div.dial", { "data-k": "dial", class: n > 8 ? "many" : "" },
      ws.map((w, i) => h("div.field", { "data-k": "w-" + w.key, class: [i === hover ? "on" : "", w.held ? "held" : ""].filter(Boolean).join(" "),
        style: `--a:${(i * 360 / n).toFixed(2)}deg` }, weaponIcon(w.key, name(w)))),
      h("div.center", { "data-k": "center" },
        weaponIcon(chosen.key),
        h("b", null, name(chosen)),
        ammo(chosen) && h("small", null, String(num(chosen.ammo))))));
}

RECEIVE.wheel = d => {
  if (d.release) { if (wheel) finishWheel(true); return; }
  if (!d.on) { wheel = null; return; }
  wheel = { weapons: list(d.weapons).map(w => ({ key: String(w.key ?? ""), ammo: num(w.ammo), held: !!w.held })), hover: -1 };
};

document.addEventListener("mousemove", e => {
  if (!wheel) return;
  const i = wheelKeyAt(e.clientX, e.clientY);
  if (i !== wheel.hover) { wheel.hover = i; render(); }
});
document.addEventListener("keydown", e => {
  if (wheel && e.key === "Tab") e.preventDefault();
});
document.addEventListener("keyup", e => {
  if (!wheel || e.key !== "Tab") return;
  e.preventDefault();
  finishWheel(true);
});
window.addEventListener("blur", () => { if (wheel) finishWheel(false); });
