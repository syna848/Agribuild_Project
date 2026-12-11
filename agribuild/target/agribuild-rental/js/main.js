// AgriBuild Rental — Main JS

// Auto-dismiss alerts after 5 seconds
document.addEventListener('DOMContentLoaded', function () {

  // Auto-dismiss success/info alerts
  document.querySelectorAll('.alert-success, .alert-info').forEach(function (el) {
    setTimeout(function () {
      el.style.transition = 'opacity .5s';
      el.style.opacity = '0';
      setTimeout(function () { el.style.display = 'none'; }, 500);
    }, 5000);
  });

  // Confirm on delete buttons (fallback if inline onclick not used)
  document.querySelectorAll('[data-confirm]').forEach(function (el) {
    el.addEventListener('click', function (e) {
      if (!confirm(el.getAttribute('data-confirm'))) e.preventDefault();
    });
  });

  // Highlight active nav link
  var path = window.location.pathname;
  document.querySelectorAll('.nav-links a').forEach(function (a) {
    if (a.getAttribute('href') && path.includes(a.getAttribute('href').split('?')[0])) {
      a.classList.add('active');
    }
  });
});
