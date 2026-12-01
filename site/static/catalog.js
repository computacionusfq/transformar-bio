// Filtro del catálogo. Sin JavaScript, el catálogo se ve completo igualmente.
(function () {
  var form = document.getElementById('filters');
  if (!form) return;
  var cards = Array.prototype.slice.call(document.querySelectorAll('[data-card]'));
  var count = document.getElementById('count');
  var empty = document.getElementById('empty');
  var tpl = count.getAttribute('data-template');
  var norm = function (s) {
    return (s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '');
  };
  var params = new URLSearchParams(location.search);
  Array.prototype.forEach.call(form.elements, function (el) {
    if (el.name && params.has(el.name)) el.value = params.get(el.name);
  });

  function apply() {
    var q = norm(form.q.value).trim().split(/\s+/).filter(Boolean);
    var f = { country: form.country.value, source: form.source.value, trl: form.trl.value, sdg: form.sdg.value };
    var shown = 0;
    cards.forEach(function (c) {
      var ok = q.every(function (w) { return c.getAttribute('data-text').indexOf(w) !== -1; }) &&
        (!f.country || c.getAttribute('data-country') === f.country) &&
        (!f.source || c.getAttribute('data-source') === f.source) &&
        (!f.trl || c.getAttribute('data-trl') === f.trl) &&
        (!f.sdg || c.getAttribute('data-sdgs').split('|').indexOf(f.sdg) !== -1);
      c.hidden = !ok;
      if (ok) shown++;
    });
    count.textContent = tpl.replace('{n}', shown).replace('{total}', cards.length);
    empty.hidden = shown !== 0;
    var p = new URLSearchParams();
    Array.prototype.forEach.call(form.elements, function (el) { if (el.name && el.value) p.set(el.name, el.value); });
    history.replaceState(null, '', p.toString() ? '?' + p : location.pathname);
  }
  form.addEventListener('input', apply);
  form.addEventListener('submit', function (e) { e.preventDefault(); });
  apply();
})();
