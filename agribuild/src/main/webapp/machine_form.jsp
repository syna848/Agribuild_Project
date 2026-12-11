<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="pageTitle" value="${empty machine ? 'Add Machine' : 'Edit Machine'} – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>
<div class="page-wrap"><div class="container"><div class="form-wrap" style="max-width:600px;">
  <h2 class="form-title">${empty machine ? '➕ Add Machine Listing' : '✏️ Edit Machine'}</h2>
  <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>
  <form action="${pageContext.request.contextPath}/machines" method="post" enctype="multipart/form-data">
    <c:if test="${not empty machine}"><input type="hidden" name="machineId" value="${machine.machineId}"></c:if>
    <div class="form-group"><label>Machine Name</label>
      <input type="text" name="machineName" class="form-control" placeholder="e.g. Mahindra 575 Tractor" value="${machine.machineName}" required></div>
    <div class="form-row">
      <div class="form-group"><label>Machine Type</label>
        <select name="machineType" class="form-control" required>
          <option value="">-- Select Type --</option>
          <option value="Tractor" ${machine.machineType eq 'Tractor'?'selected':''}>Tractor</option>
          <option value="Harvester" ${machine.machineType eq 'Harvester'?'selected':''}>Harvester</option>
          <option value="Excavator" ${machine.machineType eq 'Excavator'?'selected':''}>Excavator</option>
          <option value="Bulldozer" ${machine.machineType eq 'Bulldozer'?'selected':''}>Bulldozer</option>
          <option value="Crane" ${machine.machineType eq 'Crane'?'selected':''}>Crane</option>
          <option value="Irrigation Pump" ${machine.machineType eq 'Irrigation Pump'?'selected':''}>Irrigation Pump</option>
          <option value="Rotavator" ${machine.machineType eq 'Rotavator'?'selected':''}>Rotavator</option>
          <option value="Plough" ${machine.machineType eq 'Plough'?'selected':''}>Plough</option>
          <option value="Loader" ${machine.machineType eq 'Loader'?'selected':''}>Loader</option>
          <option value="Other" ${machine.machineType eq 'Other'?'selected':''}>Other</option>
        </select></div>
      <div class="form-group"><label>Category</label>
        <select name="category" class="form-control" required>
          <option value="AGRICULTURE" ${machine.category eq 'AGRICULTURE'?'selected':''}>🌾 Agriculture</option>
          <option value="CONSTRUCTION" ${machine.category eq 'CONSTRUCTION'?'selected':''}>🏗️ Construction</option>
          <option value="OTHERS" ${machine.category eq 'OTHERS'?'selected':''}>⚙️ Others</option>
        </select></div>
    </div>
    <div class="form-row">
      <div class="form-group"><label>Price Per Day (₹)</label>
        <input type="number" name="pricePerDay" class="form-control" placeholder="e.g. 2500" value="${machine.pricePerDay}" min="1" step="0.01" required></div>
      <div class="form-group"><label>Location</label>
        <input type="text" name="location" class="form-control" placeholder="City / District" value="${machine.location}" required></div>
    </div>
    <!-- GPS Coordinates for Near Me feature -->
    <div class="form-row" style="align-items:flex-end;">
      <div class="form-group">
        <label>Latitude <span style="color:var(--muted);font-size:.78rem;">(for "Near Me" map)</span></label>
        <input type="number" id="mf-lat" name="latitude" class="form-control" placeholder="e.g. 17.3850" step="0.0000001" value="${machine.latitude}">
      </div>
      <div class="form-group">
        <label>Longitude</label>
        <input type="number" id="mf-lng" name="longitude" class="form-control" placeholder="e.g. 78.4867" step="0.0000001" value="${machine.longitude}">
      </div>
      <div class="form-group" style="flex:0 0 auto;">
        <label>&nbsp;</label>
        <button type="button" class="btn btn-outline btn-block" onclick="detectMachineGPS()" id="mf-gps-btn">📍 Detect GPS</button>
      </div>
    </div>
    <script>
    function detectMachineGPS() {
      var btn = document.getElementById('mf-gps-btn'); btn.disabled=true; btn.textContent='⏳ Detecting…';
      if (!navigator.geolocation) { alert('Geolocation not supported'); btn.disabled=false; btn.textContent='📍 Detect GPS'; return; }
      navigator.geolocation.getCurrentPosition(function(pos) {
        document.getElementById('mf-lat').value = pos.coords.latitude.toFixed(7);
        document.getElementById('mf-lng').value = pos.coords.longitude.toFixed(7);
        btn.disabled=false; btn.textContent='✅ Location Set';
      }, function(e){ alert('Could not get location: '+e.message); btn.disabled=false; btn.textContent='📍 Detect GPS'; });
    }
    </script>
    <div class="form-group"><label>Description</label>
      <textarea name="description" class="form-control" placeholder="Brief description...">${machine.description}</textarea></div>
    <div class="form-group">
      <label>Machine Photo <span style="color:var(--muted);font-size:.8rem;">(optional, max 5MB)</span></label>
      <c:if test="${not empty machine.imagePath}">
        <div style="margin-bottom:.5rem;">
          <img src="${pageContext.request.contextPath}/${machine.imagePath}" style="height:100px;border-radius:6px;object-fit:cover;border:1px solid var(--border);">
          <p style="font-size:.78rem;color:var(--muted);margin-top:.2rem;">Current photo. Upload new to replace.</p>
        </div>
      </c:if>
      <input type="file" name="machineImage" class="form-control" accept="image/*">
    </div>
    <c:if test="${not empty machine}">
      <div class="form-group"><label>Availability</label>
        <select name="availability" class="form-control">
          <option value="AVAILABLE" ${machine.availability eq 'AVAILABLE'?'selected':''}>Available</option>
          <option value="MAINTENANCE" ${machine.availability eq 'MAINTENANCE'?'selected':''}>Under Maintenance</option>
        </select></div>
    </c:if>
    <button type="submit" class="btn btn-primary btn-block mt-2">${empty machine ? 'Add Listing' : 'Save Changes'}</button>
    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline btn-block" style="margin-top:.5rem;">Cancel</a>
  </form>
</div></div></div>
<%@ include file="/WEB-INF/footer.jsp" %>
