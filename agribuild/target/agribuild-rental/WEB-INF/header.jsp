<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>${pageTitle != null ? pageTitle : 'AgriBuild Rental'}</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

<nav class="navbar">
  <a class="navbar-brand" href="${pageContext.request.contextPath}/">Agri<span>Build</span> Rental</a>
  <div class="nav-links">
    <c:choose>
      <c:when test="${not empty sessionScope.loggedUser}">
        <a href="${pageContext.request.contextPath}/machines?action=list">Machines</a>
        <a href="${pageContext.request.contextPath}/workers?action=list">Workers</a>
        <a href="${pageContext.request.contextPath}/dashboard">Dashboard</a>
        <a href="${pageContext.request.contextPath}/profile">
          ${sessionScope.userName}
          <span class="nav-badge">${sessionScope.userType}</span>
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn-logout">Logout</a>
      </c:when>
      <c:otherwise>
        <a href="${pageContext.request.contextPath}/machines?action=list">Machines</a>
        <a href="${pageContext.request.contextPath}/workers?action=list">Workers</a>
        <a href="${pageContext.request.contextPath}/login">Login</a>
        <a href="${pageContext.request.contextPath}/register">Register</a>
      </c:otherwise>
    </c:choose>
  </div>
</nav>
