// Menu mobile + sous-menus
(function () {
  var toggle = document.getElementById('menuToggle');
  var nav = document.getElementById('mainNav');
  if (!toggle || !nav) { return; }

  function isMobile() {
    return window.matchMedia('(max-width: 1120px)').matches;
  }

  function setToggle(open) {
    toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    toggle.setAttribute('aria-label', open ? 'Fermer le menu' : 'Ouvrir le menu');
    toggle.textContent = open ? 'Fermer' : 'Menu';
  }

  function closeMenu() {
    nav.classList.remove('open');
    setToggle(false);
  }

  toggle.setAttribute('aria-controls', 'mainNav');
  setToggle(false);

  toggle.addEventListener('click', function () {
    var open = nav.classList.toggle('open');
    setToggle(open);
  });

  nav.querySelectorAll('.has-sub > a').forEach(function (link) {
    link.addEventListener('click', function (e) {
      if (!isMobile()) { return; }
      var li = link.parentElement;
      // Premier appui : ouvre le sous-menu. Second appui : suit le lien
      // (ou referme le groupe pour les entrées « # »).
      if (li.classList.contains('open')) {
        if (link.getAttribute('href') === '#') {
          li.classList.remove('open');
          link.setAttribute('aria-expanded', 'false');
        }
        return;
      }
      e.preventDefault();
      nav.querySelectorAll('.has-sub.open').forEach(function (other) {
        if (other !== li && !other.contains(li)) {
          other.classList.remove('open');
          var otherLink = other.firstElementChild;
          if (otherLink && otherLink.tagName === 'A') { otherLink.setAttribute('aria-expanded', 'false'); }
        }
      });
      li.classList.add('open');
      link.setAttribute('aria-expanded', 'true');
    });
  });

  // Les entrées de groupe (« La commune », « Projets »…) ouvrent un sous-niveau.
  nav.querySelectorAll('a[href="#"]').forEach(function (a) {
    a.addEventListener('click', function (e) {
      if (!isMobile()) { e.preventDefault(); }
    });
  });

  nav.querySelectorAll('a').forEach(function (a) {
    a.addEventListener('click', function () {
      if (a.parentElement.classList.contains('has-sub') && isMobile()) { return; }
      closeMenu();
    });
  });

  document.addEventListener('click', function (e) {
    if (isMobile() && nav.classList.contains('open') && !nav.contains(e.target) && e.target !== toggle) {
      closeMenu();
    }
  });

  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape' && nav.classList.contains('open')) {
      closeMenu();
      toggle.focus();
    }
  });

  // Retour au menu desktop : on referme proprement
  var desktop = window.matchMedia('(min-width: 1121px)');
  function onDesktopChange(e) { if (e.matches) { closeMenu(); } }
  if (desktop.addEventListener) { desktop.addEventListener('change', onDesktopChange); }
  else if (desktop.addListener) { desktop.addListener(onDesktopChange); }
})();

// Année dans le pied de page
(function () {
  var y = document.getElementById('year');
  if (y) { y.textContent = new Date().getFullYear(); }
})();

// Diaporama du bandeau d'accueil : une nouvelle photo toutes les 3 secondes
(function () {
  var slides = document.querySelectorAll('.hero-slides .bg');
  if (slides.length < 2) { return; }
  var dots = document.querySelectorAll('.hero-dots button');
  var current = 0;
  var timer = null;
  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  function show(index) {
    current = (index + slides.length) % slides.length;
    slides.forEach(function (slide, i) {
      slide.classList.toggle('is-active', i === current);
    });
    dots.forEach(function (dot, i) {
      dot.classList.toggle('is-active', i === current);
      if (i === current) { dot.setAttribute('aria-current', 'true'); }
      else { dot.removeAttribute('aria-current'); }
    });
  }

  function stop() {
    if (timer) { window.clearInterval(timer); timer = null; }
  }

  var pauseBtn = document.querySelector('.hero-pause');
  var manualPaused = false;

  function updatePauseBtn() {
    if (!pauseBtn) { return; }
    pauseBtn.setAttribute('aria-pressed', manualPaused ? 'true' : 'false');
    pauseBtn.setAttribute('aria-label', manualPaused ? 'Lire le diaporama' : 'Mettre le diaporama en pause');
  }

  function start() {
    if (reduce || manualPaused || timer) { return; }
    timer = window.setInterval(function () { show(current + 1); }, 3000);
  }

  dots.forEach(function (dot, i) {
    dot.addEventListener('click', function () {
      show(i);
      stop();
      start();
    });
  });

  document.addEventListener('visibilitychange', function () {
    if (document.hidden) { stop(); } else { start(); }
  });

  if (pauseBtn) {
    if (reduce) { pauseBtn.hidden = true; }
    pauseBtn.addEventListener('click', function () {
      manualPaused = !manualPaused;
      if (manualPaused) { stop(); } else { start(); }
      updatePauseBtn();
    });
    updatePauseBtn();
  }

  // Pause au survol, reprise à la sortie
  var hero = document.querySelector('.hero');
  if (hero) {
    hero.addEventListener('mouseenter', stop);
    hero.addEventListener('mouseleave', start);
  }

  show(0);
  start();
})();

// Filtres de la page Actualités (avec prise en charge des ancres #communique, #projet…)
(function () {
  var chips = document.querySelectorAll('[data-filter]');
  var items = document.querySelectorAll('[data-category]');
  var empty = document.getElementById('newsEmpty');
  if (!chips.length) { return; }

  function applyFilter(f) {
    chips.forEach(function (c) { c.classList.toggle('active', c.getAttribute('data-filter') === f); });
    var visible = 0;
    items.forEach(function (item) {
      var show = (f === 'tout' || item.getAttribute('data-category') === f);
      item.classList.toggle('hidden', !show);
      if (show) { visible++; }
    });
    if (empty) { empty.classList.toggle('show', visible === 0); }
  }

  function scrollToFilters() {
    var bar = document.querySelector('.filters');
    if (bar) { bar.scrollIntoView({ behavior: 'smooth', block: 'center' }); }
  }

  chips.forEach(function (chip) {
    chip.addEventListener('click', function () {
      var f = chip.getAttribute('data-filter');
      applyFilter(f);
      if (history.replaceState) {
        history.replaceState(null, '', f === 'tout' ? location.pathname + location.search : '#' + f);
      }
      scrollToFilters();
    });
  });

  // Une ancre qui pointe vers une section de la page (ex. #conseil vers la
  // galerie photos) ne doit pas déclencher le filtre ni ramener l'utilisateur
  // vers la barre de filtres.
  function hashIsSection(h) {
    var el = h ? document.getElementById(h) : null;
    return !!(el && !el.hasAttribute('data-filter'));
  }

  var initial = location.hash.replace('#', '');
  if (initial && !hashIsSection(initial) && document.querySelector('[data-filter="' + initial + '"]')) {
    applyFilter(initial);
    window.setTimeout(scrollToFilters, 200);
  }

  window.addEventListener('hashchange', function () {
    var h = location.hash.replace('#', '');
    if (h && !hashIsSection(h) && document.querySelector('[data-filter="' + h + '"]')) {
      applyFilter(h);
      scrollToFilters();
    }
  });
})();

// Fiches des cantons : sélection accessible et chargement différé des cartes
(function () {
  var picker = document.querySelector('.canton-picker');
  if (!picker) { return; }
  var tabs = Array.prototype.slice.call(picker.querySelectorAll('[role="tab"]'));
  var panels = tabs.map(function (tab) {
    return document.getElementById(tab.getAttribute('aria-controls'));
  });
  if (!tabs.length || panels.some(function (p) { return !p; })) { return; }

  function loadMap(panel) {
    var frame = panel.querySelector('iframe[data-src]');
    if (frame && !frame.getAttribute('src')) {
      frame.setAttribute('src', frame.getAttribute('data-src'));
      frame.removeAttribute('data-src');
    }
  }

  function activate(index, options) {
    options = options || {};
    tabs.forEach(function (tab, i) {
      var selected = i === index;
      tab.setAttribute('aria-selected', selected ? 'true' : 'false');
      tab.setAttribute('tabindex', selected ? '0' : '-1');
      panels[i].hidden = !selected;
    });
    loadMap(panels[index]);
    if (options.focus) { tabs[index].focus(); }
    if (options.scroll) {
      var rect = panels[index].getBoundingClientRect();
      if (rect.top < 100 || rect.top > window.innerHeight - 140) {
        panels[index].scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }
  }

  function indexFromHash() {
    var id = location.hash.replace('#', '');
    for (var i = 0; i < panels.length; i++) {
      if (panels[i].id === id) { return i; }
    }
    return -1;
  }

  function setHash(id) {
    if (history.replaceState) {
      try {
        history.replaceState(null, '', '#' + id);
        return;
      } catch (e) {
        // Sur file://, replaceState peut être refusé : on retombe sur le hash.
      }
    }
    window.location.hash = id;
  }

  tabs.forEach(function (tab, i) {
    tab.addEventListener('click', function () {
      activate(i, { scroll: true });
      setHash(panels[i].id);
    });

    tab.addEventListener('keydown', function (e) {
      var next = null;
      if (e.key === 'ArrowRight' || e.key === 'ArrowDown') { next = (i + 1) % tabs.length; }
      else if (e.key === 'ArrowLeft' || e.key === 'ArrowUp') { next = (i - 1 + tabs.length) % tabs.length; }
      else if (e.key === 'Home') { next = 0; }
      else if (e.key === 'End') { next = tabs.length - 1; }
      if (next !== null) {
        e.preventDefault();
        activate(next, { focus: true, scroll: true });
        setHash(panels[next].id);
      }
    });
  });

  var initial = indexFromHash();
  activate(initial >= 0 ? initial : 0);
  if (initial >= 0) {
    window.setTimeout(function () {
      panels[initial].scrollIntoView({ block: 'start' });
    }, 120);
  }

  window.addEventListener('hashchange', function () {
    var idx = indexFromHash();
    if (idx >= 0 && panels[idx].hidden) { activate(idx, { scroll: true }); }
  });
})();

// Jumelage Tsévié–Parthenay : affichage du détail, sur le modèle des fiches des cantons
(function () {
  var toggle = document.getElementById('tab-jumelage');
  var panel = document.getElementById('jumelage-parthenay');
  if (!toggle || !panel) { return; }

  function setOpen(open, options) {
    options = options || {};
    toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    panel.hidden = !open;
    if (open && options.scroll) {
      var rect = panel.getBoundingClientRect();
      if (rect.top < 100 || rect.top > window.innerHeight - 140) {
        panel.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }
  }

  toggle.addEventListener('click', function () {
    setOpen(panel.hidden, { scroll: true });
  });

  if (location.hash === '#jumelage-parthenay') { setOpen(true); }
})();

// Bouton « Haut de page » : apparaît après défilement
(function () {
  var btn = document.createElement('a');
  btn.href = '#contenu';
  btn.className = 'to-top';
  btn.setAttribute('aria-label', 'Revenir en haut de la page');
  btn.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M12 19V5M5 12l7-7 7 7"/></svg>';
  document.body.appendChild(btn);
  function onScroll() { btn.classList.toggle('show', window.scrollY > 600); }
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();
})();

// Sous-rubriques : afficher uniquement la section ouverte (deep links #ancre)
(function () {
  var main = document.getElementById('contenu');
  var toc = document.querySelector('.page-toc');
  if (!main || !toc) { return; }
  var sections = Array.prototype.slice.call(main.querySelectorAll('section[id]'));
  if (sections.length < 2) { return; }
  var links = Array.prototype.slice.call(toc.querySelectorAll('a[href^="#"]'));

  function sectionFor(hash) {
    var el = hash ? document.getElementById(hash.replace('#', '')) : null;
    if (!el || !main.contains(el)) { return null; }
    return el.closest ? el.closest('section') : null;
  }

  function showAll() {
    sections.forEach(function (s) { s.hidden = false; });
    links.forEach(function (a) { a.classList.remove('active'); });
  }

  function apply(hash) {
    var target = sectionFor(hash);
    if (!target) { showAll(); return; }
    sections.forEach(function (s) { s.hidden = (s !== target); });
    links.forEach(function (a) {
      a.classList.toggle('active', a.getAttribute('href') === '#' + target.id);
    });
  }

  var li = document.createElement('li');
  var all = document.createElement('a');
  all.href = '#contenu';
  all.textContent = 'Tout afficher';
  all.className = 'toc-all';
  li.appendChild(all);
  toc.querySelector('ul').appendChild(li);
  all.addEventListener('click', function (e) {
    e.preventDefault();
    if (history.replaceState) {
      try { history.replaceState(null, '', location.pathname + location.search); } catch (err) {}
    }
    showAll();
  });

  window.addEventListener('hashchange', function () { apply(location.hash); });
  apply(location.hash);
})();

// Formulaire de contact : ouvre le logiciel de messagerie (pas de serveur requis)
(function () {
  var form = document.getElementById('contactForm');
  if (!form) { return; }
  form.addEventListener('submit', function (e) {
    e.preventDefault();
    var nom = form.nom.value.trim();
    var email = form.email.value.trim();
    var tel = form.tel.value.trim();
    var objet = form.objet.value;
    var message = form.message.value.trim();
    var corps = 'Nom : ' + nom + '%0D%0A' +
                'E-mail : ' + email + '%0D%0A' +
                'Téléphone : ' + tel + '%0D%0A%0D%0A' + message;
    window.location.href = 'mailto:communedezio1@gmail.com?subject=' +
      encodeURIComponent('[Site] ' + objet) + '&body=' + corps;
    var status = document.getElementById('formStatus');
    if (status) {
      status.innerHTML = 'Merci ! Votre logiciel de messagerie va s\'ouvrir avec le message prérempli. S\'il ne s\'ouvre pas, écrivez directement à <a href="mailto:communedezio1@gmail.com">communedezio1@gmail.com</a>.';
    }
  });
})();

