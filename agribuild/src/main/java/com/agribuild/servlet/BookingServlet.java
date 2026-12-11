package com.agribuild.servlet;
import com.agribuild.dao.*;
import com.agribuild.model.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

public class BookingServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        User user = getUser(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String action = req.getParameter("action");
        if (action == null) action = "form";
        try {
            BookingDAO dao = new BookingDAO();
            switch (action) {
                case "form":
                    String type = req.getParameter("type"), refId = req.getParameter("refId");
                    req.setAttribute("bookingType", type); req.setAttribute("refId", refId);
                    if ("MACHINE".equals(type) && refId != null) req.setAttribute("machine", new MachineDAO().findById(Integer.parseInt(refId)));
                    else if ("WORKER".equals(type) && refId != null) req.setAttribute("worker", new WorkerDAO().findById(Integer.parseInt(refId)));
                    req.getRequestDispatcher("/booking_form.jsp").forward(req, res);
                    break;

                case "updateStatus":
                    int bookingId = Integer.parseInt(req.getParameter("id"));
                    String status = req.getParameter("status");
                    Booking bUpd = dao.findById(bookingId);
                    if (bUpd == null) { res.sendRedirect(req.getContextPath() + "/dashboard"); return; }

                    if ("CONFIRMED".equals(status)) {
                        dao.confirmAndCancelConflicts(bookingId);
                    } else if ("IN_PROGRESS".equals(status)) {
                        // Enforce: cannot start before start_date
                        LocalDate today = LocalDate.now();
                        LocalDate startDate = bUpd.getStartDate().toLocalDate();
                        if (today.isBefore(startDate)) {
                            req.getSession().setAttribute("dashMsg", "cannotStart");
                            res.sendRedirect(req.getContextPath() + "/dashboard");
                            return;
                        }
                        dao.updateStatus(bookingId, status);
                    } else {
                        dao.updateStatus(bookingId, status);
                    }
                    res.sendRedirect(req.getContextPath() + "/dashboard");
                    break;

                // Worker/Owner marks work done early — recalculates cost by actual days worked
                case "earlyComplete":
                    int ecId = Integer.parseInt(req.getParameter("id"));
                    Booking ecB = dao.findById(ecId);
                    if (ecB != null && "IN_PROGRESS".equals(ecB.getStatus())) {
                        LocalDate startL = ecB.getStartDate().toLocalDate();
                        LocalDate todayL = LocalDate.now();
                        long daysWorked = Math.max(1, ChronoUnit.DAYS.between(startL, todayL) + 1);
                        long origDays = Math.max(1, ChronoUnit.DAYS.between(startL, ecB.getEndDate().toLocalDate()));
                        double pricePerDay = ecB.getTotalCost() / origDays;
                        double newCost = pricePerDay * daysWorked;
                        dao.earlyComplete(ecId, newCost, Date.valueOf(todayL));
                    }
                    res.sendRedirect(req.getContextPath() + "/dashboard");
                    break;

                // Client extends end date — show extend form
                case "extendBooking":
                    req.setAttribute("booking", dao.findById(Integer.parseInt(req.getParameter("id"))));
                    req.getRequestDispatcher("/extend_booking.jsp").forward(req, res);
                    break;

                case "rate":
                    req.setAttribute("booking", dao.findById(Integer.parseInt(req.getParameter("id"))));
                    req.getRequestDispatcher("/rate_form.jsp").forward(req, res);
                    break;
            }
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/error.jsp").forward(req, res);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = getUser(req);
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        String action = req.getParameter("action");

        try {
            if ("submitRating".equals(action)) {
                int bookingId = Integer.parseInt(req.getParameter("bookingId"));
                double rating = Double.parseDouble(req.getParameter("rating"));
                String review = req.getParameter("review");
                Booking b = new BookingDAO().findById(bookingId);
                RatingDAO rdao = new RatingDAO();
                if (b != null && !rdao.hasRated(bookingId, user.getUserId())) {
                    Rating r = new Rating();
                    r.setBookingId(bookingId); r.setClientId(user.getUserId());
                    r.setBookingType(b.getBookingType()); r.setRating(rating); r.setReview(review);
                    if ("MACHINE".equals(b.getBookingType())) r.setMachineId(b.getMachineId());
                    else r.setWorkerId(b.getWorkerId());
                    rdao.addRating(r);
                }
                res.sendRedirect(req.getContextPath() + "/dashboard?msg=rated");
                return;
            }

            if ("doExtend".equals(action)) {
                int bookingId = Integer.parseInt(req.getParameter("bookingId"));
                String newEndStr = req.getParameter("newEndDate");
                BookingDAO bookingDAO = new BookingDAO();
                Booking b = bookingDAO.findById(bookingId);
                if (b != null && "IN_PROGRESS".equals(b.getStatus()) && b.getClientId() == user.getUserId()) {
                    Date newEnd = Date.valueOf(newEndStr);
                    if (!newEnd.after(b.getEndDate())) {
                        req.setAttribute("error", "New end date must be after the current end date.");
                        req.setAttribute("booking", b);
                        req.getRequestDispatcher("/extend_booking.jsp").forward(req, res);
                        return;
                    }
                    LocalDate startL = b.getStartDate().toLocalDate();
                    long origDays = Math.max(1, ChronoUnit.DAYS.between(startL, b.getEndDate().toLocalDate()));
                    double pricePerDay = b.getTotalCost() / origDays;
                    long newDays = Math.max(1, ChronoUnit.DAYS.between(startL, newEnd.toLocalDate()));
                    double newCost = pricePerDay * newDays;
                    bookingDAO.extendBooking(bookingId, newEnd, newCost);
                }
                res.sendRedirect(req.getContextPath() + "/dashboard?msg=extended");
                return;
            }

            // Create booking
            String bookingType = req.getParameter("bookingType"), refIdStr = req.getParameter("refId");
            String startStr = req.getParameter("startDate"), endStr = req.getParameter("endDate");
            String notes = req.getParameter("notes");
            Date startDate = Date.valueOf(startStr), endDate = Date.valueOf(endStr);
            int refId = Integer.parseInt(refIdStr);

            // Server-side validation: reject past dates (client can bypass JS min= attribute)
            LocalDate today = LocalDate.now();
            if (startDate.toLocalDate().isBefore(today)) {
                req.setAttribute("error","Start date cannot be in the past. Please select today or a future date.");
                req.setAttribute("bookingType",bookingType); req.setAttribute("refId",refIdStr);
                if ("MACHINE".equals(bookingType)) req.setAttribute("machine", new MachineDAO().findById(refId));
                else req.setAttribute("worker", new WorkerDAO().findById(refId));
                req.getRequestDispatcher("/booking_form.jsp").forward(req, res); return;
            }

            if (endDate.before(startDate)) {
                req.setAttribute("error","End date cannot be before start date.");
                req.setAttribute("bookingType",bookingType); req.setAttribute("refId",refIdStr);
                if ("MACHINE".equals(bookingType)) req.setAttribute("machine", new MachineDAO().findById(refId));
                else req.setAttribute("worker", new WorkerDAO().findById(refId));
                req.getRequestDispatcher("/booking_form.jsp").forward(req, res); return;
            }

            BookingDAO bookingDAO = new BookingDAO();
            if ("MACHINE".equals(bookingType) && bookingDAO.hasMachineDateClash(refId, startDate, endDate)) {
                req.setAttribute("error","This machine is already confirmed/in-progress for these dates. Please choose different dates.");
                req.setAttribute("bookingType",bookingType); req.setAttribute("refId",refIdStr);
                req.setAttribute("machine", new MachineDAO().findById(refId));
                req.getRequestDispatcher("/booking_form.jsp").forward(req, res); return;
            }
            if ("WORKER".equals(bookingType) && bookingDAO.hasWorkerDateClash(refId, startDate, endDate)) {
                req.setAttribute("error","This worker is already confirmed/in-progress for these dates. Please choose different dates.");
                req.setAttribute("bookingType",bookingType); req.setAttribute("refId",refIdStr);
                req.setAttribute("worker", new WorkerDAO().findById(refId));
                req.getRequestDispatcher("/booking_form.jsp").forward(req, res); return;
            }

            long days = Math.max(1,(endDate.getTime()-startDate.getTime())/(1000*60*60*24));
            double pricePerDay = 0;
            Booking booking = new Booking();
            booking.setClientId(user.getUserId()); booking.setBookingType(bookingType);
            booking.setStartDate(startDate); booking.setEndDate(endDate); booking.setNotes(notes);
            if ("MACHINE".equals(bookingType)) { Machine m = new MachineDAO().findById(refId); pricePerDay=m.getPricePerDay(); booking.setMachineId(refId); }
            else { Worker w = new WorkerDAO().findById(refId); pricePerDay=w.getPricePerDay(); booking.setWorkerId(refId); }
            booking.setTotalCost(pricePerDay*days);
            int id = bookingDAO.createBooking(booking);
            if (id > 0) res.sendRedirect(req.getContextPath() + "/dashboard?msg=booked");
            else { req.setAttribute("error","Booking failed."); req.getRequestDispatcher("/booking_form.jsp").forward(req,res); }
        } catch (Exception e) {
            req.setAttribute("error","Error: " + e.getMessage());
            req.getRequestDispatcher("/booking_form.jsp").forward(req, res);
        }
    }

    private User getUser(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null) ? (User) s.getAttribute("loggedUser") : null;
    }
}
