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
  var WAIT_MS = 12000;    // how long a map waits for its background before it says so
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

  // null where the style cannot be read or is not a style; draw asks again.
  function style() {
    return styleOnce || (styleOnce = fetch(STYLE, { signal: AbortSignal.timeout(WAIT_MS) })
      .then(function (r) { if (!r.ok) throw new Error('status ' + r.status); return r.json(); })
      .then(function (s) {
        if (s.version !== 8 || !s.sources || !s.layers) throw new Error('not a style');
        // The credit every map shows; a source's own wording gives way to it.
        Object.keys(s.sources).forEach(function (k) { s.sources[k].attribution = ATTRIBUTION; });
        return s;
      })
      .catch(function () { styleOnce = null; return null; }));
  }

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
    ['tp-others', 'tp-stops'].forEach(function (id) {
      map.on('click', id, function (e) {
        new gl.Popup().setLngLat(e.features[0].geometry.coordinates)
          .setText(e.features[0].properties.name).addTo(map);
      });
    });
  }

  // The background counts as loaded only when something of it is drawn, so an answer that is not a
  // tile, however it is labelled, is caught here with the unreachable ones.
  function watchBackground(zone, map, sources) {
    function drawn() {
      return map.queryRenderedFeatures().some(function (f) { return sources.indexOf(f.source) >= 0; });
    }
    function check() { if (zone.tpMap === map) say(zone, drawn() ? '' : NO_BACKGROUND); }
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
      var ready = await Promise.all([library(), style()]), gl = ready[0], base = ready[1];
      // On a plain background, ask for the style again while in view, and draw afresh when it answers.
      if (!base && !zone.tpRetry) {
        zone.tpRetry = setTimeout(function () { zone.tpRetry = 0; if (zone.tpSeen) draw(zone); }, WAIT_MS);
      }
      if (zone.tpMap) { if (!base) return; putAway(zone); }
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
      if (base) { say(zone, ''); watchBackground(zone, map, Object.keys(base.sources)); } else say(zone, NO_BACKGROUND);
    } catch (e) {
      putAway(zone);
      say(zone, NO_MAP);
    } finally { zone.tpBusy = false; }
  }

  var seen = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      e.target.tpSeen = e.isIntersecting;
      if (e.isIntersecting) draw(e.target);
    });
  }, { rootMargin: '200px' });
  document.querySelectorAll('.map-zone').forEach(function (zone) {
    if (zone.querySelector('.map-data') && zone.querySelector('.map-canvas')) seen.observe(zone);
  });
})();
