<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Machines – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="page-header">
      <h1>🚜 Available Machinery
        <c:if test="${not empty category && category != 'ALL'}">
          <span style="font-size:1rem;font-weight:400;opacity:.8;">— ${category}</span>
        </c:if>
      </h1>
      <p>Browse verified machinery. Filter by category, type or location.</p>
    </div>

    <!-- Category tabs -->
    <div style="display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:1.2rem;">
      <a href="${pageContext.request.contextPath}/machines?action=list" class="btn ${empty category || category=='ALL' ? 'btn-primary' : 'btn-outline'} btn-sm">🌐 All</a>
      <a href="${pageContext.request.contextPath}/machines?action=list&category=AGRICULTURE" class="btn ${category=='AGRICULTURE' ? 'btn-primary' : 'btn-outline'} btn-sm">🌾 Agriculture</a>
      <a href="${pageContext.request.contextPath}/machines?action=list&category=CONSTRUCTION" class="btn ${category=='CONSTRUCTION' ? 'btn-primary' : 'btn-outline'} btn-sm">🏗️ Construction</a>
      <a href="${pageContext.request.contextPath}/machines?action=list&category=OTHERS" class="btn ${category=='OTHERS' ? 'btn-primary' : 'btn-outline'} btn-sm">⚙️ Others</a>
    </div>

    <form method="get" action="${pageContext.request.contextPath}/machines" class="search-bar">
      <input type="hidden" name="action" value="list">
      <c:if test="${not empty category}"><input type="hidden" name="category" value="${category}"></c:if>
      <div class="form-group"><label>Machine Type / Name</label><input type="text" name="keyword" class="form-control" placeholder="e.g. Tractor, Harvester..." value="${keyword}"></div>
      <div class="form-group"><label>Location</label><input type="text" id="machine-loc" name="location" class="form-control" placeholder="e.g. Hyderabad" value="${location}"></div>
      <button type="submit" class="btn btn-primary">Search</button>
      <a href="${pageContext.request.contextPath}/machines?action=list" class="btn btn-outline">Reset</a>
      <button type="button" class="btn btn-outline" onclick="fillMyLocation('machine-loc')" title="Detect my city via GPS">📍 Use My Location</button>
      <button type="button" class="btn" style="background:#1565c0;color:#fff;" onclick="gotoNearbyMachines()" title="Find nearest machines on map">🗺️ Near Me</button>
      <a href="${pageContext.request.contextPath}/nearby?type=MACHINE" class="btn" style="background:#1565c0;color:#fff;">🗺️ Map View</a>
    </form>
    <script>
    function fillMyLocation(inputId) {
      var btn = event.target; btn.disabled = true; btn.textContent = '⏳ Detecting…';
      if (!navigator.geolocation) { alert('Geolocation not supported'); btn.disabled=false; btn.textContent='📍 Use My Location'; return; }
      navigator.geolocation.getCurrentPosition(function(pos) {
        fetch('https://nominatim.openstreetmap.org/reverse?lat='+pos.coords.latitude+'&lon='+pos.coords.longitude+'&format=json')
          .then(function(r){ return r.json(); })
          .then(function(d){
            var city = d.address.city || d.address.town || d.address.village || d.address.county || '';
            document.getElementById(inputId).value = city;
            btn.disabled=false; btn.textContent='📍 Use My Location';
          }).catch(function(){ btn.disabled=false; btn.textContent='📍 Use My Location'; });
      }, function(){ alert('Could not get location.'); btn.disabled=false; btn.textContent='📍 Use My Location'; });
    }
    function gotoNearbyMachines() {
      var btn = event.target; btn.disabled = true; btn.textContent = '⏳ Locating…';
      if (!navigator.geolocation) { alert('Geolocation not supported'); btn.disabled=false; btn.textContent='🗺️ Near Me'; return; }
      navigator.geolocation.getCurrentPosition(function(pos) {
        window.location.href = '${pageContext.request.contextPath}/nearby?type=MACHINE&autolocate=1';
      }, function(){ alert('Could not get location.'); btn.disabled=false; btn.textContent='🗺️ Near Me'; },
      { enableHighAccuracy: true, timeout: 10000 });
    }
    </script>

    <div class="flex-between mb-2">
      <span style="color:var(--muted);font-size:.9rem;">${machines.size()} machine(s) found</span>
      <c:if test="${sessionScope.userType eq 'OWNER'}">
        <a href="${pageContext.request.contextPath}/machines?action=add" class="btn btn-gold">+ Add Machine</a>
      </c:if>
    </div>

    <c:choose>
      <c:when test="${empty machines}">
        <div class="empty-state"><div class="icon">🔍</div><p>No machines found. Try a different search or category.</p></div>
      </c:when>
      <c:otherwise>
        <div class="grid-3">
          <c:forEach var="m" items="${machines}">
            <div class="item-card">
              <c:if test="${not empty m.imagePath}">
                <img src="${pageContext.request.contextPath}/${m.imagePath}" alt="${m.machineName}" style="width:100%;height:160px;object-fit:cover;">
              </c:if>
              <div class="item-card-header">
                <div>
                  <h3>${m.machineName}</h3>
                  <span class="type-badge">${m.machineType}</span>
                  <span class="type-badge" style="background:rgba(232,168,62,.3);margin-left:.3rem;">${m.category}</span>
                </div>
                <span class="badge badge-${m.availability.toLowerCase()}">${m.availability}</span>
              </div>
              <div class="item-card-body">
                <div class="meta-row">📍 ${m.location} &nbsp;|&nbsp; 👤 ${m.ownerName}</div>
                <div class="meta-row">📞 ${m.ownerPhone}</div>
                <div class="meta-row">
                  <span style="color:var(--gold);">
                    <c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${m.avgRating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach>
                  </span>
                  ${m.avgRating > 0 ? m.avgRating : 'No ratings'}
                  &nbsp;|&nbsp; 📦 Booked <strong>${m.bookingCount}</strong> time(s)
                </div>
                <div class="price-tag">₹${m.pricePerDay} <small>/ day</small></div>
              </div>
              <div class="item-card-footer">
                <a href="${pageContext.request.contextPath}/machines?action=view&id=${m.machineId}" class="btn btn-outline btn-sm">View Details</a>
                <c:if test="${sessionScope.userType eq 'CLIENT' and m.availability eq 'AVAILABLE'}">
                  <a href="${pageContext.request.contextPath}/bookings?action=form&type=MACHINE&refId=${m.machineId}" class="btn btn-primary btn-sm">Book Now</a>
                </c:if>
                <c:if test="${sessionScope.loggedUser.userId eq m.ownerId}">
                  <a href="${pageContext.request.contextPath}/machines?action=edit&id=${m.machineId}" class="btn btn-outline btn-sm">Edit</a>
                  <a href="${pageContext.request.contextPath}/machines?action=delete&id=${m.machineId}" class="btn btn-danger btn-sm" onclick="return confirm('Delete?')">Del</a>
                </c:if>
              </div>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>
  </div>
</div>
<script>
// Force reload if page is served from bfcache (browser back/forward cache)
// This ensures deleted DB records never reappear after SQL deletions
window.addEventListener('pageshow', function(e) {
  if (e.persisted) { window.location.reload(); }
});
</script>
<%@ include file="/WEB-INF/footer.jsp" %>
