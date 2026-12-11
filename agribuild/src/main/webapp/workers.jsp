<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Workers – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="page-header">
      <h1>👷 Skilled Workers
        <c:if test="${not empty category && category != 'ALL'}">
          <span style="font-size:1rem;font-weight:400;opacity:.8;">— ${category}</span>
        </c:if>
      </h1>
      <p>Find experienced workers by category, skill or location.</p>
    </div>

    <!-- Category tabs -->
    <div style="display:flex;gap:.5rem;flex-wrap:wrap;margin-bottom:1.2rem;">
      <a href="${pageContext.request.contextPath}/workers?action=list" class="btn ${empty category || category=='ALL' ? 'btn-primary' : 'btn-outline'} btn-sm">🌐 All</a>
      <a href="${pageContext.request.contextPath}/workers?action=list&category=AGRICULTURE" class="btn ${category=='AGRICULTURE' ? 'btn-primary' : 'btn-outline'} btn-sm">🌾 Agriculture</a>
      <a href="${pageContext.request.contextPath}/workers?action=list&category=CONSTRUCTION" class="btn ${category=='CONSTRUCTION' ? 'btn-primary' : 'btn-outline'} btn-sm">🏗️ Construction</a>
      <a href="${pageContext.request.contextPath}/workers?action=list&category=OTHERS" class="btn ${category=='OTHERS' ? 'btn-primary' : 'btn-outline'} btn-sm">⚙️ Others</a>
    </div>

    <form method="get" action="${pageContext.request.contextPath}/workers" class="search-bar">
      <input type="hidden" name="action" value="list">
      <c:if test="${not empty category}"><input type="hidden" name="category" value="${category}"></c:if>
      <div class="form-group"><label>Skill / Expertise</label><input type="text" name="skill" class="form-control" placeholder="e.g. Tractor Operator, Mason..." value="${skill}"></div>
      <div class="form-group"><label>Location</label><input type="text" id="worker-loc" name="location" class="form-control" placeholder="e.g. Rangareddy" value="${location}"></div>
      <button type="submit" class="btn btn-primary">Search</button>
      <a href="${pageContext.request.contextPath}/workers?action=list" class="btn btn-outline">Reset</a>
      <button type="button" class="btn btn-outline" onclick="fillWorkerLocation()" title="Detect my city via GPS">📍 Use My Location</button>
      <button type="button" class="btn" style="background:#1565c0;color:#fff;" onclick="gotoNearbyWorkers()" title="Find nearest workers on map">🗺️ Near Me</button>
      <a href="${pageContext.request.contextPath}/nearby?type=WORKER" class="btn" style="background:#1565c0;color:#fff;">🗺️ Map View</a>
    </form>
    <script>
    function fillWorkerLocation() {
      var btn = event.target; btn.disabled = true; btn.textContent = '⏳ Detecting…';
      if (!navigator.geolocation) { alert('Geolocation not supported'); btn.disabled=false; btn.textContent='📍 Use My Location'; return; }
      navigator.geolocation.getCurrentPosition(function(pos) {
        fetch('https://nominatim.openstreetmap.org/reverse?lat='+pos.coords.latitude+'&lon='+pos.coords.longitude+'&format=json')
          .then(function(r){ return r.json(); })
          .then(function(d){
            var city = d.address.city || d.address.town || d.address.village || d.address.county || '';
            document.getElementById('worker-loc').value = city;
            btn.disabled=false; btn.textContent='📍 Use My Location';
          }).catch(function(){ btn.disabled=false; btn.textContent='📍 Use My Location'; });
      }, function(){ alert('Could not get location.'); btn.disabled=false; btn.textContent='📍 Use My Location'; });
    }
    function gotoNearbyWorkers() {
      var btn = event.target; btn.disabled = true; btn.textContent = '⏳ Locating…';
      if (!navigator.geolocation) { alert('Geolocation not supported'); btn.disabled=false; btn.textContent='🗺️ Near Me'; return; }
      navigator.geolocation.getCurrentPosition(function(pos) {
        window.location.href = '${pageContext.request.contextPath}/nearby?type=WORKER&autolocate=1';
      }, function(){ alert('Could not get location.'); btn.disabled=false; btn.textContent='🗺️ Near Me'; },
      { enableHighAccuracy: true, timeout: 10000 });
    }
    </script>

    <div class="flex-between mb-2">
      <span style="color:var(--muted);font-size:.9rem;">${workers.size()} worker(s) found</span>
      <c:if test="${sessionScope.userType eq 'WORKER'}">
        <a href="${pageContext.request.contextPath}/workers?action=profile" class="btn btn-gold">Update My Profile</a>
      </c:if>
    </div>

    <c:choose>
      <c:when test="${empty workers}">
        <div class="empty-state"><div class="icon">🔍</div><p>No workers found. Try a different search or category.</p></div>
      </c:when>
      <c:otherwise>
        <div class="grid-3">
          <c:forEach var="w" items="${workers}">
            <div class="item-card">
              <c:if test="${not empty w.imagePath}">
                <div style="text-align:center;padding:.8rem .8rem 0;">
                  <img src="${pageContext.request.contextPath}/${w.imagePath}" alt="${w.fullName}" style="width:80px;height:80px;border-radius:50%;object-fit:cover;border:3px solid var(--green-main);">
                </div>
              </c:if>
              <div class="item-card-header">
                <div>
                  <h3>${w.fullName}</h3>
                  <span class="type-badge">${w.category}</span>
                </div>
                <span class="badge badge-${w.availability.toLowerCase()}">${w.availability}</span>
              </div>
              <div class="item-card-body">
                <div class="meta-row">🔧 ${w.skill}</div>
                <div class="meta-row">📍 ${w.location} &nbsp;|&nbsp; 🏆 ${w.experienceYrs} yrs</div>
                <div class="meta-row">
                  <span style="color:var(--gold);">
                    <c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${w.avgRating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach>
                  </span>
                  ${w.avgRating > 0 ? w.avgRating : 'No ratings'}
                  &nbsp;|&nbsp; 📦 Hired <strong>${w.bookingCount}</strong> time(s)
                </div>
                <div class="price-tag">₹${w.pricePerDay} <small>/ day</small></div>
              </div>
              <div class="item-card-footer">
                <a href="${pageContext.request.contextPath}/workers?action=view&id=${w.workerId}" class="btn btn-outline btn-sm">View Profile</a>
                <c:if test="${sessionScope.userType eq 'CLIENT' and w.availability eq 'AVAILABLE'}">
                  <a href="${pageContext.request.contextPath}/bookings?action=form&type=WORKER&refId=${w.workerId}" class="btn btn-primary btn-sm">Hire Now</a>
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
