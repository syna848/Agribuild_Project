package com.agribuild.servlet;

import com.agribuild.dao.MachineDAO;
import com.agribuild.model.Machine;
import com.agribuild.model.User;

import jakarta.servlet.*;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.List;
import java.util.UUID;

@MultipartConfig(maxFileSize = 5 * 1024 * 1024) // 5MB max
public class MachineServlet extends HttpServlet {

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
            MachineDAO dao = new MachineDAO();
            switch (action) {
                case "list":
                    String keyword  = req.getParameter("keyword");
                    String location = req.getParameter("location");
                    String category = req.getParameter("category");
                    List<Machine> machines;
                    if (keyword != null || location != null || (category != null && !category.isEmpty() && !"ALL".equals(category)))
                        machines = dao.searchMachines(keyword, location, category);
                    else
                        machines = dao.getAllAvailable();
                    req.setAttribute("category", category);
                    req.setAttribute("machines", machines);
                    req.setAttribute("keyword", keyword);
                    req.setAttribute("location", location);
                    req.getRequestDispatcher("/machines.jsp").forward(req, res);
                    break;

                case "view":
                    int id = Integer.parseInt(req.getParameter("id"));
                    req.setAttribute("machine", dao.findById(id));
                    req.getRequestDispatcher("/machine_detail.jsp").forward(req, res);
                    break;

                case "add":
                    requireLogin(req, res);
                    req.getRequestDispatcher("/machine_form.jsp").forward(req, res);
                    break;

                case "edit":
                    requireLogin(req, res);
                    int eid = Integer.parseInt(req.getParameter("id"));
                    req.setAttribute("machine", dao.findById(eid));
                    req.getRequestDispatcher("/machine_form.jsp").forward(req, res);
                    break;

                case "delete":
                    requireLogin(req, res);
                    User user = getUser(req);
                    int did = Integer.parseInt(req.getParameter("id"));
                    dao.deleteMachine(did, user.getUserId());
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
            MachineDAO dao = new MachineDAO();
            String idParam = req.getParameter("machineId");

            Machine m = new Machine();
            m.setOwnerId(user.getUserId());
            m.setMachineName(req.getParameter("machineName").trim());
            m.setMachineType(req.getParameter("machineType").trim());
            String cat = req.getParameter("category");
            m.setCategory(cat != null && !cat.isEmpty() ? cat : "OTHERS");
            m.setDescription(req.getParameter("description").trim());
            m.setPricePerDay(Double.parseDouble(req.getParameter("pricePerDay")));
            m.setLocation(req.getParameter("location").trim());
            m.setAvailability(req.getParameter("availability") != null ? req.getParameter("availability") : "AVAILABLE");

            // GPS coordinates for Near Me feature
            String latParam = req.getParameter("latitude");
            String lngParam = req.getParameter("longitude");
            if (latParam != null && !latParam.isEmpty() && lngParam != null && !lngParam.isEmpty()) {
                try {
                    m.setLatitude(Double.parseDouble(latParam));
                    m.setLongitude(Double.parseDouble(lngParam));
                } catch (NumberFormatException ignored) {}
            }

            // Handle image upload
            Part imagePart = req.getPart("machineImage");
            if (imagePart != null && imagePart.getSize() > 0) {
                String imagePath = saveImage(imagePart, req);
                m.setImagePath(imagePath);
            }

            if (idParam != null && !idParam.isEmpty()) {
                m.setMachineId(Integer.parseInt(idParam));
                dao.updateMachine(m);
            } else {
                dao.addMachine(m);
            }
            res.sendRedirect(req.getContextPath() + "/dashboard");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/machine_form.jsp").forward(req, res);
        }
    }

    private String saveImage(Part part, HttpServletRequest req) throws IOException {
        String uploadDir = req.getServletContext().getRealPath("/uploads");
        File dir = new File(uploadDir);
        if (!dir.exists()) dir.mkdirs();

        String originalName = part.getSubmittedFileName();
        String ext = originalName.substring(originalName.lastIndexOf('.'));
        String fileName = "machine_" + UUID.randomUUID().toString() + ext;
        part.write(uploadDir + File.separator + fileName);
        return "uploads/" + fileName;
    }

    private void requireLogin(HttpServletRequest req, HttpServletResponse res) throws IOException {
        if (getUser(req) == null) res.sendRedirect(req.getContextPath() + "/login");
    }

    private User getUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null) ? (User) s.getAttribute("loggedUser") : null;
    }
}
