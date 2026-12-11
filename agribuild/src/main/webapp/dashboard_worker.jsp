<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Worker Dashboard – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="page-header"><h1>👷 Worker Dashboard</h1><p>Manage your skill profiles and hire requests.</p></div>

    <c:if test="${param.msg eq 'extended'}"><div class="alert alert-success">Booking extended and cost updated!</div></c:if>
    <c:if test="${sessionScope.dashMsg eq 'cannotStart'}">
      <div class="alert alert-danger">⚠️ You cannot start this booking before the scheduled start date.</div>
      <c:remove var="dashMsg" scope="session"/>
    </c:if>

    <%-- Stats row — shown even if no profiles yet --%>
    <div class="stats-row mb-3">
      <div class="stat-card">
        <div class="stat-icon"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm-2 15l-5-5 1.41-1.41L10 14.17l7.59-7.59L19 8l-9 9z"/></svg></div>
        <div><div class="stat-num">${myProfiles.size()}</div><div class="stat-label">My Profiles</div></div>
      </div>
      <div class="stat-card" style="border-left-color:var(--gold);">
        <div class="stat-icon" style="background:var(--gold);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2z"/></svg></div>
        <div><div class="stat-num">${workerBookings.size()}</div><div class="stat-label">Total Requests</div></div>
      </div>
      <c:if test="${not empty workerProfile}">
        <div class="stat-card" style="border-left-color:var(--green-light);">
          <div class="stat-icon" style="background:var(--green-light);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M11.8 10.9c-2.27-.59-3-1.2-3-2.15 0-1.09 1.01-1.85 2.7-1.85 1.78 0 2.44.85 2.5 2.1h2.21c-.07-1.72-1.12-3.3-3.21-3.81V3h-3v2.16c-1.94.42-3.5 1.68-3.5 3.61 0 2.31 1.91 3.46 4.7 4.13 2.5.6 3 1.48 3 2.41 0 .69-.49 1.79-2.7 1.79-2.06 0-2.87-.92-2.98-2.1h-2.2c.12 2.19 1.76 3.42 3.68 3.83V21h3v-2.15c1.95-.37 3.5-1.5 3.5-3.55 0-2.84-2.43-3.81-4.7-4.4z"/></svg></div>
          <div><div class="stat-num">${workerProfile.bookingCount}</div><div class="stat-label">Times Hired</div></div>
        </div>
        <div class="stat-card" style="border-left-color:var(--gold);">
          <div class="stat-icon" style="background:var(--gold);"><svg width="22" height="22" viewBox="0 0 24 24"><path d="M12 17.27L18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2 9.19 8.63 2 9.24l5.46 4.73L5.82 21z"/></svg></div>
          <div><div class="stat-num">${workerProfile.avgRating > 0 ? workerProfile.avgRating : '—'}</div><div class="stat-label">Avg Rating</div></div>
        </div>
      </c:if>
    </div>

    <%-- My Skill Profiles — like machines, workers can have multiple --%>
    <div class="flex-between mb-2">
      <h2 style="color:var(--green-dark);font-size:1.2rem;">My Skill Profiles</h2>
      <a href="${pageContext.request.contextPath}/workers?action=add" class="btn btn-gold">+ Add Skill Profile</a>
    </div>

    <c:choose>
      <c:when test="${empty myProfiles}">
        <div class="card mb-3" style="text-align:center;padding:2rem;">
          <div style="font-size:3rem;margin-bottom:1rem;">📋</div>
          <h3 style="color:var(--green-dark);margin-bottom:.5rem;">No Skill Profiles Yet</h3>
          <p style="color:var(--muted);margin-bottom:1.5rem;">Add your first skill profile so clients can find and hire you.</p>
          <a href="${pageContext.request.contextPath}/workers?action=add" class="btn btn-primary">Create First Profile</a>
        </div>
      </c:when>
      <c:otherwise>
        <div class="grid-3 mb-3">
          <c:forEach var="wp" items="${myProfiles}">
            <div class="item-card">
              <c:if test="${not empty wp.imagePath}">
                <div style="text-align:center;padding:.8rem .8rem 0;">
                  <img src="${pageContext.request.contextPath}/${wp.imagePath}" style="width:70px;height:70px;border-radius:50%;object-fit:cover;border:3px solid var(--green-main);">
                </div>
              </c:if>
              <div class="item-card-header">
                <div>
                  <h3 style="font-size:.95rem;">${wp.skill}</h3>
                  <span class="type-badge">${wp.category}</span>
                </div>
                <span class="badge badge-${wp.availability.toLowerCase()}">${wp.availability}</span>
              </div>
              <div class="item-card-body">
                <div class="meta-row">📍 ${wp.location} | 🏆 ${wp.experienceYrs} yrs</div>
                <div class="meta-row">📦 Booked ${wp.bookingCount}x</div>
                <div class="meta-row">
                  <span style="color:var(--gold);"><c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${wp.avgRating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach></span>
                  ${wp.avgRating > 0 ? wp.avgRating : 'No ratings'}
                </div>
                <div class="price-tag">₹${wp.pricePerDay} <small>/ day</small></div>
              </div>
              <div class="item-card-footer">
                <a href="${pageContext.request.contextPath}/workers?action=profile&workerId=${wp.workerId}" class="btn btn-outline btn-sm">Edit</a>
                <a href="${pageContext.request.contextPath}/ratings?type=WORKER&id=${wp.workerId}" class="btn btn-outline btn-sm">Reviews</a>
                <a href="${pageContext.request.contextPath}/workers?action=delete&workerId=${wp.workerId}"
                   class="btn btn-danger btn-sm"
                   onclick="return confirm('Delete this skill profile? Pending bookings will be cancelled.')">Delete</a>
              </div>
            </div>
          </c:forEach>
        </div>
      </c:otherwise>
    </c:choose>

    <%-- All hire requests across ALL skill profiles — includes Notes --%>

    <%-- Conflicting pending booking chooser --%>
    <c:set var="wHasConflicts" value="false"/>
    <c:forEach var="wb1" items="${workerBookings}">
      <c:if test="${wb1.status eq 'PENDING'}">
        <c:forEach var="wb2" items="${workerBookings}">
          <c:if test="${wb2.status eq 'PENDING' and wb2.bookingId > wb1.bookingId and wb1.workerId eq wb2.workerId}">
            <c:if test="${not (wb1.endDate.before(wb2.startDate) or wb1.startDate.after(wb2.endDate))}">
              <c:set var="wHasConflicts" value="true"/>
            </c:if>
          </c:if>
        </c:forEach>
      </c:if>
    </c:forEach>

    <c:if test="${wHasConflicts}">
      <div class="card" style="margin-bottom:1.5rem;border:2px solid #f39c12;background:#fffde7;">
        <div class="card-header" style="background:#f39c12;color:#fff;">⚠️ Conflicting Hire Requests — Choose One</div>
        <div class="card-body" style="padding:0;">
          <p style="padding:.8rem 1rem .2rem;color:#555;font-size:.88rem;">
            The following requests have overlapping dates. <strong>Accept</strong> one — the other(s) will be automatically cancelled.
          </p>
          <div class="table-wrap">
            <table>
              <thead><tr><th>#</th><th>Skill</th><th>Client</th><th>Dates</th><th>Pay</th><th>Notes</th><th>Action</th></tr></thead>
              <tbody>
                <c:forEach var="wb1" items="${workerBookings}">
                  <c:if test="${wb1.status eq 'PENDING'}">
                    <c:set var="wIsConflicting" value="false"/>
                    <c:forEach var="wb2" items="${workerBookings}">
                      <c:if test="${wb2.status eq 'PENDING' and wb2.bookingId != wb1.bookingId and wb1.workerId eq wb2.workerId}">
                        <c:if test="${not (wb1.endDate.before(wb2.startDate) or wb1.startDate.after(wb2.endDate))}">
                          <c:set var="wIsConflicting" value="true"/>
                        </c:if>
                      </c:if>
                    </c:forEach>
                    <c:if test="${wIsConflicting}">
                      <tr style="background:#fff9c4;">
                        <td>${wb1.bookingId}</td>
                        <td style="font-size:.85rem;">${wb1.workerName}</td>
                        <td>${wb1.clientName}</td>
                        <td style="white-space:nowrap;">${wb1.startDate} → ${wb1.endDate}</td>
                        <td>₹${wb1.totalCost}</td>
                        <td style="font-size:.82rem;color:var(--muted);">${not empty wb1.notes ? wb1.notes : '—'}</td>
                        <td>
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${wb1.bookingId}&status=CONFIRMED"
                             class="btn btn-primary btn-sm"
                             onclick="return confirm('Accept booking #${wb1.bookingId} from ${wb1.clientName}? All other conflicting pending bookings will be auto-cancelled.')">
                            ✓ Choose This
                          </a>
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${wb1.bookingId}&status=CANCELLED"
                             class="btn btn-danger btn-sm" onclick="return confirm('Reject booking #${wb1.bookingId}?')">✗ Reject</a>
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

    <%-- All hire requests across ALL skill profiles — includes Notes --%>
    <div class="card">
      <div class="card-header">📋 Hire Requests (All Profiles)</div>
      <div class="card-body" style="padding:0;">
        <c:choose>
          <c:when test="${empty workerBookings}">
            <div class="empty-state"><div class="icon">📭</div><p>No hire requests yet.</p></div>
          </c:when>
          <c:otherwise>
            <div class="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>#</th><th>Skill Profile</th><th>Client</th><th>Dates</th>
                    <th>Pay</th><th>Notes from Client</th><th>Status</th><th>Action</th>
                  </tr>
                </thead>
                <tbody>
                  <c:forEach var="b" items="${workerBookings}">
                    <tr>
                      <td>${b.bookingId}</td>
                      <td style="font-size:.85rem;">${b.workerName}</td>
                      <td>${b.clientName}</td>
                      <td style="white-space:nowrap;">${b.startDate} → ${b.endDate}</td>
                      <td>₹${b.totalCost}</td>
                      <td style="font-size:.85rem;color:var(--muted);max-width:150px;">
                        <c:choose>
                          <c:when test="${not empty b.notes}">${b.notes}</c:when>
                          <c:otherwise><em>No notes</em></c:otherwise>
                        </c:choose>
                      </td>
                      <td><span class="badge badge-${b.status.toLowerCase()}">${b.status}</span></td>
                      <td style="display:flex;gap:.3rem;flex-wrap:wrap;">
                        <c:if test="${b.status eq 'PENDING'}">
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=CONFIRMED" class="btn btn-primary btn-sm">Accept</a>
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=CANCELLED" class="btn btn-danger btn-sm" onclick="return confirm('Reject?')">Reject</a>
                        </c:if>
                        <c:if test="${b.status eq 'CONFIRMED'}">
                          <%-- Start only allowed from start date onwards --%>
                          <%-- todayMs is set by DashboardServlet as System.currentTimeMillis() --%>
                          <c:choose>
                            <c:when test="${b.startDate.time <= todayMs}">
                              <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=IN_PROGRESS" class="btn btn-outline btn-sm">▶ Start Work</a>
                            </c:when>
                            <c:otherwise>
                              <button class="btn btn-outline btn-sm" disabled title="Cannot start before ${b.startDate}">▶ Start (from ${b.startDate})</button>
                            </c:otherwise>
                          </c:choose>
                        </c:if>
                        <c:if test="${b.status eq 'IN_PROGRESS'}">
                          <a href="${pageContext.request.contextPath}/bookings?action=updateStatus&id=${b.bookingId}&status=COMPLETED" class="btn btn-primary btn-sm">✔ Complete</a>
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
