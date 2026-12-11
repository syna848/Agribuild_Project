<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="My Profile – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="form-wrap" style="max-width:520px;">
      <h2 class="form-title">👤 My Profile</h2>

      <c:if test="${param.msg eq 'updated'}">
        <div class="alert alert-success">Profile updated successfully!</div>
      </c:if>
      <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
      </c:if>

      <!-- Read-only info -->
      <div class="alert alert-info" style="font-size:.85rem;">
        <strong>Email:</strong> ${sessionScope.loggedUser.email} &nbsp;|&nbsp;
        <strong>Role:</strong> ${sessionScope.userType}
      </div>

      <form action="${pageContext.request.contextPath}/profile" method="post">
        <div class="form-group">
          <label>Full Name</label>
          <input type="text" name="fullName" class="form-control" value="${sessionScope.loggedUser.fullName}" required>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label>Phone Number</label>
            <input type="tel" name="phone" class="form-control" value="${sessionScope.loggedUser.phone}" pattern="[0-9]{10}" minlength="10" maxlength="10" title="Enter exactly 10 digits" placeholder="10-digit mobile" required oninput="this.value=this.value.replace(/[^0-9]/g,'')">
          </div>
          <div class="form-group">
            <label>Location</label>
            <input type="text" name="location" class="form-control" value="${sessionScope.loggedUser.location}">
          </div>
        </div>
        <button type="submit" class="btn btn-primary btn-block mt-2">Save Changes</button>
      </form>

      <hr class="divider">

      <!-- Delete Account -->
      <div style="border:1.5px solid #e53935;border-radius:8px;padding:1rem;background:#fff8f8;margin-bottom:1rem;">
        <h4 style="color:#c62828;margin:0 0 .4rem;font-size:.95rem;">⚠️ Danger Zone</h4>
        <p style="font-size:.82rem;color:#555;margin:0 0 .8rem;">Permanently deletes your account, all your bookings, machines/worker profiles. This cannot be undone.</p>
        <form action="${pageContext.request.contextPath}/profile" method="post" onsubmit="return confirm('Are you absolutely sure? This will permanently delete your account and ALL your data. This cannot be undone.')">
          <input type="hidden" name="action" value="deleteAccount">
          <button type="submit" class="btn btn-danger btn-sm">🗑 Delete My Account</button>
        </form>
      </div>

      <p class="text-center">
        <a href="${pageContext.request.contextPath}/dashboard">← Back to Dashboard</a>
      </p>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/footer.jsp" %>
