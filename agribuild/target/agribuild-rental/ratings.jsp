<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Reviews – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container" style="max-width:700px;">
    <a href="javascript:history.back()" style="font-size:.88rem;color:var(--muted);">← Back</a>
    <h2 style="color:var(--green-dark);margin:1rem 0;">⭐ Reviews &amp; Ratings</h2>

    <c:choose>
      <c:when test="${empty ratings}">
        <div class="empty-state"><div class="icon">⭐</div><p>No reviews yet.</p></div>
      </c:when>
      <c:otherwise>
        <c:forEach var="r" items="${ratings}">
          <div class="card mb-2">
            <div class="card-body">
              <div class="flex-between">
                <div>
                  <span style="color:var(--gold);font-size:1.3rem;">
                    <c:forEach begin="1" end="5" var="s"><c:choose><c:when test="${r.rating >= s}">★</c:when><c:otherwise>☆</c:otherwise></c:choose></c:forEach>
                  </span>
                  <strong style="margin-left:.5rem;">${r.rating}/5</strong>
                </div>
                <span style="color:var(--muted);font-size:.8rem;">${r.createdAt}</span>
              </div>
              <c:if test="${not empty r.review}">
                <p style="margin-top:.5rem;color:var(--text);">${r.review}</p>
              </c:if>
            </div>
          </div>
        </c:forEach>
      </c:otherwise>
    </c:choose>
  </div>
</div>
<%@ include file="/WEB-INF/footer.jsp" %>
