<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Error – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container" style="max-width:520px;text-align:center;padding-top:3rem;">
    <div style="font-size:4rem;">⚠️</div>
    <h1 style="color:var(--green-dark);margin:.5rem 0;">Something went wrong</h1>
    <p style="color:var(--muted);margin-bottom:1.5rem;">
      <c:choose>
        <c:when test="${not empty error}">${error}</c:when>
        <c:when test="${not empty requestScope['javax.servlet.error.message']}">${requestScope['javax.servlet.error.message']}</c:when>
        <c:otherwise>An unexpected error occurred. Please try again.</c:otherwise>
      </c:choose>
    </p>
    <div style="display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;">
      <a href="${pageContext.request.contextPath}/" class="btn btn-primary">Go Home</a>
      <a href="javascript:history.back()" class="btn btn-outline">Go Back</a>
    </div>
  </div>
</div>

<%@ include file="/WEB-INF/footer.jsp" %>
