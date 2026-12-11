<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="pageTitle" value="Register – AgriBuild Rental"/>
<%@ include file="/WEB-INF/header.jsp" %>

<div class="page-wrap">
  <div class="container">
    <div class="form-wrap" style="max-width:560px;">
      <h2 class="form-title">🌱 Create an Account</h2>

      <c:if test="${not empty error}">
        <div class="alert alert-danger">${error}</div>
      </c:if>

      <form action="${pageContext.request.contextPath}/register" method="post">
        <div class="form-group">
          <label for="fullName">Full Name</label>
          <input type="text" id="fullName" name="fullName" class="form-control" placeholder="Your full name" required>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label for="email">Email Address</label>
            <input type="email" id="email" name="email" class="form-control" placeholder="you@example.com" required>
          </div>
          <div class="form-group">
            <label for="phone">Phone Number</label>
            <input type="tel" id="phone" name="phone" class="form-control" placeholder="10-digit mobile number" pattern="[0-9]{10}" minlength="10" maxlength="10" title="Enter exactly 10 digits" required oninput="this.value=this.value.replace(/[^0-9]/g,'')">
          </div>
        </div>
        <div class="form-group">
          <label for="password">Password</label>
          <input type="password" id="password" name="password" class="form-control"
                 placeholder="Min 6 chars, 1 uppercase, 1 lowercase, 1 special char"
                 required minlength="6" oninput="checkPasswordStrength(this.value)">
          <div id="pwd-rules" style="margin-top:.4rem;font-size:.8rem;line-height:1.8;">
            <span id="rule-len"  style="color:#aaa;">✗ Minimum 6 characters</span><br>
            <span id="rule-upper" style="color:#aaa;">✗ At least one uppercase letter (A–Z)</span><br>
            <span id="rule-lower" style="color:#aaa;">✗ At least one lowercase letter (a–z)</span><br>
            <span id="rule-special" style="color:#aaa;">✗ At least one special character (@, #, !, $, etc.)</span>
          </div>
        </div>
        <div class="form-row">
          <div class="form-group">
            <label for="location">Location (City/Village)</label>
            <input type="text" id="location" name="location" class="form-control" placeholder="e.g. Hyderabad">
          </div>
          <div class="form-group">
            <label for="userType">Register As</label>
            <select id="userType" name="userType" class="form-control" required>
              <option value="">-- Select Role --</option>
              <option value="CLIENT">Client (Farmer / Contractor)</option>
              <option value="OWNER">Machinery Owner</option>
              <option value="WORKER">Skilled Worker</option>
            </select>
          </div>
        </div>

        <div id="workerHint" class="alert alert-info" style="display:none;font-size:.83rem;">
          As a <strong>Skilled Worker</strong>, after registration you can fill in your skill details from your Dashboard.
        </div>

        <button type="submit" class="btn btn-primary btn-block mt-2">Create Account</button>
      </form>

      <p class="text-center mt-2" style="font-size:.9rem;">
        Already registered? <a href="${pageContext.request.contextPath}/login">Login here</a>
      </p>
    </div>
  </div>
</div>

<script>
document.getElementById('userType').addEventListener('change', function(){
  document.getElementById('workerHint').style.display = this.value === 'WORKER' ? 'block' : 'none';
});

function checkPasswordStrength(val) {
  var ruleColor = function(id, ok) {
    document.getElementById(id).style.color = ok ? '#1F5C2E' : '#aaa';
    document.getElementById(id).textContent = (ok ? '✓' : '✗') + document.getElementById(id).textContent.substring(1);
  };
  ruleColor('rule-len',     val.length >= 6);
  ruleColor('rule-upper',   /[A-Z]/.test(val));
  ruleColor('rule-lower',   /[a-z]/.test(val));
  ruleColor('rule-special', /[^a-zA-Z0-9]/.test(val));
}
</script>

<%@ include file="/WEB-INF/footer.jsp" %>
