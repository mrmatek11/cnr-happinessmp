const one = selector => document.querySelector(selector);
const group = one('#group'), level = one('#level'), price = one('#price');
const headers = document.querySelectorAll('th');
const groups = { cars: 'Cars', sport: 'Sport', drift: 'Drift', suv: 'SUV', bikes: 'Bikes', trucks: 'Trucks' };
let cars, key = 'price', direction = 1;

function render() {
  if (!cars) return;
  const rows = cars.filter(c => (!group.value || group.value === c.group)
    && (!level.value || c.level <= level.valueAsNumber)
    && (!price.value || c.price <= price.valueAsNumber));
  const value = c => key === 'group' ? groups[c.group] : c[key];
  rows.sort((a,b) => direction * (typeof value(a) === 'string'
    ? value(a).localeCompare(value(b)) : value(a) - value(b)));
  for (const th of headers) {
    if (th.dataset.key === key) th.setAttribute('aria-sort', direction > 0 ? 'ascending' : 'descending');
    else th.removeAttribute('aria-sort');
  }
  one('output').textContent = rows.length ? rows.length + ' / ' + cars.length : 'No matching vehicles';
  const body = one('tbody');
  body.replaceChildren();
  for (const car of rows) {
    const row = body.insertRow();
    for (const text of [car.name, groups[car.group], car.level, '$' + car.price.toLocaleString('en')]) {
      row.insertCell().textContent = text;
    }
  }
  one('.scroll').scrollTop = 0;
}

fetch('auta.json').then(response => response.json()).then(data => {
  cars = data;
  for (const id of Object.keys(groups)) group.add(new Option(groups[id], id));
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
