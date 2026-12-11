package com.agribuild.servlet;

import com.agribuild.dao.UserDAO;
import com.agribuild.model.User;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;

public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        req.setAttribute("profileUser", user);
        req.getRequestDispatcher("/profile.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = getUser(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }

        // Handle delete account action
        String action = req.getParameter("action");
        if ("deleteAccount".equals(action)) {
            try {
                new UserDAO().deleteAccount(user.getUserId());
                HttpSession sess = req.getSession(false);
                if (sess != null) sess.invalidate();
                res.sendRedirect(req.getContextPath() + "/login?msg=deleted");
            } catch (Exception e) {
                req.setAttribute("error", "Could not delete account: " + e.getMessage());
                req.getRequestDispatcher("/profile.jsp").forward(req, res);
            }
            return;
        }

        try {
            String phone = req.getParameter("phone").trim();
            if (!phone.isEmpty() && !phone.matches("[0-9]{10}")) {
                req.setAttribute("error", "Phone number must be exactly 10 digits.");
                req.getRequestDispatcher("/profile.jsp").forward(req, res);
                return;
            }
            user.setFullName(req.getParameter("fullName").trim());
            user.setPhone(phone);
            user.setLocation(req.getParameter("location").trim());

            new UserDAO().updateProfile(user);

            // Refresh session
            HttpSession session = req.getSession(false);
            session.setAttribute("loggedUser", user);
            session.setAttribute("userName", user.getFullName());

            res.sendRedirect(req.getContextPath() + "/profile?msg=updated");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/profile.jsp").forward(req, res);
        }
    }

    private User getUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null) ? (User) s.getAttribute("loggedUser") : null;
    }
}
