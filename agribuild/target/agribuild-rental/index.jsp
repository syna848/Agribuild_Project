<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="AgriBuild Rental – Home"/>
<%@ include file="/WEB-INF/header.jsp" %>

<section class="hero">
  <div class="container">
    <h1>Rent Machinery &amp; Hire <span>Skilled Labor</span></h1>
    <p>A unified digital marketplace connecting farmers and contractors with machinery owners and skilled workers.</p>
    <div class="hero-btns">
      <a href="${pageContext.request.contextPath}/machines?action=list" class="btn btn-gold">Browse Machines</a>
      <a href="${pageContext.request.contextPath}/workers?action=list" class="btn btn-outline" style="color:#fff;border-color:#fff;">Find Workers</a>
      <c:if test="${empty sessionScope.loggedUser}">
        <a href="${pageContext.request.contextPath}/register" class="btn btn-primary">Get Started Free</a>
      </c:if>
    </div>
  </div>
</section>

<!-- Category Section -->
<section style="background:var(--cream);padding:2.5rem 1.5rem;">
  <div class="container">
    <h2 class="text-center mb-3" style="color:var(--green-dark);font-size:1.5rem;">Browse by Category</h2>
    <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:1.5rem;">

      <!-- Agriculture -->
      <a href="${pageContext.request.contextPath}/machines?action=list&category=AGRICULTURE" style="text-decoration:none;">
        <div style="background:linear-gradient(135deg,#1A3C34,#0D6E5E);border-radius:14px;padding:2rem;text-align:center;color:white;cursor:pointer;transition:transform .2s;box-shadow:0 4px 15px rgba(0,0,0,.15);" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='none'">
          <div style="font-size:3.5rem;margin-bottom:.8rem;">🌾</div>
          <h3 style="font-size:1.3rem;margin-bottom:.4rem;">Agriculture</h3>
          <p style="opacity:.85;font-size:.9rem;">Tractors, Harvesters, Irrigation Pumps &amp; Agricultural Workers</p>
          <div style="margin-top:1rem;background:rgba(255,255,255,.2);border-radius:8px;padding:.5rem;">Browse Agriculture →</div>
        </div>
      </a>

      <!-- Construction -->
      <a href="${pageContext.request.contextPath}/machines?action=list&category=CONSTRUCTION" style="text-decoration:none;">
        <div style="background:linear-gradient(135deg,#4a3728,#8B5E3C);border-radius:14px;padding:2rem;text-align:center;color:white;cursor:pointer;transition:transform .2s;box-shadow:0 4px 15px rgba(0,0,0,.15);" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='none'">
          <div style="font-size:3.5rem;margin-bottom:.8rem;">🏗️</div>
          <h3 style="font-size:1.3rem;margin-bottom:.4rem;">Construction</h3>
          <p style="opacity:.85;font-size:.9rem;">Excavators, Bulldozers, Cranes &amp; Construction Workers</p>
          <div style="margin-top:1rem;background:rgba(255,255,255,.2);border-radius:8px;padding:.5rem;">Browse Construction →</div>
        </div>
      </a>

      <!-- Others -->
      <a href="${pageContext.request.contextPath}/machines?action=list&category=OTHERS" style="text-decoration:none;">
        <div style="background:linear-gradient(135deg,#1a3a5c,#2980B9);border-radius:14px;padding:2rem;text-align:center;color:white;cursor:pointer;transition:transform .2s;box-shadow:0 4px 15px rgba(0,0,0,.15);" onmouseover="this.style.transform='translateY(-5px)'" onmouseout="this.style.transform='none'">
          <div style="font-size:3.5rem;margin-bottom:.8rem;">⚙️</div>
          <h3 style="font-size:1.3rem;margin-bottom:.4rem;">Others</h3>
          <p style="opacity:.85;font-size:.9rem;">Loaders, Generators, Specialized Equipment &amp; Other Skills</p>
          <div style="margin-top:1rem;background:rgba(255,255,255,.2);border-radius:8px;padding:.5rem;">Browse Others →</div>
        </div>
      </a>
    </div>
    <div class="text-center mt-3">
      <a href="${pageContext.request.contextPath}/machines?action=list" class="btn btn-outline">View All Machines</a>
      <a href="${pageContext.request.contextPath}/workers?action=list" class="btn btn-primary" style="margin-left:1rem;">View All Workers</a>
    </div>
  </div>
</section>

<section class="feature-strip">
  <div class="container">
    <h2 class="text-center mb-3" style="color:var(--green-dark);font-size:1.5rem;">Why AgriBuild Rental?</h2>
    <div class="features-grid">
      <div class="feature-box"><div class="feature-icon">🚜</div><h3>Wide Machinery Range</h3><p>Tractors, harvesters, excavators — available on-demand from verified owners.</p></div>
      <div class="feature-box"><div class="feature-icon">👷</div><h3>Skilled Workforce</h3><p>Browse and hire experienced workers by skill, category and location.</p></div>
      <div class="feature-box"><div class="feature-icon">⭐</div><h3>Ratings &amp; Reviews</h3><p>Make informed decisions with verified ratings from real clients.</p></div>
      <div class="feature-box"><div class="feature-icon">📅</div><h3>Smart Booking</h3><p>Book with date-based availability — only blocked for actual booked dates.</p></div>
      <div class="feature-box"><div class="feature-icon">📊</div><h3>Booking Count</h3><p>See how many times a machine or worker has been hired — trust the numbers.</p></div>
      <div class="feature-box"><div class="feature-icon">💰</div><h3>Transparent Pricing</h3><p>No hidden charges. Daily rates clearly listed. Total cost calculated automatically.</p></div>
      <div class="feature-box">
        <div class="feature-icon" style="font-size:0;margin-bottom:.9rem;">
          <img
            src="https://staticmap.openstreetmap.de/staticmap.php?center=17.385,78.4867&zoom=11&size=100x70&markers=17.385,78.4867,red-pushpin"
            alt="Map showing location-based discovery"
            style="width:100px;height:70px;border-radius:8px;border:2px solid #a5d6a7;object-fit:cover;display:block;margin:0 auto;"
            onerror="this.onerror=null;this.src='https://tile.openstreetmap.org/11/1353/831.png';this.style.width='70px';this.style.height='70px';"
          >
        </div>
        <h3>Location-Based Discovery</h3>
        <p>Find machines and workers closest to you — sorted by distance using GPS, so you save on travel and logistics.</p>
      </div>
    </div>
  </div>
</section>

<script>
window.addEventListener('pageshow', function(e) {
  if (e.persisted) { window.location.reload(); }
});
</script>
<%@ include file="/WEB-INF/footer.jsp" %>
