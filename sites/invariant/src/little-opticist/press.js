/* The Little Opticist. Two things a machine can do for the page.
   1. Bold the special forms in programs, as the Little books do.
   2. Keep programs aligned though they are set in a proportional face:
      a line indented by n characters starts under the n-th character of
      the line it is aligned with.
   The spaces of the indentation stay in the page, inside a box of the right
   width, so a program copied from the page pastes with its indentation.
   3. Where the whole book must be one file, show it a chapter at a time. */
(function () {
  var KEY = /(\()(define-struct|define-syntax-rule|define-syntax|define|lambda|cond|else|if|let\*|let|local|and|or|quote|follows|module\+|module|syntax-case|with-syntax)(?=[\s)])/g;
  function esc(s) { return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); }
  function dress(text) {
    var i = text.indexOf(';'), code = text, comment = '';
    if (i >= 0 && text.slice(0, i).split('"').length % 2 === 1) { code = text.slice(0, i); comment = text.slice(i); }
    var h = esc(code).replace(KEY, '$1<b>$2</b>').replace(/\[else\b/g, '[<b>else</b>');
    return h + (comment ? '<span class="LOcm">' + esc(comment) + '</span>' : '');
  }
  function set(block) {
    var rows = block.querySelectorAll('.LOln');
    if (!rows.length) return;
    var lines = Array.prototype.map.call(rows, function (r) { return r.textContent; });
    var probe = document.createElement('span');
    probe.style.cssText = 'position:absolute;visibility:hidden;white-space:pre;';
    block.appendChild(probe);
    function width(s) { probe.innerHTML = dress(s); return probe.getBoundingClientRect().width; }
    var unit = width('n'), pads = [], dents = [];
    lines.forEach(function (line, k) {
      var n = line.match(/^ */)[0].length, body = line.slice(n), pad = n * unit;
      if (n > 0) {
        for (var j = k - 1; j >= 0 && j >= k - 14; j--) {
          var up = lines[j];
          if (up.length > n && n >= dents[j] && up[n] !== ' ' && (n === dents[j] || /[ (\[]/.test(up[n - 1]))) {
            pad = pads[j] + (n > dents[j] ? width(up.slice(dents[j], n)) : 0);
            break;
          }
        }
      }
      pads.push(pad); dents.push(n);
      rows[k].innerHTML =
        (n ? '<span class="LOind" style="width:' + pad.toFixed(2) + 'px">' + line.slice(0, n) + '</span>' : '') + dress(body);
    });
    block.removeChild(probe);
  }
  function all() {
    Array.prototype.forEach.call(document.querySelectorAll('.LOprogram'), function (block) {
      if (block.LOset || block.closest('.LOaway')) return;   // what is away has no width to measure
      block.LOset = true;
      set(block);
    });
  }

  /* 3. On a page marked as paged, show one chapter at a time. The page is
        still one file with the whole book in it: without this script, and on
        paper, it is one long page. With it, a link to a chapter shows that
        chapter and puts prev, contents and next above and below it. */
  function pager() {
    if (!document.querySelector('.LOpaged')) return;
    if (/[?&]print\b/.test(location.search)) {        // index.html?print: the book, for paper
      var book = document.querySelector('.LOcover .LObook');
      if (book) document.title = book.textContent;
      return;
    }
    var top = document.querySelector('section.SsectionLevel1');
    if (!top) return;
    var parts = Array.prototype.slice.call(top.children);
    var chapters = parts.filter(function (p) { return p.matches('section') && p.querySelector('.heading .LOtitle'); });
    if (chapters.length < 2) return;
    document.documentElement.classList.add('LOpaging');
    function anchor(c) { var a = c.querySelector('.heading a[name]'); return a ? '#' + encodeURIComponent(a.name) : '#'; }
    function link(words, to) {
      var e = document.createElement(to ? 'a' : 'span');
      e.textContent = words;
      if (to) { e.href = to; } else { e.className = 'LOnowhere'; }
      return e;
    }
    function nav(k, foot) {
      var n = document.createElement('div');
      n.className = 'LOnav' + (foot ? ' LOfoot' : '');
      n.appendChild(link('\u2190 prev', k > 0 ? anchor(chapters[k - 1]) : '#'));
      n.appendChild(link('contents', '#'));
      n.appendChild(link('next \u2192', k + 1 < chapters.length ? anchor(chapters[k + 1]) : null));
      return n;
    }
    chapters.forEach(function (c, k) { c.insertBefore(nav(k, false), c.firstChild); c.appendChild(nav(k, true)); });
    function named(name) {
      if (!name) return null;
      return document.getElementsByName(name)[0] || document.getElementById(name);
    }
    function show(chapter) {
      parts.forEach(function (p) {
        var here = chapters.indexOf(p) >= 0 ? p === chapter : !chapter;
        p.classList.toggle('LOaway', !here);
      });
      all();
    }
    function route() {
      var name = '';
      try { name = decodeURIComponent(location.hash.slice(1)); } catch (e) { name = location.hash.slice(1); }
      var target = named(name);
      var chapter = target ? chapters.filter(function (c) { return c.contains(target); })[0] : null;
      show(chapter || null);
      var inside = target && !(chapter && chapter.querySelector('.heading').contains(target));
      function settle() { if (inside) { target.scrollIntoView(); } else { window.scrollTo(0, 0); } }
      settle();
      setTimeout(settle, 0);   // after the browser's own jump to the link's target
    }
    window.addEventListener('hashchange', route);
    window.addEventListener('beforeprint', function () {      // paper gets the whole book, set
      parts.forEach(function (p) { p.classList.remove('LOaway'); });
      all();
    });
    window.addEventListener('afterprint', route);
    route();
  }

  function start() {
    pager();
    if (document.fonts && document.fonts.ready) { document.fonts.ready.then(all); } else { all(); }
  }
  if (document.readyState === 'loading') { document.addEventListener('DOMContentLoaded', start); } else { start(); }
})();
