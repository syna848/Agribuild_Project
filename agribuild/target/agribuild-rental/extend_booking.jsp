<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Extend Booking – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container" style="max-width:500px;">
    <div class="page-header">
      <h1>📅 Extend Booking #${booking.bookingId}</h1>
      <p>Update the end date for this ongoing booking. Payment will be recalculated automatically.</p>
    </div>

    <c:if test="${not empty error}">
      <div class="alert alert-danger">${error}</div>
    </c:if>

    <div class="card mb-3">
      <div class="card-body">
        <p><strong>Item:</strong>
          <c:choose>
            <c:when test="${booking.bookingType eq 'MACHINE'}">${booking.machineName}</c:when>
            <c:otherwise>${booking.workerName}</c:otherwise>
          </c:choose>
        </p>
        <p><strong>Original Dates:</strong> ${booking.startDate} → ${booking.endDate}</p>
        <p><strong>Current Cost:</strong> ₹${booking.totalCost}</p>
        <p style="color:var(--muted);font-size:.88rem;">
          ℹ️ New cost = (₹${booking.totalCost} ÷ ${booking.getDays()} days) × new total days
        </p>
      </div>
    </div>

    <div class="card">
      <div class="card-body">
        <form method="post" action="${pageContext.request.contextPath}/bookings">
          <input type="hidden" name="action" value="doExtend">
          <input type="hidden" name="bookingId" value="${booking.bookingId}">
          <div class="form-group">
            <label><strong>New End Date</strong></label>
            <input type="date" name="newEndDate" class="form-control" required
                   min="${booking.endDate}">
            <small style="color:var(--muted);">Must be after current end date (${booking.endDate})</small>
          </div>
          <div style="display:flex;gap:.8rem;margin-top:1rem;">
            <button type="submit" class="btn btn-primary">✅ Confirm Extension</button>
            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline">Cancel</a>
          </div>
        </form>
      </div>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/footer.jsp" %>
