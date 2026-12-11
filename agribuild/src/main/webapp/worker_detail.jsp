<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="pageTitle" value="${worker.fullName} – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>
<div class="page-wrap">
  <div class="container" style="max-width:700px;">
    <a href="${pageContext.request.contextPath}/workers?action=list" style="font-size:.88rem;color:var(--muted);">← Back to Workers</a>
    <div class="card mt-2">
      <div class="card-header" style="font-size:1.2rem;display:flex;align-items:center;gap:1rem;">
        <c:choose>
          <c:when test="${not empty worker.imagePath}">
            <img src="${pageContext.request.contextPath}/${worker.imagePath}" style="width:60px;height:60px;border-radius:50%;object-fit:cover;border:2px solid rgba(255,255,255,.5);">
          </c:when>
          <c:otherwise>
            <div style="width:60px;height:60px;border-radius:50%;background:rgba(255,255,255,.2);display:flex;align-items:center;justify-content:center;font-size:1.5rem;font-weight:700;">${fn:substring(worker.fullName,0,1)}</div>
          </c:otherwise>
        </c:choose>
        <div>
          ${worker.fullName}
          <span class="badge badge-${worker.availability.toLowerCase()}" style="margin-left:.5rem;">${worker.availability}</span>
        </div>
      </div>
      <div class="card-body">
        <div class="form-row">
          <div>
            <p><strong>Skills:</strong> ${worker.skill}</p>
            <p><strong>Category:</strong> ${worker.category}</p>
            <p><strong>Experience:</strong> ${worker.experienceYrs} years</p>
            <p><strong>Location:</strong> ${worker.location}</p>
            <p><strong>Phone:</strong> ${worker.phone}</p>
          </div>
          <div>
            <p class="price-tag">₹${worker.pricePerDay} <small>/ day</small></p>
            <p><strong>Hired:</strong> ${worker.bookingCount} time(s)</p>
            <p><strong>Rating:</strong>
              <span style="color:var(--gold);">
                <c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${worker.avgRating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach>
              </span>
              ${worker.avgRating > 0 ? worker.avgRating : 'No ratings yet'}
            </p>
            <a href="${pageContext.request.contextPath}/ratings?type=WORKER&id=${worker.workerId}" class="btn btn-outline btn-sm mt-1">View Reviews</a>
          </div>
        </div>
        <hr class="divider">
        <p><strong>About:</strong><br>${worker.bio}</p>
        <c:if test="${sessionScope.userType eq 'CLIENT' and worker.availability eq 'AVAILABLE'}">
          <div class="mt-3">
            <a href="${pageContext.request.contextPath}/bookings?action=form&type=WORKER&refId=${worker.workerId}" class="btn btn-primary">Hire This Worker</a>
          </div>
        </c:if>
      </div>
    </div>
  </div>
</div>
<%@ include file="/WEB-INF/footer.jsp" %>
