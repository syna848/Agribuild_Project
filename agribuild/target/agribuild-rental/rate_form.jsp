<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Rate Your Experience – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container" style="max-width:500px;">
    <div class="form-wrap">
      <h2 class="form-title">⭐ Rate Your Experience</h2>

      <div class="card mb-3" style="border-left:4px solid var(--green-main);">
        <div class="card-body">
          <p><strong>Booking #${booking.bookingId}</strong></p>
          <p><c:choose><c:when test="${booking.bookingType eq 'MACHINE'}">🚜 ${booking.machineName}</c:when><c:otherwise>👷 ${booking.workerName}</c:otherwise></c:choose></p>
          <p style="color:var(--muted);font-size:.85rem;">${booking.startDate} → ${booking.endDate}</p>
        </div>
      </div>

      <form action="${pageContext.request.contextPath}/bookings" method="post">
        <input type="hidden" name="action" value="submitRating">
        <input type="hidden" name="bookingId" value="${booking.bookingId}">

        <div class="form-group">
          <label>Your Rating</label>
          <div style="display:flex;gap:.5rem;margin-bottom:.5rem;" id="starContainer">
            <c:forEach begin="1" end="5" var="i">
              <span class="star" data-val="${i}" style="font-size:2rem;cursor:pointer;color:#ccc;" onclick="setRating(${i})">★</span>
            </c:forEach>
          </div>
          <input type="hidden" name="rating" id="ratingVal" required>
        </div>

        <div class="form-group">
          <label>Your Review (optional)</label>
          <textarea name="review" class="form-control" placeholder="Share your experience..."></textarea>
        </div>

        <button type="submit" class="btn btn-primary btn-block" onclick="return validateRating()">Submit Rating</button>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline btn-block mt-1">Cancel</a>
      </form>
    </div>
  </div>
</div>

<script>
function setRating(val) {
  document.getElementById('ratingVal').value = val;
  document.querySelectorAll('.star').forEach(function(s, i) {
    s.style.color = i < val ? '#E8A83E' : '#ccc';
  });
}
function validateRating() {
  if (!document.getElementById('ratingVal').value) {
    alert('Please select a star rating.'); return false;
  }
  return true;
}
</script>
<%@ include file="/WEB-INF/footer.jsp" %>
