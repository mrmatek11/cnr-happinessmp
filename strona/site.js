const one = selector => document.querySelector(selector);
const languages = document.querySelectorAll('.lang button');
const group = one('#group'), level = one('#level'), price = one('#price');
const headers = document.querySelectorAll('th');
const groups = {
  '': ['All', 'Wszystkie'], cars: ['Cars', 'Osobowe'], sport: ['Sport', 'Sportowe'],
  drift: ['Drift', 'Drift'], suv: ['SUV', 'SUV'], bikes: ['Bikes', 'Motocykle'],
  trucks: ['Trucks', 'Ciężarowe']
};
let cars, pl, key = 'price', direction = 1;

function translate(lang) {
  pl = lang === 'pl';
  document.documentElement.lang = pl ? 'pl' : 'en';
  for (const button of languages) {
    button.setAttribute('aria-pressed', button.lang === document.documentElement.lang);
  }
  for (const option of group.options) option.text = groupName(option.value);
  render();
}

function groupName(id) {
  return groups[id][Number(pl)];
}

function render() {
  if (!cars) return;
  const rows = cars.filter(c => (!group.value || group.value === c.group)
    && (!level.value || c.level <= level.valueAsNumber)
    && (!price.value || c.price <= price.valueAsNumber));
  const locale = document.documentElement.lang;
  const value = c => key === 'group' ? groupName(c.group) : c[key];
  rows.sort((a,b) => direction * (typeof value(a) === 'string'
    ? value(a).localeCompare(value(b), locale) : value(a) - value(b)));
  for (const th of headers) {
    if (th.dataset.key === key) th.setAttribute('aria-sort', direction > 0 ? 'ascending' : 'descending');
    else th.removeAttribute('aria-sort');
  }
  one('output').textContent = rows.length ? rows.length + ' / ' + cars.length
    : pl ? 'Brak pasujących aut' : 'No matching vehicles';
  const body = one('tbody');
  body.replaceChildren();
  for (const car of rows) {
    const row = body.insertRow();
    for (const text of [car.name, groupName(car.group), car.level, '$' + car.price.toLocaleString(locale)]) {
      row.insertCell().textContent = text;
    }
  }
  one('.scroll').scrollTop = 0;
}

let lang = new URLSearchParams(location.search).get('lang');
try { lang ??= localStorage.getItem('lang'); } catch {}
translate(lang);
one('.lang').hidden = false;
for (const button of languages) button.onclick = () => {
  translate(button.lang);
  try { localStorage.setItem('lang', button.lang); } catch {}
  const url = new URL(location.href);
  url.searchParams.set('lang', button.lang);
  history.replaceState(null, '', url);
};

fetch('auta.json').then(response => response.json()).then(data => {
  cars = data;
  for (const id of Object.keys(groups)) if (id) group.add(new Option(groupName(id), id));
  for (const th of headers) {
    const button = document.createElement('button');
    button.append(...th.childNodes);
    th.append(button);
    button.onclick = () => {
      direction = key === th.dataset.key ? -direction : 1;
      key = th.dataset.key;
      render();
    };
  }
  one('.filters').hidden = false;
  one('.filters').oninput = render;
  one('#reset').onclick = () => {
    group.value = level.value = price.value = '';
    render();
  };
  render();
}).catch(() => {
  // The static catalogue remains readable if the request fails.
  one('.filters').hidden = true;
});
