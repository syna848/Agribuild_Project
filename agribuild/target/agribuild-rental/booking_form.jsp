<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Book Now – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="form-wrap" style="max-width:540px;">
      <h2 class="form-title">📅 Create Booking</h2>

      <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
      </c:if>

      <!-- Summary card -->
      <c:if test="${not empty machine}">
        <div class="card mb-2" style="border-left:4px solid var(--green-main);">
          <div class="card-body" style="padding:1rem;">
            <strong>🚜 ${machine.machineName}</strong>
            <span class="badge badge-available" style="margin-left:.5rem;">Available</span><br>
            <small style="color:var(--muted);">${machine.machineType} &bull; ${machine.location}</small>
            <div class="price-tag" style="margin-top:.4rem;">₹${machine.pricePerDay} <small>/ day</small></div>
          </div>
        </div>
      </c:if>
      <c:if test="${not empty worker}">
        <div class="card mb-2" style="border-left:4px solid var(--green-main);">
          <div class="card-body" style="padding:1rem;">
            <strong>👷 ${worker.fullName}</strong>
            <span class="badge badge-available" style="margin-left:.5rem;">Available</span><br>
            <small style="color:var(--muted);">${worker.skill} &bull; ${worker.location}</small>
            <div class="price-tag" style="margin-top:.4rem;">₹${worker.pricePerDay} <small>/ day</small></div>
          </div>
        </div>
      </c:if>

      <form action="${pageContext.request.contextPath}/bookings" method="post" id="bookingForm">
        <input type="hidden" name="bookingType" value="${bookingType}">
        <input type="hidden" name="refId" value="${refId}">

        <div class="form-row">
          <div class="form-group">
            <label>Start Date</label>
            <input type="date" name="startDate" id="startDate" class="form-control" required>
          </div>
          <div class="form-group">
            <label>End Date</label>
            <input type="date" name="endDate" id="endDate" class="form-control" required>
          </div>
        </div>

        <!-- Cost preview -->
        <div id="costPreview" class="alert alert-info" style="display:none;">
          Estimated Cost: <strong id="costAmt">₹0</strong> for <span id="dayCount">0</span> day(s)
        </div>

        <div class="form-group">
          <label>Notes (optional)</label>
          <textarea name="notes" class="form-control" placeholder="Any special requirements or instructions..."></textarea>
        </div>

        <button type="submit" class="btn btn-primary btn-block mt-2">Confirm Booking</button>
        <a href="javascript:history.back()" class="btn btn-outline btn-block" style="margin-top:.5rem;">Cancel</a>
      </form>
    </div>
  </div>
</div>

<script>
(function(){
  var pricePerDay = <c:choose>
    <c:when test="${not empty machine}">${machine.pricePerDay}</c:when>
    <c:when test="${not empty worker}">${worker.pricePerDay}</c:when>
    <c:otherwise>0</c:otherwise>
  </c:choose>;

  var today = new Date().toISOString().split('T')[0];
  document.getElementById('startDate').min = today;
  document.getElementById('endDate').min   = today;

  function updateCost(){
    var s = document.getElementById('startDate').value;
    var e = document.getElementById('endDate').value;
    if(s && e && e >= s){
      var days = Math.max(1, Math.round((new Date(e)-new Date(s))/(1000*60*60*24)));
      document.getElementById('dayCount').textContent = days;
      document.getElementById('costAmt').textContent  = '₹' + (pricePerDay * days).toLocaleString('en-IN');
      document.getElementById('costPreview').style.display = 'block';
    }
  }
  document.getElementById('startDate').addEventListener('change', updateCost);
  document.getElementById('endDate').addEventListener('change', updateCost);

  document.getElementById('bookingForm').addEventListener('submit', function(e){
    var s = document.getElementById('startDate').value;
    var en= document.getElementById('endDate').value;
    if(!s || !en){ e.preventDefault(); alert('Please select both start and end dates.'); return; }
    if(en < s){ e.preventDefault(); alert('End date must be on or after start date.'); }
  });
})();
</script>

<%@ include file="/WEB-INF/footer.jsp" %>
