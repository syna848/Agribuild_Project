<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="${machine.machineName} – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>
<div class="page-wrap">
  <div class="container" style="max-width:720px;">
    <a href="${pageContext.request.contextPath}/machines?action=list" style="font-size:.88rem;color:var(--muted);">← Back to Machines</a>
    <div class="card mt-2">
      <c:if test="${not empty machine.imagePath}">
        <img src="${pageContext.request.contextPath}/${machine.imagePath}" style="width:100%;height:220px;object-fit:cover;">
      </c:if>
      <div class="card-header" style="font-size:1.2rem;">
        ${machine.machineName}
        <span class="badge badge-${machine.availability.toLowerCase()}" style="margin-left:.7rem;">${machine.availability}</span>
        <span style="background:rgba(255,255,255,.2);color:white;padding:2px 8px;border-radius:99px;font-size:.75rem;margin-left:.4rem;">${machine.category}</span>
      </div>
      <div class="card-body">
        <div class="form-row">
          <div>
            <p><strong>Type:</strong> ${machine.machineType}</p>
            <p><strong>Category:</strong> ${machine.category}</p>
            <p><strong>Location:</strong> ${machine.location}</p>
            <p><strong>Owner:</strong> ${machine.ownerName}</p>
            <p><strong>Owner Phone:</strong> ${machine.ownerPhone}</p>
          </div>
          <div>
            <p class="price-tag">₹${machine.pricePerDay} <small>/ day</small></p>
            <p><strong>Booked:</strong> ${machine.bookingCount} time(s)</p>
            <p><strong>Rating:</strong>
              <span style="color:var(--gold);">
                <c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${machine.avgRating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach>
              </span>
              ${machine.avgRating > 0 ? machine.avgRating : 'No ratings yet'}
            </p>
            <a href="${pageContext.request.contextPath}/ratings?type=MACHINE&id=${machine.machineId}" class="btn btn-outline btn-sm mt-1">View Reviews</a>
          </div>
        </div>
        <hr class="divider">
        <p><strong>Description:</strong><br>${machine.description}</p>
        <c:if test="${sessionScope.userType eq 'CLIENT' and machine.availability eq 'AVAILABLE'}">
          <div class="mt-3">
            <a href="${pageContext.request.contextPath}/bookings?action=form&type=MACHINE&refId=${machine.machineId}" class="btn btn-primary">Book This Machine</a>
          </div>
        </c:if>
      </div>
    </div>
  </div>
</div>
<%@ include file="/WEB-INF/footer.jsp" %>
