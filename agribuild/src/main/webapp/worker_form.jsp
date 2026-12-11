<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="${empty workerProfile ? 'Add Skill Profile' : 'Edit Skill Profile'} – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="form-wrap" style="max-width:580px;">
      <h2 class="form-title">
        <c:choose>
          <c:when test="${empty workerProfile}">➕ Add New Skill Profile</c:when>
          <c:otherwise>✏️ Edit Skill Profile</c:otherwise>
        </c:choose>
      </h2>

      <c:if test="${empty workerProfile}">
        <div class="alert alert-info" style="font-size:.85rem;">
          You can create <strong>multiple skill profiles</strong> — one for each skill set you offer. Each profile appears separately to clients.
        </div>
      </c:if>

      <c:if test="${not empty error}"><div class="alert alert-danger">${error}</div></c:if>

      <form action="${pageContext.request.contextPath}/workers" method="post" enctype="multipart/form-data">
        <c:if test="${not empty workerProfile}">
          <input type="hidden" name="workerId" value="${workerProfile.workerId}">
        </c:if>

        <div class="form-group">
          <label>Skills / Expertise <span style="color:var(--muted);font-size:.8rem;">(comma-separated: e.g. Tractor Operator, Irrigation, Welding)</span></label>
          <input type="text" name="skill" class="form-control"
                 placeholder="e.g. Tractor Operator, Irrigation, Welding"
                 value="${workerProfile.skill}" required>
        </div>

        <div class="form-group">
          <label>Category</label>
          <select name="category" class="form-control" required>
            <option value="AGRICULTURE" ${workerProfile.category eq 'AGRICULTURE' ? 'selected' : ''}>🌾 Agriculture</option>
            <option value="CONSTRUCTION" ${workerProfile.category eq 'CONSTRUCTION' ? 'selected' : ''}>🏗️ Construction</option>
            <option value="OTHERS" ${workerProfile.category eq 'OTHERS' ? 'selected' : ''}>⚙️ Others</option>
          </select>
        </div>

        <div class="form-row">
          <div class="form-group">
            <label>Years of Experience</label>
            <input type="number" name="experienceYrs" class="form-control"
                   placeholder="e.g. 5" value="${workerProfile.experienceYrs}" min="0" max="50" required>
          </div>
          <div class="form-group">
            <label>Price Per Day (₹)</label>
            <input type="number" name="pricePerDay" class="form-control"
                   placeholder="e.g. 800" value="${workerProfile.pricePerDay}" min="1" step="0.01" required>
          </div>
        </div>

        <div class="form-group">
          <label>Location</label>
          <input type="text" name="location" class="form-control"
                 placeholder="City / Village" value="${workerProfile.location}" required>
        </div>

        <!-- GPS Coordinates for Near Me feature -->
        <div class="form-row" style="align-items:flex-end;">
          <div class="form-group">
            <label>Latitude <span style="color:var(--muted);font-size:.78rem;">(for "Near Me" map)</span></label>
            <input type="number" id="wf-lat" name="latitude" class="form-control" placeholder="e.g. 17.2113" step="0.0000001" value="${workerProfile.latitude}">
          </div>
          <div class="form-group">
            <label>Longitude</label>
            <input type="number" id="wf-lng" name="longitude" class="form-control" placeholder="e.g. 78.6767" step="0.0000001" value="${workerProfile.longitude}">
          </div>
          <div class="form-group" style="flex:0 0 auto;">
            <label>&nbsp;</label>
            <button type="button" class="btn btn-outline btn-block" onclick="detectWorkerGPS()" id="wf-gps-btn">📍 Detect GPS</button>
          </div>
        </div>
        <script>
        function detectWorkerGPS() {
          var btn = document.getElementById('wf-gps-btn'); btn.disabled=true; btn.textContent='⏳ Detecting…';
          if (!navigator.geolocation) { alert('Geolocation not supported'); btn.disabled=false; btn.textContent='📍 Detect GPS'; return; }
          navigator.geolocation.getCurrentPosition(function(pos) {
            document.getElementById('wf-lat').value = pos.coords.latitude.toFixed(7);
            document.getElementById('wf-lng').value = pos.coords.longitude.toFixed(7);
            btn.disabled=false; btn.textContent='✅ Location Set';
          }, function(e){ alert('Could not get location: '+e.message); btn.disabled=false; btn.textContent='📍 Detect GPS'; });
        }
        </script>

        <div class="form-group">
          <label>About This Skill Profile</label>
          <textarea name="bio" class="form-control"
                    placeholder="Brief description of your experience and services for this skill...">${workerProfile.bio}</textarea>
        </div>

        <div class="form-group">
          <label>Profile Photo <span style="color:var(--muted);font-size:.8rem;">(optional, max 5MB)</span></label>
          <c:if test="${not empty workerProfile.imagePath}">
            <div style="margin-bottom:.5rem;">
              <img src="${pageContext.request.contextPath}/${workerProfile.imagePath}"
                   style="width:80px;height:80px;border-radius:50%;object-fit:cover;border:2px solid var(--green-main);">
              <p style="font-size:.78rem;color:var(--muted);margin-top:.3rem;">Current photo. Upload new to replace.</p>
            </div>
          </c:if>
          <input type="file" name="workerImage" class="form-control" accept="image/*">
        </div>

        <button type="submit" class="btn btn-primary btn-block mt-2">
          ${empty workerProfile ? 'Create Skill Profile' : 'Save Changes'}
        </button>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline btn-block" style="margin-top:.5rem;">Cancel</a>
      </form>
    </div>
  </div>
</div>
<%@ include file="/WEB-INF/footer.jsp" %>
