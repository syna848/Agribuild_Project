<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Near Me – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<!-- Leaflet CSS -->
<link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>
<style>
  #map { width:100%; height:420px; border-radius:12px; border:2px solid var(--green-main,#0D6E5E); margin-bottom:1.5rem; }
  .nb-toolbar { display:flex; gap:.6rem; flex-wrap:wrap; align-items:center; margin-bottom:1rem; }
  .nb-toolbar select, .nb-toolbar input[type=range] { border:1px solid #ccc; border-radius:6px; padding:.35rem .6rem; font-size:.9rem; }
  .nb-toolbar label { font-size:.85rem; color:var(--muted,#666); }
  #nb-status { font-size:.85rem; color:var(--muted,#666); margin-bottom:.8rem; min-height:1.2em; }
  .nb-grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(270px,1fr)); gap:1rem; }
  .nb-card { background:#fff; border-radius:10px; border:1px solid #e0e0e0; overflow:hidden;
             box-shadow:0 2px 6px rgba(0,0,0,.07); transition:box-shadow .2s; }
  .nb-card:hover { box-shadow:0 4px 14px rgba(0,0,0,.13); }
  .nb-card-img { width:100%; height:120px; object-fit:cover; background:#f0f0f0; display:flex;
                 align-items:center; justify-content:center; font-size:2.5rem; }
  .nb-card-body { padding:.8rem 1rem; }
  .nb-card-title { font-size:1rem; font-weight:600; margin:0 0 .2rem; color:var(--green-dark,#1A3C34); }
  .nb-card-sub { font-size:.78rem; color:var(--muted,#666); margin-bottom:.4rem; }
  .nb-card-meta { font-size:.82rem; margin-bottom:.3rem; }
  .nb-badge { display:inline-block; padding:.15rem .5rem; border-radius:20px; font-size:.72rem; font-weight:600;
              background:#e8f5e9; color:#2e7d32; margin-right:.3rem; }
  .nb-badge.worker  { background:#fff3e0; color:#e65100; }
  .nb-badge.dist    { background:#e3f2fd; color:#1565c0; }
  .nb-price { font-size:1rem; font-weight:700; color:var(--green-main,#0D6E5E); margin:.4rem 0; }
  .nb-card-footer { padding:.6rem 1rem; border-top:1px solid #f0f0f0; display:flex; gap:.5rem; flex-wrap:wrap; }
  .nb-empty { text-align:center; padding:3rem 1rem; color:var(--muted,#888); }
  .nb-empty .icon { font-size:3rem; margin-bottom:.5rem; }
  .nb-section-title { font-size:1rem; font-weight:600; color:var(--green-dark,#1A3C34);
                      margin:1.2rem 0 .6rem; border-bottom:2px solid var(--green-main,#0D6E5E); padding-bottom:.3rem; }
  .leaflet-popup-content { font-size:.85rem; line-height:1.5; min-width:160px; }
  .leaflet-popup-content strong { color:var(--green-dark,#1A3C34); }
  #radius-val { font-weight:600; color:var(--green-main,#0D6E5E); min-width:2.5rem; display:inline-block; }
  .locate-btn { display:flex; align-items:center; gap:.4rem; }
</style>

<div class="page-wrap">
  <div class="container">

    <div class="page-header" id="page-header-area">
      <h1 id="page-title">📍 Near Me</h1>
      <p id="page-subtitle">Find available machines &amp; workers closest to your current location.</p>
    </div>

    <!-- Toolbar -->
    <div class="nb-toolbar">
      <button id="btn-locate" class="btn btn-primary locate-btn" onclick="locateMe()">
        <svg width="16" height="16" viewBox="0 0 24 24" fill="white"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5s1.12-2.5 2.5-2.5 2.5 1.12 2.5 2.5-1.12 2.5-2.5 2.5z"/></svg>
        Detect My Location
      </button>

      <div>
        <label>Show&nbsp;</label>
        <select id="filter-type" onchange="applyFilters()">
          <option value="ALL">All (Machines &amp; Workers)</option>
          <option value="MACHINE">Machines only</option>
          <option value="WORKER">Workers only</option>
        </select>
      </div>

      <div id="radius-control" style="display:flex;align-items:center;gap:.4rem;">
        <label>Radius:&nbsp;<span id="radius-val">50</span>&nbsp;km</label>
        <input type="range" id="filter-radius" min="5" max="200" step="5" value="50"
               oninput="document.getElementById('radius-val').textContent=this.value"
               onchange="applyFilters()">
      </div>

      <div>
        <label>Category&nbsp;</label>
        <select id="filter-cat" onchange="applyFilters()">
          <option value="ALL">All</option>
          <option value="AGRICULTURE">🌾 Agriculture</option>
          <option value="CONSTRUCTION">🏗️ Construction</option>
          <option value="OTHERS">⚙️ Others</option>
        </select>
      </div>
    </div>

    <div id="nb-status">Click "Detect My Location" to get started.</div>

    <!-- Map -->
    <div id="map"></div>

    <!-- Results -->
    <div id="nb-results"></div>

  </div>
</div>

<!-- Leaflet JS -->
<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
<script>
(function () {
  // ── State ──────────────────────────────────────────────────────────────────
  var map, userMarker, userCircle;
  var machineMarkers = [], workerMarkers = [];
  var currentLat = null, currentLng = null;
  var allMachines = [], allWorkers = [];
  var ctx = '${pageContext.request.contextPath}';

  // ── Icons ──────────────────────────────────────────────────────────────────
  var machineIcon = L.divIcon({ className:'', iconSize:[32,32], iconAnchor:[16,32], popupAnchor:[0,-34],
    html:'<div style="background:#0D6E5E;width:32px;height:32px;border-radius:50% 50% 50% 0;transform:rotate(-45deg);border:3px solid #fff;box-shadow:0 2px 6px rgba(0,0,0,.4);display:flex;align-items:center;justify-content:center;"><span style="transform:rotate(45deg);font-size:14px;">🚜</span></div>' });

  var workerIcon = L.divIcon({ className:'', iconSize:[32,32], iconAnchor:[16,32], popupAnchor:[0,-34],
    html:'<div style="background:#E8A83E;width:32px;height:32px;border-radius:50% 50% 50% 0;transform:rotate(-45deg);border:3px solid #fff;box-shadow:0 2px 6px rgba(0,0,0,.4);display:flex;align-items:center;justify-content:center;"><span style="transform:rotate(45deg);font-size:14px;">👷</span></div>' });

  var userIcon = L.divIcon({ className:'', iconSize:[20,20], iconAnchor:[10,10],
    html:'<div style="background:#2196F3;width:20px;height:20px;border-radius:50%;border:3px solid #fff;box-shadow:0 2px 6px rgba(0,0,0,.5);"></div>' });

  // ── Map init ───────────────────────────────────────────────────────────────
  function initMap(lat, lng) {
    if (!map) {
      map = L.map('map').setView([lat, lng], 11);
      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
        maxZoom: 18
      }).addTo(map);
    } else {
      map.setView([lat, lng], 11);
    }
    // User marker
    if (userMarker) { map.removeLayer(userMarker); map.removeLayer(userCircle); }
    userMarker = L.marker([lat, lng], { icon: userIcon }).addTo(map)
                  .bindPopup('<strong>📍 You are here</strong>');
    var radius = parseFloat(document.getElementById('filter-radius').value) * 1000;
    userCircle = L.circle([lat, lng], { radius: radius, color:'#2196F3', fillOpacity:.08, weight:1.5 }).addTo(map);
  }

  function updateCircle() {
    if (!map || !userCircle || currentLat === null) return;
    var radius = parseFloat(document.getElementById('filter-radius').value) * 1000;
    userCircle.setRadius(radius);
  }

  // ── Fetch ALL (map view mode) ──────────────────────────────────────────────
  function fetchAll() {
    var type = document.getElementById('filter-type').value;
    setStatus('🔍 Loading all available machines &amp; workers…');
    var url = ctx + '/nearby?lat=' + currentLat + '&lng=' + currentLng + '&radius=99999&type=' + type + '&showall=1';
    fetch(url)
      .then(function(r){ return r.json(); })
      .then(function(data){
        allMachines = data.machines || [];
        allWorkers  = data.workers  || [];
        renderAll();
        setStatus('✅ Showing all <strong>' + allMachines.length + ' machine(s)</strong> and <strong>' + allWorkers.length + ' worker(s)</strong> listed on the platform.');
      })
      .catch(function(e){ setStatus('❌ Error: ' + e.message); });
  }

  // ── Locate ─────────────────────────────────────────────────────────────────
  window.locateMe = function () {
    setStatus('⏳ Detecting your location…');
    document.getElementById('btn-locate').disabled = true;
    if (!navigator.geolocation) {
      setStatus('❌ Geolocation is not supported by your browser.');
      document.getElementById('btn-locate').disabled = false;
      return;
    }
    navigator.geolocation.getCurrentPosition(
      function (pos) {
        currentLat = pos.coords.latitude;
        currentLng = pos.coords.longitude;
        initMap(currentLat, currentLng);
        document.getElementById('btn-locate').disabled = false;
        var sp = new URLSearchParams(window.location.search);
        if (sp.get('showall') === '1') {
          fetchAll();
        } else {
          fetchNearby();
        }
      },
      function (err) {
        setStatus('❌ Could not get location: ' + err.message);
        document.getElementById('btn-locate').disabled = false;
      },
      { enableHighAccuracy: true, timeout: 10000 }
    );
  };

  // ── Fetch ──────────────────────────────────────────────────────────────────
  window.applyFilters = function () {
    updateCircle();
    if (currentLat === null) return;
    var sp = new URLSearchParams(window.location.search);
    if (sp.get('showall') === '1') { fetchAll(); } else { fetchNearby(); }
  };

  function fetchNearby() {
    var type   = document.getElementById('filter-type').value;
    var radius = document.getElementById('filter-radius').value;
    setStatus('🔍 Searching within ' + radius + ' km…');
    var url = ctx + '/nearby?lat=' + currentLat + '&lng=' + currentLng
              + '&radius=' + radius + '&type=' + type;
    fetch(url)
      .then(function(r){ return r.json(); })
      .then(function(data){
        allMachines = data.machines || [];
        allWorkers  = data.workers  || [];
        renderAll();
      })
      .catch(function(e){ setStatus('❌ Error: ' + e.message); });
  }

  // ── Render ─────────────────────────────────────────────────────────────────
  function renderAll() {
    var catFilter = document.getElementById('filter-cat').value;

    var machines = catFilter === 'ALL' ? allMachines
                 : allMachines.filter(function(m){ return m.category === catFilter; });
    var workers  = catFilter === 'ALL' ? allWorkers
                 : allWorkers.filter(function(w){ return w.category === catFilter; });

    // Clear old markers
    machineMarkers.forEach(function(mk){ map.removeLayer(mk); });
    workerMarkers.forEach(function(mk){ map.removeLayer(mk); });
    machineMarkers = []; workerMarkers = [];

    // Add markers
    machines.forEach(function(m){
      var mk = L.marker([m.lat, m.lng], { icon: machineIcon }).addTo(map)
               .bindPopup(popupHtml(m));
      machineMarkers.push(mk);
    });
    workers.forEach(function(w){
      var mk = L.marker([w.lat, w.lng], { icon: workerIcon }).addTo(map)
               .bindPopup(popupHtml(w));
      workerMarkers.push(mk);
    });

    var total = machines.length + workers.length;
    setStatus('✅ Found <strong>' + machines.length + ' machine(s)</strong> and <strong>'
              + workers.length + ' worker(s)</strong> within '
              + document.getElementById('filter-radius').value + ' km.');

    // Render cards
    var html = '';
    if (total === 0) {
      html = '<div class="nb-empty"><div class="icon">🔍</div><p>No results nearby. Try increasing the radius or changing category.</p></div>';
    } else {
      if (machines.length > 0) {
        html += '<div class="nb-section-title">🚜 Nearby Machines (' + machines.length + ')</div>';
        html += '<div class="nb-grid">';
        machines.forEach(function(m){ html += machineCard(m); });
        html += '</div>';
      }
      if (workers.length > 0) {
        html += '<div class="nb-section-title">👷 Nearby Workers (' + workers.length + ')</div>';
        html += '<div class="nb-grid">';
        workers.forEach(function(w){ html += workerCard(w); });
        html += '</div>';
      }
    }
    document.getElementById('nb-results').innerHTML = html;
  }

  function popupHtml(item) {
    var stars = '';
    for (var i=1; i<=5; i++) stars += (item.avgRating >= i ? '★' : '☆');
    return '<strong>' + esc(item.name) + '</strong><br>'
         + '📍 ' + esc(item.location) + '<br>'
         + '📏 ' + item.distanceKm + ' km away<br>'
         + '₹' + item.price + ' / day<br>'
         + '<span style="color:#E8A83E;">' + stars + '</span><br>'
         + '<a href="' + item.detailUrl + '" style="color:#0D6E5E;font-weight:600;">View Details →</a>';
  }

  function machineCard(m) {
    var imgHtml = m.imgUrl
      ? '<img src="' + m.imgUrl + '" alt="" class="nb-card-img">'
      : '<div class="nb-card-img">🚜</div>';
    var stars = starsHtml(m.avgRating);
    var bookBtn = '<a href="' + m.bookingUrl + '" class="btn btn-primary btn-sm">Book Now</a>';
    return '<div class="nb-card">'
      + imgHtml
      + '<div class="nb-card-body">'
      + '<div class="nb-card-title">' + esc(m.name) + '</div>'
      + '<div class="nb-card-sub">' + esc(m.subType) + '</div>'
      + '<div><span class="nb-badge">' + esc(m.category) + '</span>'
      + '<span class="nb-badge dist">📏 ' + m.distanceKm + ' km</span></div>'
      + '<div class="nb-card-meta" style="margin-top:.4rem;">📍 ' + esc(m.location) + '</div>'
      + '<div class="nb-card-meta">👤 ' + esc(m.ownerName) + ' &nbsp;|&nbsp; 📞 ' + esc(m.ownerPhone) + '</div>'
      + '<div class="nb-card-meta">' + stars + ' &nbsp;|&nbsp; 📦 ' + m.bookingCount + ' booking(s)</div>'
      + '<div class="nb-price">₹' + m.price + ' <small>/ day</small></div>'
      + '</div>'
      + '<div class="nb-card-footer">'
      + '<a href="' + m.detailUrl + '" class="btn btn-outline btn-sm">Details</a>'
      + (m.availability === 'AVAILABLE' ? bookBtn : '')
      + '</div></div>';
  }

  function workerCard(w) {
    var imgHtml = w.imgUrl
      ? '<img src="' + w.imgUrl + '" alt="" style="width:100%;height:120px;object-fit:cover;background:#f0f0f0;">'
      : '<div class="nb-card-img">👷</div>';
    var stars = starsHtml(w.avgRating);
    var bookBtn = '<a href="' + w.bookingUrl + '" class="btn btn-primary btn-sm">Hire Now</a>';
    return '<div class="nb-card">'
      + imgHtml
      + '<div class="nb-card-body">'
      + '<div class="nb-card-title">' + esc(w.name) + '</div>'
      + '<div class="nb-card-sub">🔧 ' + esc(w.subType) + '</div>'
      + '<div><span class="nb-badge worker">' + esc(w.category) + '</span>'
      + '<span class="nb-badge dist">📏 ' + w.distanceKm + ' km</span></div>'
      + '<div class="nb-card-meta" style="margin-top:.4rem;">📍 ' + esc(w.location) + ' &nbsp;|&nbsp; 🏆 ' + w.experienceYrs + ' yrs exp</div>'
      + '<div class="nb-card-meta">' + stars + ' &nbsp;|&nbsp; 📦 Hired ' + w.bookingCount + ' time(s)</div>'
      + '<div class="nb-price">₹' + w.price + ' <small>/ day</small></div>'
      + '</div>'
      + '<div class="nb-card-footer">'
      + '<a href="' + w.detailUrl + '" class="btn btn-outline btn-sm">Profile</a>'
      + (w.availability === 'AVAILABLE' ? bookBtn : '')
      + '</div></div>';
  }

  function starsHtml(rating) {
    var s = '<span style="color:#E8A83E;">';
    for (var i=1; i<=5; i++) s += (rating >= i ? '★' : '☆');
    return s + '</span> ' + (rating > 0 ? rating : 'No ratings');
  }

  function esc(str) {
    if (!str) return '';
    return String(str).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
  }

  function setStatus(html) {
    document.getElementById('nb-status').innerHTML = html;
  }

  // Init default map view centred on Hyderabad
  document.addEventListener('DOMContentLoaded', function(){
    initMap(17.385, 78.4867);



    var initParams = new URLSearchParams(window.location.search);
    if (initParams.get('showall') === '1') {
      // Update page UI for Map View mode
      document.getElementById('page-title').innerHTML = '🗺️ Map View';
      document.getElementById('page-subtitle').textContent = 'All listed machines & workers on the platform — browse everything available.';
      document.getElementById('radius-control').style.display = 'none';
      document.getElementById('btn-locate').title = 'Detect location to see distances from you';
      setStatus('🗺️ <strong>Map View</strong> — showing all listed machines &amp; workers. Click <strong>Detect My Location</strong> to also see distances from you.');
      // Auto-load all items using a center point (actual distances shown after locate)
      currentLat = 17.385; currentLng = 78.4867;
      fetchAll();
    } else {
      setStatus('📍 Click <strong>Detect My Location</strong> to find nearby machines &amp; workers.');
    }

    // Pre-select type filter from URL param (e.g. ?type=WORKER or ?type=MACHINE)
    var typeParam = initParams.get('type');
    if (typeParam && (typeParam === 'WORKER' || typeParam === 'MACHINE')) {
      var sel = document.getElementById('filter-type');
      if (sel) sel.value = typeParam;
    }

    // Auto-trigger location detect if coming from search page "Near Me" button
    if (initParams.get('autolocate') === '1') {
      setTimeout(function(){ window.locateMe(); }, 400);
    }
  });
})();
</script>

<script>
window.addEventListener('pageshow', function(e) {
  if (e.persisted) { window.location.reload(); }
});
</script>
<%@ include file="/WEB-INF/footer.jsp" %>
