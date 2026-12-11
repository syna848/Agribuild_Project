<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Client Dashboard – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="page-header">
      <h1>👋 Welcome, ${sessionScope.userName}!</h1>
      <p>Client Dashboard — manage your machinery and worker bookings.</p>
    </div>

    <c:if test="${param.msg eq 'booked'}"><div class="alert alert-success">Booking submitted! Owner will confirm shortly.</div></c:if>
    <c:if test="${param.msg eq 'rated'}"><div class="alert alert-success">Thank you for your rating!</div></c:if>
    <c:if test="${param.msg eq 'extended'}"><div class="alert alert-success">✅ Booking extended! Payment cost updated accordingly.</div></c:if>

    <div class="stats-row">
      <div class="stat-card">
        <div class="stat-icon"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-7 3c1.93 0 3.5 1.57 3.5 3.5S13.93 13 12 13s-3.5-1.57-3.5-3.5S10.07 6 12 6zm7 13H5v-.23c0-.62.28-1.2.76-1.58C7.47 15.82 9.64 15 12 15s4.53.82 6.24 2.19c.48.38.76.97.76 1.58V19z"/></svg></div>
        <div><div class="stat-num">${myBookings.size()}</div><div class="stat-label">Total Bookings</div></div>
      </div>
      <div class="stat-card" style="border-left-color:var(--gold);">
        <div class="stat-icon" style="background:var(--gold);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg></div>
        <div>
          <div class="stat-num"><c:set var="conf" value="0"/><c:forEach var="b" items="${myBookings}"><c:if test="${b.status eq 'CONFIRMED' or b.status eq 'COMPLETED'}"><c:set var="conf" value="${conf+1}"/></c:if></c:forEach>${conf}</div>
          <div class="stat-label">Confirmed</div>
        </div>
      </div>
      <div class="stat-card" style="border-left-color:var(--info);">
        <div class="stat-icon" style="background:var(--info);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M7 10l5 5 5-5z"/></svg></div>
        <div><div class="stat-num">${availableMachines.size()}</div><div class="stat-label">Machines Available</div></div>
      </div>
      <div class="stat-card" style="border-left-color:var(--green-light);">
        <div class="stat-icon" style="background:var(--green-light);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M16 11c1.66 0 2.99-1.34 2.99-3S17.66 5 16 5c-1.66 0-3 1.34-3 3s1.34 3 3 3zm-8 0c1.66 0 2.99-1.34 2.99-3S9.66 5 8 5C6.34 5 5 6.34 5 8s1.34 3 3 3zm0 2c-2.33 0-7 1.17-7 3.5V19h14v-2.5c0-2.33-4.67-3.5-7-3.5zm8 0c-.29 0-.62.02-.97.05 1.16.84 1.97 1.97 1.97 3.45V19h6v-2.5c0-2.33-4.67-3.5-7-3.5z"/></svg></div>
        <div><div class="stat-num">${availableWorkers.size()}</div><div class="stat-label">Workers Available</div></div>
      </div>
    </div>

    <!-- Category Browse -->
    <h2 style="color:var(--green-dark);font-size:1.1rem;margin-bottom:1rem;">Browse by Category</h2>
    <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:1rem;margin-bottom:2rem;">
      <a href="${pageContext.request.contextPath}/machines?action=list&category=AGRICULTURE" style="text-decoration:none;">
        <div style="background:linear-gradient(135deg,#1A3C34,#0D6E5E);border-radius:10px;padding:1.2rem;text-align:center;color:white;">
          <div style="font-size:2rem;">🌾</div><div style="font-size:.85rem;margin-top:.4rem;">Agriculture</div>
        </div></a>
      <a href="${pageContext.request.contextPath}/machines?action=list&category=CONSTRUCTION" style="text-decoration:none;">
        <div style="background:linear-gradient(135deg,#4a3728,#8B5E3C);border-radius:10px;padding:1.2rem;text-align:center;color:white;">
          <div style="font-size:2rem;">🏗️</div><div style="font-size:.85rem;margin-top:.4rem;">Construction</div>
        </div></a>
      <a href="${pageContext.request.contextPath}/machines?action=list&category=OTHERS" style="text-decoration:none;">
        <div style="background:linear-gradient(135deg,#1a3a5c,#2980B9);border-radius:10px;padding:1.2rem;text-align:center;color:white;">
          <div style="font-size:2rem;">⚙️</div><div style="font-size:.85rem;margin-top:.4rem;">Others</div>
        </div></a>
    </div>

    <div style="display:flex;gap:1rem;flex-wrap:wrap;margin-bottom:2rem;">
      <a href="${pageContext.request.contextPath}/machines?action=list" class="btn btn-primary">🚜 Browse Machines</a>
      <a href="${pageContext.request.contextPath}/workers?action=list" class="btn btn-gold">👷 Find Workers</a>
      <a href="${pageContext.request.contextPath}/nearby" class="btn" style="background:linear-gradient(135deg,#1565c0,#1976d2);color:#fff;">📍 Near Me</a>
    </div>

    <!-- Near Me quick card -->
    <div class="card" style="margin-bottom:2rem;background:linear-gradient(135deg,#e3f2fd 0%,#f1f8e9 100%);border:1.5px solid #90caf9;">
      <div class="card-body" style="display:flex;align-items:center;gap:1.2rem;flex-wrap:wrap;">
        <div style="font-size:2.8rem;line-height:1;">📍</div>
        <div style="flex:1;min-width:200px;">
          <div style="font-size:1rem;font-weight:700;color:#1A3C34;margin-bottom:.3rem;">Nearest Machines &amp; Workers</div>
          <div style="font-size:.875rem;color:#555;">Discover available machinery and skilled workers closest to your current GPS location — sorted by distance.</div>
        </div>
        <a href="${pageContext.request.contextPath}/nearby?showall=1" class="btn btn-primary" style="white-space:nowrap;">
          🗺️ Open Map
        </a>
      </div>
    </div>

    <!-- My Bookings -->
    <div class="card">
      <div class="card-header">📋 My Bookings</div>
      <div class="card-body" style="padding:0;">
        <c:choose>
          <c:when test="${empty myBookings}">
            <div class="empty-state"><div class="icon">📭</div><p>No bookings yet.</p></div>
          </c:when>
          <c:otherwise>
            <div class="table-wrap">
              <table>
                <thead><tr><th>#</th><th>Type</th><th>Item</th><th>Owner/Worker</th><th>Contact</th><th>Dates</th><th>Cost</th><th>Status</th><th>Action</th></tr></thead>
                <tbody>
                  <c:forEach var="b" items="${myBookings}">
                    <tr>
                      <td>${b.bookingId}</td>
                      <td>${b.bookingType}</td>
                      <td><c:choose><c:when test="${b.bookingType eq 'MACHINE'}">${b.machineName}</c:when><c:otherwise>${b.workerName}</c:otherwise></c:choose></td>
                      <td><c:choose><c:when test="${b.bookingType eq 'MACHINE'}">${b.ownerName}</c:when><c:otherwise>${b.workerName}</c:otherwise></c:choose></td>
                      <td style="font-size:.85rem;">
                        <c:choose>
                          <c:when test="${b.bookingType eq 'MACHINE' and not empty b.ownerPhone}">📞 ${b.ownerPhone}</c:when>
                          <c:when test="${b.bookingType eq 'WORKER' and not empty b.workerPhone}">📞 ${b.workerPhone}</c:when>
                          <c:otherwise><span style="color:var(--muted);">—</span></c:otherwise>
                        </c:choose>
                      </td>
                      <td>${b.startDate} → ${b.endDate}</td>
                      <td>₹${b.totalCost}</td>
                      <td><span class="badge badge-${b.status.toLowerCase()}">${b.status}</span></td>
                      <td style="display:flex;gap:.3rem;flex-wrap:wrap;">
                        <c:if test="${b.status eq 'PENDING'}">
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=CANCELLED" class="btn btn-danger btn-sm" onclick="return confirm('Cancel?')">Cancel</a>
                        </c:if>
                        <c:if test="${b.status eq 'IN_PROGRESS'}">
                          <a href="${pageContext.request.contextPath}/bookings?action=extendBooking&id=${b.bookingId}" class="btn btn-outline btn-sm" title="Extend end date if work needs more time">📅 Update Dates</a>
                        </c:if>
                        <c:if test="${b.status eq 'COMPLETED' and not b.rated}">
                          <a href="${pageContext.request.contextPath}/bookings?action=rate&id=${b.bookingId}" class="btn btn-gold btn-sm">⭐ Rate</a>
                        </c:if>
                        <c:if test="${b.status eq 'COMPLETED' and b.rated}">
                          <span style="color:var(--gold);font-size:.8rem;">⭐ Rated</span>
                        </c:if>
                      </td>
                    </tr>
                  </c:forEach>
                </tbody>
              </table>
            </div>
          </c:otherwise>
        </c:choose>
      </div>
    </div>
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
