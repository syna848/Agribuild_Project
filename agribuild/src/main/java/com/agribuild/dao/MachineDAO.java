package com.agribuild.dao;
import com.agribuild.model.Machine;
import com.agribuild.util.DBConnection;
import java.sql.*;
import java.util.*;

public class MachineDAO {

    public int addMachine(Machine m) throws SQLException {
        String sql = "INSERT INTO machines (machine_id,owner_id,machine_name,machine_type,category,description,price_per_day,location,availability,image_path,latitude,longitude) " +
                     "VALUES (machines_seq.NEXTVAL,?,?,?,?,?,?,?,'AVAILABLE',?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, new String[]{"MACHINE_ID"})) {
            ps.setInt(1,m.getOwnerId()); ps.setString(2,m.getMachineName()); ps.setString(3,m.getMachineType());
            ps.setString(4,m.getCategory()); ps.setString(5,m.getDescription());
            ps.setDouble(6,m.getPricePerDay()); ps.setString(7,m.getLocation()); ps.setString(8,m.getImagePath());
            if (m.getLatitude() != null)  ps.setDouble(9, m.getLatitude());  else ps.setNull(9, java.sql.Types.NUMERIC);
            if (m.getLongitude() != null) ps.setDouble(10, m.getLongitude()); else ps.setNull(10, java.sql.Types.NUMERIC);
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        }
        return -1;
    }

    /** Returns ALL available machines that have lat/lng set (for full map view) */
    public List<Machine> getAllWithCoords() throws SQLException {
        return query("SELECT m.*,u.full_name AS owner_name,u.phone AS owner_phone FROM machines m JOIN users u ON m.owner_id=u.user_id WHERE m.availability='AVAILABLE' AND m.latitude IS NOT NULL AND m.longitude IS NOT NULL ORDER BY m.created_at DESC");
    }

    public List<Machine> getAllAvailable() throws SQLException {
        return query("SELECT m.*,u.full_name AS owner_name,u.phone AS owner_phone FROM machines m JOIN users u ON m.owner_id=u.user_id WHERE m.availability='AVAILABLE' ORDER BY m.created_at DESC");
    }

    public List<Machine> getByCategory(String category) throws SQLException {
        return query("SELECT m.*,u.full_name AS owner_name,u.phone AS owner_phone FROM machines m JOIN users u ON m.owner_id=u.user_id WHERE m.availability='AVAILABLE' AND UPPER(m.category)=? ORDER BY m.created_at DESC", category.toUpperCase());
    }

    public List<Machine> searchMachines(String keyword, String location, String category) throws SQLException {
        String sql = "SELECT m.*,u.full_name AS owner_name,u.phone AS owner_phone FROM machines m JOIN users u ON m.owner_id=u.user_id WHERE m.availability='AVAILABLE' ";
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isEmpty()) {
            sql += "AND (UPPER(m.machine_name) LIKE ? OR UPPER(m.machine_type) LIKE ?) ";
            params.add("%"+keyword.toUpperCase()+"%"); params.add("%"+keyword.toUpperCase()+"%");
        }
        if (location != null && !location.isEmpty()) { sql += "AND UPPER(m.location) LIKE ? "; params.add("%"+location.toUpperCase()+"%"); }
        if (category != null && !category.isEmpty() && !"ALL".equals(category)) { sql += "AND UPPER(m.category)=? "; params.add(category.toUpperCase()); }
        sql += "ORDER BY m.created_at DESC";
        return query(sql, params.toArray());
    }

    public List<Machine> getByOwner(int ownerId) throws SQLException {
        return query("SELECT m.*,u.full_name AS owner_name,u.phone AS owner_phone FROM machines m JOIN users u ON m.owner_id=u.user_id WHERE m.owner_id=? ORDER BY m.created_at DESC", ownerId);
    }

    public Machine findById(int machineId) throws SQLException {
        List<Machine> list = query("SELECT m.*,u.full_name AS owner_name,u.phone AS owner_phone FROM machines m JOIN users u ON m.owner_id=u.user_id WHERE m.machine_id=?", machineId);
        return list.isEmpty() ? null : list.get(0);
    }

    public boolean updateMachine(Machine m) throws SQLException {
        boolean hasImg = m.getImagePath() != null && !m.getImagePath().isEmpty();
        String sql = hasImg
            ? "UPDATE machines SET machine_name=?,machine_type=?,category=?,description=?,price_per_day=?,location=?,availability=?,image_path=?,latitude=?,longitude=? WHERE machine_id=? AND owner_id=?"
            : "UPDATE machines SET machine_name=?,machine_type=?,category=?,description=?,price_per_day=?,location=?,availability=?,latitude=?,longitude=? WHERE machine_id=? AND owner_id=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1,m.getMachineName()); ps.setString(2,m.getMachineType()); ps.setString(3,m.getCategory());
            ps.setString(4,m.getDescription()); ps.setDouble(5,m.getPricePerDay()); ps.setString(6,m.getLocation()); ps.setString(7,m.getAvailability());
            if (hasImg) {
                ps.setString(8,m.getImagePath());
                if (m.getLatitude() != null)  ps.setDouble(9, m.getLatitude());  else ps.setNull(9, java.sql.Types.NUMERIC);
                if (m.getLongitude() != null) ps.setDouble(10, m.getLongitude()); else ps.setNull(10, java.sql.Types.NUMERIC);
                ps.setInt(11,m.getMachineId()); ps.setInt(12,m.getOwnerId());
            } else {
                if (m.getLatitude() != null)  ps.setDouble(8, m.getLatitude());  else ps.setNull(8, java.sql.Types.NUMERIC);
                if (m.getLongitude() != null) ps.setDouble(9, m.getLongitude()); else ps.setNull(9, java.sql.Types.NUMERIC);
                ps.setInt(10,m.getMachineId()); ps.setInt(11,m.getOwnerId());
            }
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteMachine(int machineId, int ownerId) throws SQLException {
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement("DELETE FROM machines WHERE machine_id=? AND owner_id=?")) {
            ps.setInt(1,machineId); ps.setInt(2,ownerId); return ps.executeUpdate() > 0;
        }
    }

    // Availability is now computed based on date - don't globally change availability
    public boolean updateAvailability(int machineId, String status) throws SQLException {
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement("UPDATE machines SET availability=? WHERE machine_id=?")) {
            ps.setString(1,status); ps.setInt(2,machineId); return ps.executeUpdate() > 0;
        }
    }

    /** Get machines within radiusKm of given lat/lng, sorted by distance (Haversine via Java). */
    public List<Machine> getNearby(double lat, double lng, double radiusKm) throws SQLException {
        List<Machine> all = getAllAvailable();
        List<Machine> nearby = new ArrayList<>();
        for (Machine m : all) {
            if (m.getLatitude() == null || m.getLongitude() == null) continue;
            double dist = haversine(lat, lng, m.getLatitude(), m.getLongitude());
            if (dist <= radiusKm) { m.setDistanceKm(dist); nearby.add(m); }
        }
        nearby.sort(java.util.Comparator.comparingDouble(Machine::getDistanceKm));
        return nearby;
    }

    /** Save GPS coordinates for a machine (called when owner sets location). */
    public boolean updateCoordinates(int machineId, double latitude, double longitude) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement("UPDATE machines SET latitude=?,longitude=? WHERE machine_id=?")) {
            ps.setDouble(1, latitude); ps.setDouble(2, longitude); ps.setInt(3, machineId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Haversine formula – returns distance in km. */
    static double haversine(double lat1, double lon1, double lat2, double lon2) {
        final double R = 6371.0;
        double dLat = Math.toRadians(lat2 - lat1), dLon = Math.toRadians(lon2 - lon1);
        double a = Math.sin(dLat/2)*Math.sin(dLat/2)
                 + Math.cos(Math.toRadians(lat1))*Math.cos(Math.toRadians(lat2))
                 * Math.sin(dLon/2)*Math.sin(dLon/2);
        return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
    }

    public boolean incrementBookingCount(int machineId) throws SQLException {
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement("UPDATE machines SET booking_count=booking_count+1 WHERE machine_id=?")) {
            ps.setInt(1,machineId); return ps.executeUpdate() > 0;
        }
    }

    /** Check if machine is available for given date range (no CONFIRMED/IN_PROGRESS booking overlaps) */
    public boolean isAvailableForDates(int machineId, java.sql.Date startDate, java.sql.Date endDate) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings WHERE machine_id=? AND status IN ('CONFIRMED','IN_PROGRESS') AND start_date<=? AND end_date>=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1,machineId); ps.setDate(2,endDate); ps.setDate(3,startDate);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() && rs.getInt(1) == 0; }
        }
    }

    private List<Machine> query(String sql, Object... params) throws SQLException {
        List<Machine> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i+1, params[i]);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) list.add(map(rs)); }
        }
        return list;
    }

    private Machine map(ResultSet rs) throws SQLException {
        Machine m = new Machine();
        m.setMachineId(rs.getInt("machine_id")); m.setOwnerId(rs.getInt("owner_id"));
        m.setOwnerName(rs.getString("owner_name")); m.setOwnerPhone(rs.getString("owner_phone"));
        m.setMachineName(rs.getString("machine_name")); m.setMachineType(rs.getString("machine_type"));
        m.setCategory(rs.getString("category")); m.setDescription(rs.getString("description"));
        m.setPricePerDay(rs.getDouble("price_per_day")); m.setLocation(rs.getString("location"));
        m.setAvailability(rs.getString("availability")); m.setImagePath(rs.getString("image_path"));
        m.setBookingCount(rs.getInt("booking_count")); m.setAvgRating(rs.getDouble("avg_rating"));
        m.setCreatedAt(rs.getTimestamp("created_at"));
        double lat = rs.getDouble("latitude");  if (!rs.wasNull()) m.setLatitude(lat);
        double lng = rs.getDouble("longitude"); if (!rs.wasNull()) m.setLongitude(lng);
        return m;
    }
}
