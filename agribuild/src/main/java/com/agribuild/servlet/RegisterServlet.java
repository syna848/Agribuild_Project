package com.agribuild.servlet;

import com.agribuild.dao.UserDAO;
import com.agribuild.model.User;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.regex.Pattern;

public class RegisterServlet extends HttpServlet {

    // Password must have min 6 chars, at least one uppercase, one lowercase, one special char
    private static final Pattern PASSWORD_PATTERN =
        Pattern.compile("^(?=.*[a-z])(?=.*[A-Z])(?=.*[^a-zA-Z0-9]).{6,}$");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String fullName  = req.getParameter("fullName").trim();
        String email     = req.getParameter("email").trim().toLowerCase();
        String password  = req.getParameter("password");
        String phone     = req.getParameter("phone").trim();
        String location  = req.getParameter("location").trim();
        String userType  = req.getParameter("userType");

        if (fullName.isEmpty() || email.isEmpty() || password.isEmpty() || userType == null) {
            req.setAttribute("error", "All fields are required.");
            req.getRequestDispatcher("/register.jsp").forward(req, res);
            return;
        }

        // Phone validation: exactly 10 digits
        if (phone.isEmpty() || !phone.matches("[0-9]{10}")) {
            req.setAttribute("error", "Phone number must be exactly 10 digits (numbers only).");
            req.getRequestDispatcher("/register.jsp").forward(req, res);
            return;
        }

        // Password strength validation
        if (!PASSWORD_PATTERN.matcher(password).matches()) {
            req.setAttribute("error",
                "Password must be at least 6 characters and include at least one uppercase letter, one lowercase letter, and one special character (e.g. @, #, !, $).");
            req.getRequestDispatcher("/register.jsp").forward(req, res);
            return;
        }

        try {
            UserDAO dao = new UserDAO();
            if (dao.emailExists(email)) {
                req.setAttribute("error", "Email already registered. Please login.");
                req.getRequestDispatcher("/register.jsp").forward(req, res);
                return;
            }
            User user = new User();
            user.setFullName(fullName);
            user.setEmail(email);
            user.setPassword(password);
            user.setPhone(phone);
            user.setLocation(location);
            user.setUserType(userType);

            int id = dao.register(user);
            if (id > 0) {
                res.sendRedirect(req.getContextPath() + "/login?msg=registered");
            } else {
                req.setAttribute("error", "Registration failed. Please try again.");
                req.getRequestDispatcher("/register.jsp").forward(req, res);
            }
        } catch (Exception e) {
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/register.jsp").forward(req, res);
        }
    }
}
