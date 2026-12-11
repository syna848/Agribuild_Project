package com.agribuild.servlet;

import com.agribuild.dao.*;
import com.agribuild.model.*;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        // Prevent browser from caching the dashboard (ensures fresh DB data after deletions)
        res.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        res.setHeader("Pragma", "no-cache");
        res.setDateHeader("Expires", 0);

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("loggedUser") == null) {
            res.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        User user = (User) session.getAttribute("loggedUser");
        String type = user.getUserType();

        // Pass server-side current time in millis so JSPs can compare booking start dates
        // (JSTL EL cannot call static methods like System.currentTimeMillis())
        req.setAttribute("todayMs", System.currentTimeMillis());

        try {
            BookingDAO bookingDAO = new BookingDAO();
            MachineDAO machineDAO = new MachineDAO();
            WorkerDAO  workerDAO  = new WorkerDAO();

            switch (type) {
                case "CLIENT":
                    req.setAttribute("myBookings", bookingDAO.getByClient(user.getUserId()));
                    req.setAttribute("availableMachines", machineDAO.getAllAvailable());
                    req.setAttribute("availableWorkers",  workerDAO.getAllAvailable());
                    req.getRequestDispatcher("/dashboard_client.jsp").forward(req, res);
                    break;

                case "OWNER":
                    req.setAttribute("myMachines",    machineDAO.getByOwner(user.getUserId()));
                    req.setAttribute("ownerBookings", bookingDAO.getByOwner(user.getUserId()));
                    req.getRequestDispatcher("/dashboard_owner.jsp").forward(req, res);
                    break;

                case "WORKER":
                    // FIX: Load ALL profiles for this worker user (supports multiple skill profiles)
                    List<Worker> myProfiles = workerDAO.getAllByUserId(user.getUserId());
                    req.setAttribute("myProfiles", myProfiles);

                    // Primary profile = first one (most recently created)
                    Worker primaryProfile = myProfiles.isEmpty() ? null : myProfiles.get(0);
                    req.setAttribute("workerProfile", primaryProfile);

                    // FIX: Collect bookings across ALL profiles of this user
                    List<Booking> allWorkerBookings = new java.util.ArrayList<>();
                    for (Worker wp : myProfiles) {
                        allWorkerBookings.addAll(bookingDAO.getByWorker(wp.getWorkerId()));
                    }
                    // Sort by created_at descending
                    allWorkerBookings.sort((a, b) -> {
                        if (a.getCreatedAt() == null || b.getCreatedAt() == null) return 0;
                        return b.getCreatedAt().compareTo(a.getCreatedAt());
                    });
                    req.setAttribute("workerBookings", allWorkerBookings);
                    req.getRequestDispatcher("/dashboard_worker.jsp").forward(req, res);
                    break;

                default:
                    res.sendRedirect(req.getContextPath() + "/login");
            }
        } catch (Exception e) {
            req.setAttribute("error", "Error loading dashboard: " + e.getMessage());
            req.getRequestDispatcher("/error.jsp").forward(req, res);
        }
    }
}
