// site-map.js: draws every map on a trip page. scripts/inline-site-map.sh puts it in the page.
// Contract: reference/site-layout-spec.md § Maps.
(function () {
  'use strict';
  // The one place the tile source is named. The style is read when the page is opened, and it
  // names its own tiles, so nothing dated is written here.
  var STYLE = 'https://tiles.openfreemap.org/styles/positron';
  var ATTRIBUTION = '<a href="https://openfreemap.org/">OpenFreeMap</a> ' +
    '<a href="https://openmaptiles.org/">© OpenMapTiles</a> ' +
    '<a href="https://www.openstreetmap.org/copyright">© OpenStreetMap contributors</a>';
  var COLOURS = { star: '#BC002D', food: '#C5973A', hotel: '#0F1117', night: '#6A1B9A', other: '#8A8078' };
  var ALTERNATIVE = '#0EA5E9';
  var LIVE_MAX = 6;       // a browser drops the oldest drawing surface past its own limit
  var WAIT_MS = 12000;    // when a map says its background is missing, and how often it asks again
  var STYLE_MS = 60000;   // how long one request for the style may take; a late answer is still used
  var NO_BACKGROUND = 'The map background did not load. Each stop\'s Map link still works.';
  var NO_MAP = 'The map could not be drawn here. Each stop\'s Map link still works.';
  var PLAIN = { version: 8, sources: {}, layers: [
    { id: 'plain', type: 'background', paint: { 'background-color': '#EEEDEA' } }] };

  var live = [], libraryOnce, styleOnce;

  function say(zone, text) {
    var note = zone.querySelector('.map-note');
    if (!note) {
      note = document.createElement('p');
      note.className = 'map-note';
      note.setAttribute('role', 'status');
      zone.appendChild(note);
    }
    note.textContent = text;
    note.hidden = !text;
  }

  async function unpack(id) {
    var bytes = Uint8Array.from(atob(document.getElementById(id).textContent.trim()),
      function (c) { return c.charCodeAt(0); });
    return new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).text();
  }

  function library() {
    return libraryOnce || (libraryOnce = Promise.all([unpack('tp-map-css'), unpack('tp-map-js')])
      .then(function (text) {
        var css = document.createElement('style'), js = document.createElement('script');
        css.textContent = text[0]; js.textContent = text[1];
        document.head.prepend(css); document.head.appendChild(js);
        if (!window.maplibregl) throw new Error('the map library did not start');
        return window.maplibregl;
      }));
  }

  // One request at a time, shared by every map. null where the style cannot be read or is not a
  // style, and then the next call asks again.
  function style() {
    return styleOnce || (styleOnce = fetch(STYLE, { signal: AbortSignal.timeout(STYLE_MS) })
      .then(function (r) { if (!r.ok) throw new Error('status ' + r.status); return r.json(); })
      .then(function (s) {
        if (s.version !== 8 || !s.sources || !s.layers) throw new Error('not a style');
        // The credit every map shows; a source's own wording gives way to it.
        Object.keys(s.sources).forEach(function (k) { s.sources[k].attribution = ATTRIBUTION; });
        return s;
      })
      .catch(function () { styleOnce = null; return null; }));
  }

  function wait() { return new Promise(function (done) { setTimeout(done, WAIT_MS, null); }); }

  function points(list) {
    return { type: 'FeatureCollection', features: list.map(function (p) {
      return { type: 'Feature', geometry: { type: 'Point', coordinates: [p.at[1], p.at[0]] },
        properties: { name: p.name, colour: COLOURS[p.type] || COLOURS.other } };
    }) };
  }

  function addPlan(gl, map, stops, others) {
    var circle = { 'circle-radius': 7, 'circle-stroke-width': 2, 'circle-stroke-color': '#FFFFFF' };
    map.addSource('tp-others', { type: 'geojson', data: points(others) });
    map.addSource('tp-stops', { type: 'geojson', data: points(stops) });
    if (stops.length > 1) {
      map.addSource('tp-route', { type: 'geojson', data: { type: 'Feature', properties: {},
        geometry: { type: 'LineString', coordinates: stops.map(function (p) { return [p.at[1], p.at[0]]; }) } } });
      map.addLayer({ id: 'tp-route', type: 'line', source: 'tp-route',
        paint: { 'line-color': '#BC002D', 'line-width': 2.5, 'line-dasharray': [2, 2] } });
    }
    map.addLayer({ id: 'tp-others', type: 'circle', source: 'tp-others',
      paint: Object.assign({ 'circle-color': ALTERNATIVE }, circle) });
    map.addLayer({ id: 'tp-stops', type: 'circle', source: 'tp-stops',
      paint: Object.assign({ 'circle-color': ['get', 'colour'] }, circle) });
    if (map.tpAsked) return;   // the style can come later, and the map is asked for a name once
    map.tpAsked = true;
    ['tp-others', 'tp-stops'].forEach(function (id) {
      map.on('click', id, function (e) {
        new gl.Popup().setLngLat(e.features[0].geometry.coordinates)
          .setText(e.features[0].properties.name).addTo(map);
      });
    });
  }

  // The background counts as loaded only when something of it is drawn, so an answer that is not a
  // tile, however it is labelled, is caught here with the unreachable ones. Until then the map that
  // stands asks again, so the reader keeps their place and any stop's name they have open.
  function watchBackground(zone, map, sources) {
    var next = 0;
    function drawn() {
      return map.queryRenderedFeatures().some(function (f) { return f.source in sources; });
    }
    function check() {
      if (zone.tpMap !== map) return;
      var ok = drawn();
      say(zone, ok ? '' : NO_BACKGROUND);
      if (!ok && !next) next = setTimeout(ask, WAIT_MS);
    }
    function ask() {
      next = 0;
      // areTilesLoaded is false while an answer is still on its way, and a late one is still used.
      if (zone.tpMap === map && zone.tpSeen && map.areTilesLoaded() && !drawn()) {
        Object.keys(sources).forEach(function (k) {
          var source = map.getSource(k), from = sources[k];
          if (source && from.url) source.setUrl(from.url); else if (source && from.tiles) source.setTiles(from.tiles);
        });
      }
      check();
    }
    map.on('idle', check);
    setTimeout(check, WAIT_MS);
  }

  function putAway(zone) {
    live = live.filter(function (z) { return z !== zone; });
    if (zone.tpMap) { zone.tpMap.remove(); zone.tpMap = null; say(zone, ''); }
  }

  async function draw(zone) {
    if (zone.tpBusy || (zone.tpMap && !zone.tpPlain)) return;
    zone.tpBusy = true;
    try {
      var data = JSON.parse(zone.querySelector('.map-data').textContent);
      var stops = data.stops || [], others = data.others || [], all = stops.concat(others);
      if (!all.length) throw new Error('no points');
      var ready = await Promise.all([library(), Promise.race([style(), wait()])]), gl = ready[0], base = ready[1];
      if (!zone.tpSeen) return;   // it left the screen meanwhile, and is drawn when it returns
      // On a plain background, keep waiting for a style still on its way, or ask again for one that
      // failed, and draw afresh when it answers.
      if (!base && !zone.tpRetry) {
        zone.tpRetry = setTimeout(function () { zone.tpRetry = 0; if (zone.tpSeen) draw(zone); }, styleOnce ? 0 : WAIT_MS);
      }
      if (zone.tpMap) {
        if (!base) return;
        zone.tpPlain = false; say(zone, '');
        zone.tpMap.setStyle(base, { diff: false }); watchBackground(zone, zone.tpMap, base.sources);
        return;
      }
      var bounds = new gl.LngLatBounds();
      all.forEach(function (p) { bounds.extend([p.at[1], p.at[0]]); });
      var spare = live.length >= LIVE_MAX && live.find(function (z) { return !z.tpSeen; });
      if (spare) putAway(spare);
      var map = new gl.Map({ container: zone.querySelector('.map-canvas'), style: base || PLAIN,
        bounds: bounds, fitBoundsOptions: { padding: { top: 68, right: 36, bottom: 36, left: 36 }, maxZoom: 15 }, cooperativeGestures: true,
        dragRotate: false, pitchWithRotate: false, attributionControl: false });
      zone.tpMap = map; zone.tpPlain = !base; live.push(zone);
      map.addControl(new gl.AttributionControl({ compact: false }));
      map.addControl(new gl.NavigationControl({ showCompass: false }), 'top-right');
      map.touchZoomRotate.disableRotation();
      map.getCanvas().setAttribute('aria-label', data.label || 'Map');
      map.on('error', function () { /* read by watchBackground, so one bad tile says nothing */ });
      map.on('style.load', function () { addPlan(gl, map, stops, others); });
      if (base) { say(zone, ''); watchBackground(zone, map, base.sources); } else say(zone, NO_BACKGROUND);
    } catch (e) {
      putAway(zone);
      say(zone, NO_MAP);
    } finally { zone.tpBusy = false; }
  }

  var seen = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      e.target.tpSeen = e.isIntersecting;
      // A map on a phone is hidden until its button is pressed, and has no size while hidden.
      if (e.isIntersecting) { if (e.target.tpMap) e.target.tpMap.resize(); draw(e.target); }
    });
  }, { rootMargin: '200px' });
  document.querySelectorAll('.map-zone').forEach(function (zone) {
    if (zone.querySelector('.map-data') && zone.querySelector('.map-canvas')) seen.observe(zone);
  });
})();
