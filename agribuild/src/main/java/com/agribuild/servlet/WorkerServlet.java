package com.agribuild.servlet;

import com.agribuild.dao.WorkerDAO;
import com.agribuild.model.User;
import com.agribuild.model.Worker;

import jakarta.servlet.*;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.List;
import java.util.UUID;

@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class WorkerServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // Prevent browser/proxy caching so DB deletions are always reflected
        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        res.setHeader("Pragma", "no-cache");
        res.setDateHeader("Expires", 0);

        String action = req.getParameter("action");
        if (action == null) action = "list";

        try {
            WorkerDAO dao = new WorkerDAO();
            switch (action) {
                case "list":
                    String skill    = req.getParameter("skill");
                    String location = req.getParameter("location");
                    String category = req.getParameter("category");
                    List<Worker> workers;
                    if (skill != null || location != null || (category != null && !category.isEmpty() && !"ALL".equals(category)))
                        workers = dao.searchWorkers(skill, location, category);
                    else
                        workers = dao.getAllAvailable();
                    req.setAttribute("category", category);
                    req.setAttribute("workers", workers);
                    req.setAttribute("skill", skill);
                    req.setAttribute("location", location);
                    req.getRequestDispatcher("/workers.jsp").forward(req, res);
                    break;

                case "view":
                    int id = Integer.parseInt(req.getParameter("id"));
                    req.setAttribute("worker", dao.findById(id));
                    req.getRequestDispatcher("/worker_detail.jsp").forward(req, res);
                    break;

                case "profile":
                    // Edit an existing profile by workerId
                    User user = getUser(req);
                    if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
                    String wid = req.getParameter("workerId");
                    if (wid != null && !wid.isEmpty()) {
                        Worker existing = dao.findById(Integer.parseInt(wid));
                        req.setAttribute("workerProfile", existing);
                    }
                    req.getRequestDispatcher("/worker_form.jsp").forward(req, res);
                    break;

                case "add":
                    // Add a NEW skill profile (like adding a new machine)
                    User addUser = getUser(req);
                    if (addUser == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
                    req.setAttribute("workerProfile", null); // blank form
                    req.getRequestDispatcher("/worker_form.jsp").forward(req, res);
                    break;

                case "delete":
                    User delUser = getUser(req);
                    if (delUser == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
                    int delId = Integer.parseInt(req.getParameter("workerId"));
                    dao.deleteProfile(delId, delUser.getUserId());
                    res.sendRedirect(req.getContextPath() + "/dashboard");
                    break;
            }
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/error.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = getUser(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }

        try {
            WorkerDAO dao = new WorkerDAO();
            String idParam = req.getParameter("workerId");

            Worker w = new Worker();
            w.setUserId(user.getUserId());
            w.setSkill(req.getParameter("skill").trim());
            String wcat = req.getParameter("category");
            w.setCategory(wcat != null && !wcat.isEmpty() ? wcat : "OTHERS");
            w.setExperienceYrs(Integer.parseInt(req.getParameter("experienceYrs")));
            w.setPricePerDay(Double.parseDouble(req.getParameter("pricePerDay")));
            w.setLocation(req.getParameter("location").trim());
            w.setBio(req.getParameter("bio") != null ? req.getParameter("bio").trim() : "");

            // GPS coordinates for Near Me feature
            String wLatParam = req.getParameter("latitude");
            String wLngParam = req.getParameter("longitude");
            if (wLatParam != null && !wLatParam.isEmpty() && wLngParam != null && !wLngParam.isEmpty()) {
                try {
                    w.setLatitude(Double.parseDouble(wLatParam));
                    w.setLongitude(Double.parseDouble(wLngParam));
                } catch (NumberFormatException ignored) {}
            }

            // Handle image upload
            Part imagePart = req.getPart("workerImage");
            if (imagePart != null && imagePart.getSize() > 0) {
                w.setImagePath(saveImage(imagePart, req));
            } else if (idParam != null && !idParam.isEmpty()) {
                // Keep existing image
                Worker existing = dao.findById(Integer.parseInt(idParam));
                if (existing != null) w.setImagePath(existing.getImagePath());
            }

            if (idParam != null && !idParam.isEmpty()) {
                // Update existing profile
                w.setWorkerId(Integer.parseInt(idParam));
                dao.updateProfile(w);
            } else {
                // Create new profile
                dao.createProfile(w);
            }
            res.sendRedirect(req.getContextPath() + "/dashboard");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/worker_form.jsp").forward(req, res);
        }
    }

    private String saveImage(Part part, HttpServletRequest req) throws IOException {
        String uploadDir = req.getServletContext().getRealPath("/uploads");
        File dir = new File(uploadDir);
        if (!dir.exists()) dir.mkdirs();
        String originalName = part.getSubmittedFileName();
        String ext = originalName.contains(".") ? originalName.substring(originalName.lastIndexOf('.')) : ".jpg";
        String fileName = "worker_" + UUID.randomUUID().toString() + ext;
        part.write(uploadDir + File.separator + fileName);
        return "uploads/" + fileName;
    }

    private User getUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null) ? (User) s.getAttribute("loggedUser") : null;
    }
}
