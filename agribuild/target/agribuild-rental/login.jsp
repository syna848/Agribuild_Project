<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Login – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="form-wrap">
      <h2 class="form-title">🌿 Login to AgriBuild</h2>

      <c:if test="${param.msg eq 'deleted'}"><div class="alert alert-info">Your account has been deleted. We hope to see you again!</div></c:if>
      <c:if test="${param.msg eq 'registered'}">
        <div class="alert alert-success">Registration successful! Please login.</div>
      </c:if>
      <c:if test="${param.msg eq 'loggedout'}">
        <div class="alert alert-info">You have been logged out.</div>
      </c:if>
      <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
      </c:if>

      <form action="${pageContext.request.contextPath}/login" method="post">
        <div class="form-group">
          <label for="email">Email Address</label>
          <input type="email" id="email" name="email" class="form-control" placeholder="you@example.com" required autofocus>
        </div>
        <div class="form-group">
          <label for="password">Password</label>
          <input type="password" id="password" name="password" class="form-control" placeholder="••••••••" required>
        </div>
        <button type="submit" class="btn btn-primary btn-block mt-2">Login</button>
      </form>

      <p class="text-center mt-2" style="font-size:.9rem;">
        Don't have an account? <a href="${pageContext.request.contextPath}/register">Register here</a>
      </p>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/footer.jsp" %>
