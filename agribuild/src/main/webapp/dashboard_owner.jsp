<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Owner Dashboard – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="page-header"><h1>🔧 Owner Dashboard</h1><p>Manage your machine listings and booking requests.</p></div>

    <c:if test="${param.msg eq 'extended'}"><div class="alert alert-success">Booking extended and cost updated successfully!</div></c:if>
    <c:if test="${sessionScope.dashMsg eq 'cannotStart'}">
      <div class="alert alert-danger">⚠️ You cannot start this booking before the scheduled start date.</div>
      <c:remove var="dashMsg" scope="session"/>
    </c:if>

    <div class="stats-row">
      <div class="stat-card">
        <div class="stat-icon"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M20 8h-3V4H3c-1.1 0-2 .9-2 2v11h2c0 1.66 1.34 3 3 3s3-1.34 3-3h6c0 1.66 1.34 3 3 3s3-1.34 3-3h2v-5l-3-4z"/></svg></div>
        <div><div class="stat-num">${myMachines.size()}</div><div class="stat-label">My Machines</div></div>
      </div>
      <div class="stat-card" style="border-left-color:var(--gold);">
        <div class="stat-icon" style="background:var(--gold);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2z"/></svg></div>
        <div><div class="stat-num">${ownerBookings.size()}</div><div class="stat-label">Total Requests</div></div>
      </div>
      <div class="stat-card" style="border-left-color:#F39C12;">
        <div class="stat-icon" style="background:#F39C12;"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2z"/></svg></div>
        <div>
          <div class="stat-num"><c:set var="pend" value="0"/><c:forEach var="b" items="${ownerBookings}"><c:if test="${b.status eq 'PENDING'}"><c:set var="pend" value="${pend+1}"/></c:if></c:forEach>${pend}</div>
          <div class="stat-label">Pending</div>
        </div>
      </div>
    </div>

    <div class="flex-between mb-2">
      <h2 style="color:var(--green-dark);font-size:1.2rem;">My Machines</h2>
      <a href="${pageContext.request.contextPath}/machines?action=add" class="btn btn-gold">+ Add Machine</a>
    </div>

    <c:choose>
      <c:when test="${empty myMachines}"><div class="empty-state mb-3"><div class="icon">🚜</div><p>No machines yet.</p></div></c:when>
      <c:otherwise>
        <div class="grid-3 mb-3">
          <c:forEach var="m" items="${myMachines}">
            <div class="item-card">
              <c:if test="${not empty m.imagePath}"><img src="${pageContext.request.contextPath}/${m.imagePath}" style="width:100%;height:130px;object-fit:cover;"></c:if>
              <div class="item-card-header">
                <div><h3>${m.machineName}</h3><span class="type-badge">${m.category}</span></div>
                <span class="badge badge-${m.availability.toLowerCase()}">${m.availability}</span>
              </div>
              <div class="item-card-body">
                <div class="meta-row">📍 ${m.location} | 📦 Booked ${m.bookingCount}x</div>
                <div class="meta-row">
                  <span style="color:var(--gold);"><c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${m.avgRating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach></span>
                  ${m.avgRating > 0 ? m.avgRating : 'No ratings yet'}
                </div>
                <div class="price-tag">₹${m.pricePerDay} <small>/ day</small></div>
              </div>
              <div class="item-card-footer">
                <a href="${pageContext.request.contextPath}/machines?action=edit&id=${m.machineId}" class="btn btn-outline btn-sm">Edit</a>
                <a href="${pageContext.request.contextPath}/machines?action=delete&id=${m.machineId}" class="btn btn-danger btn-sm" onclick="return confirm('Delete this machine?')">Delete</a>
                <a href="${pageContext.request.contextPath}/ratings?type=MACHINE&id=${m.machineId}" class="btn btn-outline btn-sm">Reviews</a>
              </div>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

    <!-- Conflicting Pending Bookings — choose one when dates clash -->
    <c:set var="hasConflicts" value="false"/>
    <c:forEach var="b1" items="${ownerBookings}">
      <c:if test="${b1.status eq 'PENDING'}">
        <c:forEach var="b2" items="${ownerBookings}">
          <c:if test="${b2.status eq 'PENDING' and b2.bookingId > b1.bookingId and b1.machineName eq b2.machineName}">
            <%-- Check date overlap in JSTL (b1.start <= b2.end AND b1.end >= b2.start) --%>
            <c:if test="${not (b1.endDate.before(b2.startDate) or b1.startDate.after(b2.endDate))}">
              <c:set var="hasConflicts" value="true"/>
            </c:if>
          </c:if>
        </c:forEach>
      </c:if>
    </c:forEach>

    <c:if test="${hasConflicts}">
      <div class="card" style="margin-bottom:1.5rem;border:2px solid #f39c12;background:#fffde7;">
        <div class="card-header" style="background:#f39c12;color:#fff;">⚠️ Conflicting Pending Bookings — Choose One</div>
        <div class="card-body" style="padding:0;">
          <p style="padding:.8rem 1rem .2rem;color:#555;font-size:.88rem;">
            The following bookings have overlapping dates for the same machine. Please <strong>Confirm</strong> the one you want to accept — the other(s) will be automatically cancelled.
          </p>
          <div class="table-wrap">
            <table>
              <thead><tr><th>#</th><th>Machine</th><th>Client</th><th>Dates</th><th>Cost</th><th>Notes</th><th>Action</th></tr></thead>
              <tbody>
                <c:forEach var="b1" items="${ownerBookings}">
                  <c:if test="${b1.status eq 'PENDING'}">
                    <c:set var="isConflicting" value="false"/>
                    <c:forEach var="b2" items="${ownerBookings}">
                      <c:if test="${b2.status eq 'PENDING' and b2.bookingId != b1.bookingId and b1.machineName eq b2.machineName}">
                        <c:if test="${not (b1.endDate.before(b2.startDate) or b1.startDate.after(b2.endDate))}">
                          <c:set var="isConflicting" value="true"/>
                        </c:if>
                      </c:if>
                    </c:forEach>
                    <c:if test="${isConflicting}">
                      <tr style="background:#fff9c4;">
                        <td>${b1.bookingId}</td>
                        <td>${b1.machineName}</td>
                        <td>${b1.clientName}</td>
                        <td style="white-space:nowrap;">${b1.startDate} → ${b1.endDate}</td>
                        <td>₹${b1.totalCost}</td>
                        <td style="font-size:.82rem;color:var(--muted);">${not empty b1.notes ? b1.notes : '—'}</td>
                        <td>
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b1.bookingId}&status=CONFIRMED"
                             class="btn btn-primary btn-sm"
                             onclick="return confirm('Accept booking #${b1.bookingId} from ${b1.clientName}? All other conflicting pending bookings will be auto-cancelled.')">
                            ✓ Choose This
                          </a>
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b1.bookingId}&status=CANCELLED"
                             class="btn btn-danger btn-sm" onclick="return confirm('Reject booking #${b1.bookingId}?')">✗ Reject</a>
                        </td>
                      </tr>
                    </c:if>
                  </c:if>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </c:if>

    <!-- Booking Requests — now includes Notes column -->
    <div class="card">
      <div class="card-header">📋 Booking Requests</div>
      <div class="card-body" style="padding:0;">
        <c:choose>
          <c:when test="${empty ownerBookings}"><div class="empty-state"><div class="icon">📭</div><p>No booking requests yet.</p></div></c:when>
          <c:otherwise>
            <div class="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>#</th><th>Machine</th><th>Client</th><th>Dates</th><th>Cost</th>
                    <th>Notes from Client</th><th>Status</th><th>Action</th>
                  </tr>
                </thead>
                <tbody>
                  <c:forEach var="b" items="${ownerBookings}">
                    <tr>
                      <td>${b.bookingId}</td>
                      <td>${b.machineName}</td>
                      <td>${b.clientName}</td>
                      <td style="white-space:nowrap;">${b.startDate} → ${b.endDate}</td>
                      <td>₹${b.totalCost}</td>
                      <td style="font-size:.85rem;color:var(--muted);max-width:160px;">
                        <c:choose>
                          <c:when test="${not empty b.notes}">${b.notes}</c:when>
                          <c:otherwise><em style="color:var(--muted);">No notes</em></c:otherwise>
                        </c:choose>
                      </td>
                      <td><span class="badge badge-${b.status.toLowerCase()}">${b.status}</span></td>
                      <td style="display:flex;gap:.3rem;flex-wrap:wrap;">
                        <c:if test="${b.status eq 'PENDING'}">
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=CONFIRMED" class="btn btn-primary btn-sm">✓ Confirm</a>
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=CANCELLED" class="btn btn-danger btn-sm" onclick="return confirm('Reject this booking?')">✗ Reject</a>
                        </c:if>
                        <c:if test="${b.status eq 'CONFIRMED'}">
                          <%-- Start button: disabled if today < startDate --%>
                          <%-- todayMs is set by DashboardServlet as System.currentTimeMillis() --%>
                          <c:choose>
                            <c:when test="${b.startDate.time <= todayMs}">
                              <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=IN_PROGRESS" class="btn btn-outline btn-sm">▶ Start</a>
                            </c:when>
                            <c:otherwise>
                              <button class="btn btn-outline btn-sm" disabled title="Cannot start before ${b.startDate}">▶ Start (from ${b.startDate})</button>
                            </c:otherwise>
                          </c:choose>
                        </c:if>
                        <c:if test="${b.status eq 'IN_PROGRESS'}">
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=COMPLETED" class="btn btn-primary btn-sm">✔ Mark Complete</a>
                          <a href="${pageContext.request.contextPath}/bookings?action=earlyComplete&id=${b.bookingId}" class="btn btn-danger btn-sm"
                             onclick="return confirm('Mark as done early? Payment will be recalculated based on days actually worked (up to today).')">⏹ Done Early</a>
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
