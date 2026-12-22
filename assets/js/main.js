/* Small progressive enhancements. Every page works without JavaScript. */
(function () {
  'use strict';

  /* ---------- Colour theme toggle ---------- */
  function currentTheme() {
    var set = document.documentElement.getAttribute('data-theme');
    if (set) return set;
    return window.matchMedia && window.matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark';
  }
  function initTheme() {
    var btn = document.querySelector('.theme-toggle');
    if (!btn) return;
    var update = function () {
      var next = currentTheme() === 'dark' ? 'light' : 'dark';
      btn.setAttribute('aria-label', 'Switch to ' + next + ' theme');
      btn.setAttribute('title', 'Switch to ' + next + ' theme');
    };
    update();
    btn.addEventListener('click', function () {
      var next = currentTheme() === 'dark' ? 'light' : 'dark';
      document.documentElement.setAttribute('data-theme', next);
      try { localStorage.setItem('theme', next); } catch (e) { /* storage unavailable */ }
      update();
    });
  }

  /* ---------- Mobile navigation ---------- */
  function initNav() {
    var toggle = document.querySelector('.nav-toggle');
    var nav = document.getElementById('site-nav');
    if (!toggle || !nav) return;
    var setOpen = function (open) {
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
      nav.classList.toggle('is-open', open);
    };
    toggle.addEventListener('click', function () {
      setOpen(toggle.getAttribute('aria-expanded') !== 'true');
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape' && toggle.getAttribute('aria-expanded') === 'true') {
        setOpen(false);
        toggle.focus();
      }
    });
    document.addEventListener('click', function (e) {
      if (toggle.getAttribute('aria-expanded') === 'true' && !nav.contains(e.target) && !toggle.contains(e.target)) setOpen(false);
    });
    window.matchMedia('(min-width: 861px)').addEventListener('change', function (mq) { if (mq.matches) setOpen(false); });
  }

  /* ---------- Category / tag filters ---------- */
  function initFilters() {
    document.querySelectorAll('.filters[data-filter-target]').forEach(function (box) {
      var target = document.getElementById(box.getAttribute('data-filter-target'));
      if (!target) return;
      var buttons = box.querySelectorAll('.filter-btn');
      var status = box.querySelector('.filter-status');
      var items = target.querySelectorAll('[data-filter-keys]');
      box.hidden = false;
      buttons.forEach(function (btn) {
        btn.addEventListener('click', function () {
          var key = btn.getAttribute('data-filter');
          var shown = 0;
          buttons.forEach(function (b) { b.setAttribute('aria-pressed', b === btn ? 'true' : 'false'); });
          items.forEach(function (item) {
            var keys = (item.getAttribute('data-filter-keys') || '').split(/\s+/);
            var match = key === 'all' || keys.indexOf(key) !== -1;
            item.hidden = !match;
            if (match) shown++;
          });
          if (status) status.textContent = key === 'all' ? '' : 'Showing ' + shown + ' of ' + items.length;
        });
      });
    });
  }

  /* ---------- Site search (uses /search.json, published items only) ---------- */
  function initSearch() {
    var form = document.querySelector('[data-search]');
    if (!form) return;
    var input = form.querySelector('input');
    var results = document.getElementById(form.getAttribute('data-results'));
    var status = document.getElementById(form.getAttribute('data-status'));
    var scope = form.getAttribute('data-scope'); // optional: limit to one type
    var index = null;

    function load() {
      if (index) return Promise.resolve(index);
      return fetch(form.getAttribute('data-index'), { credentials: 'same-origin' })
        .then(function (r) { if (!r.ok) throw new Error('Search index unavailable'); return r.json(); })
        .then(function (data) {
          index = scope ? data.filter(function (d) { return d.type === scope; }) : data;
          return index;
        });
    }
    function render(query) {
      var q = query.trim().toLowerCase();
      results.textContent = '';
      if (!q) { status.textContent = ''; return; }
      var terms = q.split(/\s+/);
      var hits = index.filter(function (d) {
        var hay = (d.title + ' ' + d.description + ' ' + d.tags.join(' ') + ' ' + d.category + ' ' + d.text).toLowerCase();
        return terms.every(function (t) { return hay.indexOf(t) !== -1; });
      }).slice(0, 30);
      status.textContent = hits.length ? hits.length + (hits.length === 1 ? ' result' : ' results') : 'No results for “' + query.trim() + '”.';
      hits.forEach(function (d) {
        var li = document.createElement('li');
        var label = document.createElement('span');
        label.className = 'label';
        label.textContent = d.type_label;
        var a = document.createElement('a');
        a.href = d.url;
        a.textContent = d.title;
        var p = document.createElement('p');
        p.textContent = d.description;
        li.appendChild(label);
        li.appendChild(document.createElement('br'));
        li.appendChild(a);
        if (d.description) li.appendChild(p);
        results.appendChild(li);
      });
    }

    var params = new URLSearchParams(window.location.search);
    form.addEventListener('submit', function (e) { e.preventDefault(); });
    input.addEventListener('input', function () {
      load().then(function () { render(input.value); }).catch(function () { status.textContent = 'Search is unavailable right now.'; });
    });
    if (params.get('q')) {
      input.value = params.get('q');
      load().then(function () { render(input.value); }).catch(function () {});
    }
  }

  function init() { initTheme(); initNav(); initFilters(); initSearch(); }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
