package com.agribuild.dao;
import com.agribuild.model.Rating;
import com.agribuild.util.DBConnection;
import java.sql.*;
import java.util.*;

public class RatingDAO {

    public boolean hasRated(int bookingId, int clientId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM ratings WHERE booking_id=? AND client_id=?";
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, bookingId); ps.setInt(2, clientId);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() && rs.getInt(1) > 0; }
        }
    }

    public int addRating(Rating r) throws SQLException {
        String sql = "INSERT INTO ratings (rating_id,booking_id,client_id,booking_type,machine_id,worker_id,rating,review) " +
                     "VALUES (ratings_seq.NEXTVAL,?,?,?,?,?,?,?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql, new String[]{"RATING_ID"})) {
            ps.setInt(1, r.getBookingId()); ps.setInt(2, r.getClientId());
            ps.setString(3, r.getBookingType());
            if (r.getMachineId() > 0) ps.setInt(4, r.getMachineId()); else ps.setNull(4, Types.INTEGER);
            if (r.getWorkerId() > 0)  ps.setInt(5, r.getWorkerId());  else ps.setNull(5, Types.INTEGER);
            ps.setDouble(6, r.getRating()); ps.setString(7, r.getReview());
            ps.executeUpdate();
            // Update avg_rating on machine/worker
            if ("MACHINE".equals(r.getBookingType()) && r.getMachineId() > 0) updateMachineRating(c, r.getMachineId());
            else if ("WORKER".equals(r.getBookingType()) && r.getWorkerId() > 0) updateWorkerRating(c, r.getWorkerId());
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        }
        return -1;
    }

    public List<Rating> getByMachine(int machineId) throws SQLException {
        String sql = "SELECT r.*, u.full_name AS client_name FROM ratings r JOIN users u ON r.client_id=u.user_id WHERE r.machine_id=? ORDER BY r.created_at DESC";
        return query(sql, machineId);
    }

    public List<Rating> getByWorker(int workerId) throws SQLException {
        String sql = "SELECT r.*, u.full_name AS client_name FROM ratings r JOIN users u ON r.client_id=u.user_id WHERE r.worker_id=? ORDER BY r.created_at DESC";
        return query(sql, workerId);
    }

    private void updateMachineRating(Connection c, int machineId) throws SQLException {
        String sql = "UPDATE machines SET avg_rating=(SELECT NVL(AVG(rating),0) FROM ratings WHERE machine_id=?) WHERE machine_id=?";
        try (PreparedStatement ps = c.prepareStatement(sql)) { ps.setInt(1, machineId); ps.setInt(2, machineId); ps.executeUpdate(); }
    }

    private void updateWorkerRating(Connection c, int workerId) throws SQLException {
        String sql = "UPDATE workers SET avg_rating=(SELECT NVL(AVG(rating),0) FROM ratings WHERE worker_id=?) WHERE worker_id=?";
        try (PreparedStatement ps = c.prepareStatement(sql)) { ps.setInt(1, workerId); ps.setInt(2, workerId); ps.executeUpdate(); }
    }

    private List<Rating> query(String sql, Object... params) throws SQLException {
        List<Rating> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection(); PreparedStatement ps = c.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i+1, params[i]);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Rating r = new Rating();
                    r.setRatingId(rs.getInt("rating_id"));
                    r.setBookingId(rs.getInt("booking_id"));
                    r.setClientId(rs.getInt("client_id"));
                    r.setBookingType(rs.getString("booking_type"));
                    r.setMachineId(rs.getInt("machine_id"));
                    r.setWorkerId(rs.getInt("worker_id"));
                    r.setRating(rs.getDouble("rating"));
                    r.setReview(rs.getString("review"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(r);
                }
            }
        }
        return list;
    }
}
