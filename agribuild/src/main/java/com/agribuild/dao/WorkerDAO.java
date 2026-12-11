package com.agribuild.dao;
import com.agribuild.model.Worker;
import com.agribuild.util.DBConnection;
import java.sql.*;
import java.util.*;

public class WorkerDAO {

    public int createProfile(Worker w) throws SQLException {
        String sql = "INSERT INTO workers (worker_id,user_id,skill,category,experience_yrs,price_per_day,location,availability,bio,image_path,latitude,longitude) VALUES (workers_seq.NEXTVAL,?,?,?,?,?,?,'AVAILABLE',?,?,?,?)";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql, new String[]{"WORKER_ID"})) {
            ps.setInt(1,w.getUserId()); ps.setString(2,w.getSkill()); ps.setString(3,w.getCategory());
            ps.setInt(4,w.getExperienceYrs()); ps.setDouble(5,w.getPricePerDay());
            ps.setString(6,w.getLocation()); ps.setString(7,w.getBio()); ps.setString(8,w.getImagePath());
            if (w.getLatitude() != null)  ps.setDouble(9, w.getLatitude());  else ps.setNull(9, java.sql.Types.NUMERIC);
            if (w.getLongitude() != null) ps.setDouble(10, w.getLongitude()); else ps.setNull(10, java.sql.Types.NUMERIC);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        }
        return -1;
    }

    /** Returns ALL available workers that have lat/lng set (for full map view) */
    public List<Worker> getAllWithCoords() throws SQLException {
        return query("SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.availability='AVAILABLE' AND w.latitude IS NOT NULL AND w.longitude IS NOT NULL ORDER BY w.created_at DESC");
    }

    public List<Worker> getAllAvailable() throws SQLException {
        return query("SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.availability='AVAILABLE' ORDER BY w.created_at DESC");
    }

    public List<Worker> getByCategory(String category) throws SQLException {
        return query("SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.availability='AVAILABLE' AND UPPER(w.category)=? ORDER BY w.created_at DESC", category.toUpperCase());
    }

    public List<Worker> searchWorkers(String skill, String location, String category) throws SQLException {
        String sql = "SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.availability='AVAILABLE' ";
        List<Object> params = new ArrayList<>();
        if (skill != null && !skill.isEmpty()) { sql += "AND UPPER(w.skill) LIKE ? "; params.add("%"+skill.toUpperCase()+"%"); }
        if (location != null && !location.isEmpty()) { sql += "AND UPPER(w.location) LIKE ? "; params.add("%"+location.toUpperCase()+"%"); }
        if (category != null && !category.isEmpty() && !"ALL".equals(category)) { sql += "AND UPPER(w.category)=? "; params.add(category.toUpperCase()); }
        sql += "ORDER BY w.created_at DESC";
        return query(sql, params.toArray());
    }

    public Worker findById(int workerId) throws SQLException {
        List<Worker> list = query("SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.worker_id=?", workerId);
        return list.isEmpty() ? null : list.get(0);
    }

    public Worker findByUserId(int userId) throws SQLException {
        List<Worker> list = query("SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.user_id=? ORDER BY w.created_at DESC", userId);
        return list.isEmpty() ? null : list.get(0);
    }

    /** Get ALL worker profiles created by this user (for multiple-skills-profile support) */
    public List<Worker> getAllByUserId(int userId) throws SQLException {
        return query("SELECT w.*,u.full_name,u.email,u.phone FROM workers w JOIN users u ON w.user_id=u.user_id WHERE w.user_id=? ORDER BY w.created_at DESC", userId);
    }

    public boolean updateProfile(Worker w) throws SQLException {
        boolean hasImg = w.getImagePath() != null && !w.getImagePath().isEmpty();
        String sql = hasImg
            ? "UPDATE workers SET skill=?,category=?,experience_yrs=?,price_per_day=?,location=?,bio=?,image_path=?,latitude=?,longitude=? WHERE worker_id=? AND user_id=?"
            : "UPDATE workers SET skill=?,category=?,experience_yrs=?,price_per_day=?,location=?,bio=?,latitude=?,longitude=? WHERE worker_id=? AND user_id=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1,w.getSkill()); ps.setString(2,w.getCategory()); ps.setInt(3,w.getExperienceYrs());
            ps.setDouble(4,w.getPricePerDay()); ps.setString(5,w.getLocation()); ps.setString(6,w.getBio());
            if (hasImg) {
                ps.setString(7,w.getImagePath());
                if (w.getLatitude() != null)  ps.setDouble(8, w.getLatitude());  else ps.setNull(8, java.sql.Types.NUMERIC);
                if (w.getLongitude() != null) ps.setDouble(9, w.getLongitude()); else ps.setNull(9, java.sql.Types.NUMERIC);
                ps.setInt(10,w.getWorkerId()); ps.setInt(11,w.getUserId());
            } else {
                if (w.getLatitude() != null)  ps.setDouble(7, w.getLatitude());  else ps.setNull(7, java.sql.Types.NUMERIC);
                if (w.getLongitude() != null) ps.setDouble(8, w.getLongitude()); else ps.setNull(8, java.sql.Types.NUMERIC);
                ps.setInt(9,w.getWorkerId()); ps.setInt(10,w.getUserId());
            }
            return ps.executeUpdate() > 0;
        }
    }

    /** Delete a worker profile - only if no active bookings */
    public boolean deleteProfile(int workerId, int userId) throws SQLException {
        // Cancel any pending bookings first
        try (Connection con = DBConnection.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement("UPDATE bookings SET status='CANCELLED' WHERE worker_id=? AND status='PENDING'")) {
                ps.setInt(1, workerId); ps.executeUpdate();
            }
            try (PreparedStatement ps = con.prepareStatement("DELETE FROM workers WHERE worker_id=? AND user_id=?")) {
                ps.setInt(1, workerId); ps.setInt(2, userId); return ps.executeUpdate() > 0;
            }
        }
    }

    public boolean updateAvailability(int workerId, String status) throws SQLException {
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement("UPDATE workers SET availability=? WHERE worker_id=?")) {
            ps.setString(1,status); ps.setInt(2,workerId); return ps.executeUpdate() > 0;
        }
    }

    /** Get workers within radiusKm of given lat/lng, sorted by distance. */
    public List<Worker> getNearby(double lat, double lng, double radiusKm) throws SQLException {
        List<Worker> all = getAllAvailable();
        List<Worker> nearby = new ArrayList<>();
        for (Worker w : all) {
            if (w.getLatitude() == null || w.getLongitude() == null) continue;
            double dist = MachineDAO.haversine(lat, lng, w.getLatitude(), w.getLongitude());
            if (dist <= radiusKm) { w.setDistanceKm(dist); nearby.add(w); }
        }
        nearby.sort(java.util.Comparator.comparingDouble(Worker::getDistanceKm));
        return nearby;
    }

    /** Save GPS coordinates for a worker profile. */
    public boolean updateCoordinates(int workerId, double latitude, double longitude) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("UPDATE workers SET latitude=?,longitude=? WHERE worker_id=?")) {
            ps.setDouble(1, latitude); ps.setDouble(2, longitude); ps.setInt(3, workerId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean incrementBookingCount(int workerId) throws SQLException {
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement("UPDATE workers SET booking_count=booking_count+1 WHERE worker_id=?")) {
            ps.setInt(1,workerId); return ps.executeUpdate() > 0;
        }
    }

    public boolean isAvailableForDates(int workerId, java.sql.Date startDate, java.sql.Date endDate) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings WHERE worker_id=? AND status IN ('CONFIRMED','IN_PROGRESS') AND start_date<=? AND end_date>=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1,workerId); ps.setDate(2,endDate); ps.setDate(3,startDate);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() && rs.getInt(1) == 0; }
        }
    }

    private List<Worker> query(String sql, Object... params) throws SQLException {
        List<Worker> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i+1, params[i]);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) list.add(map(rs)); }
        }
        return list;
    }

    private Worker map(ResultSet rs) throws SQLException {
        Worker w = new Worker();
        w.setWorkerId(rs.getInt("worker_id")); w.setUserId(rs.getInt("user_id"));
        w.setFullName(rs.getString("full_name")); w.setEmail(rs.getString("email")); w.setPhone(rs.getString("phone"));
        w.setSkill(rs.getString("skill")); w.setCategory(rs.getString("category"));
        w.setExperienceYrs(rs.getInt("experience_yrs")); w.setPricePerDay(rs.getDouble("price_per_day"));
        w.setLocation(rs.getString("location")); w.setAvailability(rs.getString("availability"));
        w.setBio(rs.getString("bio")); w.setImagePath(rs.getString("image_path"));
        w.setBookingCount(rs.getInt("booking_count")); w.setAvgRating(rs.getDouble("avg_rating"));
        w.setCreatedAt(rs.getTimestamp("created_at"));
        double lat = rs.getDouble("latitude");  if (!rs.wasNull()) w.setLatitude(lat);
        double lng = rs.getDouble("longitude"); if (!rs.wasNull()) w.setLongitude(lng);
        return w;
    }
}
