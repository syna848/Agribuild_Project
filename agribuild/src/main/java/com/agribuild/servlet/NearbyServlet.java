package com.agribuild.servlet;

import com.agribuild.dao.MachineDAO;
import com.agribuild.dao.WorkerDAO;
import com.agribuild.model.Machine;
import com.agribuild.model.Worker;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.List;

/**
 * NearbyServlet – /nearby
 *
 * GET  /nearby?lat=17.38&lng=78.48&radius=50&type=ALL|MACHINE|WORKER
 *      Returns JSON with { machines: [...], workers: [...] }
 *
 * Also serves the nearby.jsp page when no lat/lng params are provided.
 */
public class NearbyServlet extends HttpServlet {

    private static final double DEFAULT_RADIUS_KM = 50.0;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        String latParam = req.getParameter("lat");
        String lngParam = req.getParameter("lng");

        // No coords yet – serve the map page
        if (latParam == null || lngParam == null || latParam.isEmpty() || lngParam.isEmpty()) {
            req.getRequestDispatcher("/nearby.jsp").forward(req, res);
            return;
        }

        // JSON API branch
        res.setContentType("application/json;charset=UTF-8");
        res.setHeader("Cache-Control", "no-cache");

        try {
            double lat    = Double.parseDouble(latParam);
            double lng    = Double.parseDouble(lngParam);
            double radius = DEFAULT_RADIUS_KM;
            String rParam = req.getParameter("radius");
            if (rParam != null && !rParam.isEmpty()) {
                radius = Math.min(Double.parseDouble(rParam), 500.0); // cap at 500 km
            }
            String type = req.getParameter("type");
            if (type == null || type.isEmpty()) type = "ALL";
            String showAll = req.getParameter("showall");
            boolean isShowAll = "1".equals(showAll);

            MachineDAO machineDAO = new MachineDAO();
            WorkerDAO  workerDAO  = new WorkerDAO();

            List<Machine> machines = java.util.Collections.emptyList();
            List<Worker>  workers  = java.util.Collections.emptyList();

            if (isShowAll) {
                // Map View: return ALL available machines/workers with coords, compute distance for display
                if ("ALL".equals(type) || "MACHINE".equals(type)) {
                    machines = machineDAO.getAllWithCoords();
                    for (Machine m : machines) {
                        if (m.getLatitude() != null && m.getLongitude() != null)
                            m.setDistanceKm(haversine(lat, lng, m.getLatitude(), m.getLongitude()));
                    }
                }
                if ("ALL".equals(type) || "WORKER".equals(type)) {
                    workers = workerDAO.getAllWithCoords();
                    for (Worker w : workers) {
                        if (w.getLatitude() != null && w.getLongitude() != null)
                            w.setDistanceKm(haversine(lat, lng, w.getLatitude(), w.getLongitude()));
                    }
                }
            } else {
                if ("ALL".equals(type) || "MACHINE".equals(type)) {
                    machines = machineDAO.getNearby(lat, lng, radius);
                }
                if ("ALL".equals(type) || "WORKER".equals(type)) {
                    workers = workerDAO.getNearby(lat, lng, radius);
                }
            }

            StringBuilder sb = new StringBuilder();
            sb.append("{\"machines\":[");
            for (int i = 0; i < machines.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append(toJson(machines.get(i), req));
            }
            sb.append("],\"workers\":[");
            for (int i = 0; i < workers.size(); i++) {
                if (i > 0) sb.append(",");
                sb.append(toJson(workers.get(i), req));
            }
            sb.append("]}");

            PrintWriter out = res.getWriter();
            out.print(sb.toString());
            out.flush();

        } catch (NumberFormatException e) {
            res.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            res.getWriter().print("{\"error\":\"Invalid lat/lng/radius parameter\"}");
        } catch (Exception e) {
            res.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            res.getWriter().print("{\"error\":" + jsonStr(e.getMessage()) + "}");
        }
    }

    // ── JSON helpers ─────────────────────────────────────────────────────────

    private String toJson(Machine m, HttpServletRequest req) {
        String ctx = req.getContextPath();
        String bookingUrl = ctx + "/bookings?action=form&type=MACHINE&refId=" + m.getMachineId();
        String detailUrl  = ctx + "/machines?action=view&id=" + m.getMachineId();
        String imgUrl     = (m.getImagePath() != null && !m.getImagePath().isEmpty())
                            ? ctx + "/" + m.getImagePath() : "";
        return "{"
            + "\"id\":"          + m.getMachineId()                + ","
            + "\"type\":\"MACHINE\","
            + "\"name\":"        + jsonStr(m.getMachineName())      + ","
            + "\"subType\":"     + jsonStr(m.getMachineType())      + ","
            + "\"category\":"    + jsonStr(m.getCategory())         + ","
            + "\"location\":"    + jsonStr(m.getLocation())         + ","
            + "\"ownerName\":"   + jsonStr(m.getOwnerName())        + ","
            + "\"ownerPhone\":"  + jsonStr(m.getOwnerPhone())       + ","
            + "\"price\":"       + m.getPricePerDay()               + ","
            + "\"avgRating\":"   + m.getAvgRating()                 + ","
            + "\"bookingCount\":" + m.getBookingCount()             + ","
            + "\"availability\":" + jsonStr(m.getAvailability())    + ","
            + "\"distanceKm\":"  + String.format("%.2f", m.getDistanceKm()) + ","
            + "\"lat\":"         + m.getLatitude()                  + ","
            + "\"lng\":"         + m.getLongitude()                 + ","
            + "\"imgUrl\":"      + jsonStr(imgUrl)                  + ","
            + "\"bookingUrl\":"  + jsonStr(bookingUrl)              + ","
            + "\"detailUrl\":"   + jsonStr(detailUrl)
            + "}";
    }

    private String toJson(Worker w, HttpServletRequest req) {
        String ctx = req.getContextPath();
        String bookingUrl = ctx + "/bookings?action=form&type=WORKER&refId=" + w.getWorkerId();
        String detailUrl  = ctx + "/workers?action=view&id=" + w.getWorkerId();
        String imgUrl     = (w.getImagePath() != null && !w.getImagePath().isEmpty())
                            ? ctx + "/" + w.getImagePath() : "";
        return "{"
            + "\"id\":"          + w.getWorkerId()                  + ","
            + "\"type\":\"WORKER\","
            + "\"name\":"        + jsonStr(w.getFullName())          + ","
            + "\"subType\":"     + jsonStr(w.getSkill())             + ","
            + "\"category\":"    + jsonStr(w.getCategory())          + ","
            + "\"location\":"    + jsonStr(w.getLocation())          + ","
            + "\"phone\":"       + jsonStr(w.getPhone())             + ","
            + "\"price\":"       + w.getPricePerDay()                + ","
            + "\"avgRating\":"   + w.getAvgRating()                  + ","
            + "\"bookingCount\":" + w.getBookingCount()              + ","
            + "\"experienceYrs\":" + w.getExperienceYrs()            + ","
            + "\"availability\":" + jsonStr(w.getAvailability())     + ","
            + "\"distanceKm\":"  + String.format("%.2f", w.getDistanceKm()) + ","
            + "\"lat\":"         + w.getLatitude()                   + ","
            + "\"lng\":"         + w.getLongitude()                  + ","
            + "\"imgUrl\":"      + jsonStr(imgUrl)                   + ","
            + "\"bookingUrl\":"  + jsonStr(bookingUrl)               + ","
            + "\"detailUrl\":"   + jsonStr(detailUrl)
            + "}";
    }

    private double haversine(double lat1, double lon1, double lat2, double lon2) {
        final double R = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1), dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat/2)*Math.sin(dLat/2) + Math.cos(Math.toRadians(lat1))*Math.cos(Math.toRadians(lat2))*Math.sin(dLon/2)*Math.sin(dLon/2);
        return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    }

    private String jsonStr(String s) {
        if (s == null) return "\"\"";
        return "\"" + s.replace("\\", "\\\\")
                       .replace("\"", "\\\"")
                       .replace("\n", "\\n")
                       .replace("\r", "\\r") + "\"";
    }
}
