package com.agribuild.servlet;
import com.agribuild.dao.RatingDAO;
import com.agribuild.model.Rating;
import com.agribuild.model.User;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class RatingServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String type = req.getParameter("type");
        int id = Integer.parseInt(req.getParameter("id"));
        RatingDAO dao = new RatingDAO();
        try {
            List<Rating> ratings;
            if ("MACHINE".equals(type)) ratings = dao.getByMachine(id);
            else ratings = dao.getByWorker(id);
            req.setAttribute("ratings", ratings);
            req.setAttribute("refType", type);
            req.getRequestDispatcher("/ratings.jsp").forward(req, res);
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/error.jsp").forward(req, res);
        }
    }
}
