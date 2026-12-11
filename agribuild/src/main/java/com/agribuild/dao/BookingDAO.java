package com.agribuild.dao;
import com.agribuild.model.Booking;
import com.agribuild.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    public int createBooking(Booking b) throws SQLException {
        String sql = "INSERT INTO bookings (booking_id,client_id,booking_type,machine_id,worker_id,start_date,end_date,total_cost,status,notes) VALUES (bookings_seq.NEXTVAL,?,?,?,?,?,?,?,'PENDING',?)";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql, new String[]{"BOOKING_ID"})) {
            ps.setInt(1,b.getClientId()); ps.setString(2,b.getBookingType());
            if (b.getMachineId()>0) ps.setInt(3,b.getMachineId()); else ps.setNull(3,Types.INTEGER);
            if (b.getWorkerId()>0)  ps.setInt(4,b.getWorkerId());  else ps.setNull(4,Types.INTEGER);
            ps.setDate(5,b.getStartDate()); ps.setDate(6,b.getEndDate());
            ps.setDouble(7,b.getTotalCost()); ps.setString(8,b.getNotes());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) { if (rs.next()) return rs.getInt(1); }
        }
        return -1;
    }

    /** Owner/worker confirms one booking — auto-cancel others overlapping same dates */
    public void confirmAndCancelConflicts(int bookingId) throws SQLException {
        Booking b = findById(bookingId);
        if (b == null) return;
        try (Connection con = DBConnection.getConnection()) {
            // Update status to CONFIRMED
            try (PreparedStatement ps = con.prepareStatement("UPDATE bookings SET status='CONFIRMED' WHERE booking_id=?")) {
                ps.setInt(1, bookingId); ps.executeUpdate();
            }
            // Cancel all other PENDING bookings for same machine/worker that overlap dates
            String sql;
            if ("MACHINE".equals(b.getBookingType())) {
                sql = "UPDATE bookings SET status='CANCELLED' WHERE booking_id<>? AND machine_id=? AND status='PENDING' AND start_date<=? AND end_date>=?";
            } else {
                sql = "UPDATE bookings SET status='CANCELLED' WHERE booking_id<>? AND worker_id=? AND status='PENDING' AND start_date<=? AND end_date>=?";
            }
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setInt(1, bookingId);
                if ("MACHINE".equals(b.getBookingType())) ps.setInt(2, b.getMachineId()); else ps.setInt(2, b.getWorkerId());
                ps.setDate(3, b.getEndDate()); ps.setDate(4, b.getStartDate());
                ps.executeUpdate();
            }
            // Increment booking count on machine/worker
            if ("MACHINE".equals(b.getBookingType()) && b.getMachineId() > 0)
                new MachineDAO().incrementBookingCount(b.getMachineId());
            else if ("WORKER".equals(b.getBookingType()) && b.getWorkerId() > 0)
                new WorkerDAO().incrementBookingCount(b.getWorkerId());
        }
    }

    public List<Booking> getByClient(int clientId) throws SQLException {
        return query(buildBase() + "WHERE b.client_id=? ORDER BY b.created_at DESC", clientId);
    }

    public List<Booking> getByOwner(int ownerId) throws SQLException {
        return query(buildBase() + "JOIN machines m2 ON b.machine_id=m2.machine_id WHERE m2.owner_id=? ORDER BY b.created_at DESC", ownerId);
    }

    public List<Booking> getByWorker(int workerId) throws SQLException {
        return query(buildBase() + "WHERE b.worker_id=? ORDER BY b.created_at DESC", workerId);
    }

    public Booking findById(int bookingId) throws SQLException {
        List<Booking> list = query(buildBase() + "WHERE b.booking_id=?", bookingId);
        return list.isEmpty() ? null : list.get(0);
    }

    public boolean updateStatus(int bookingId, String status) throws SQLException {
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement("UPDATE bookings SET status=? WHERE booking_id=?")) {
            ps.setString(1,status); ps.setInt(2,bookingId); return ps.executeUpdate() > 0;
        }
    }

    /** Worker/Owner completes work early — updates status to COMPLETED, adjusts end_date to today and recalculates cost */
    public boolean earlyComplete(int bookingId, double newCost, java.sql.Date newEndDate) throws SQLException {
        String sql = "UPDATE bookings SET status='COMPLETED', end_date=?, total_cost=? WHERE booking_id=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, newEndDate); ps.setDouble(2, newCost); ps.setInt(3, bookingId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Client extends the end date of an IN_PROGRESS booking and updates cost */
    public boolean extendBooking(int bookingId, java.sql.Date newEndDate, double newCost) throws SQLException {
        String sql = "UPDATE bookings SET end_date=?, total_cost=? WHERE booking_id=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setDate(1, newEndDate); ps.setDouble(2, newCost); ps.setInt(3, bookingId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Check for CONFIRMED/IN_PROGRESS overlap (used before creating booking) */
    public boolean hasMachineDateClash(int machineId, java.sql.Date startDate, java.sql.Date endDate) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings WHERE machine_id=? AND status IN ('CONFIRMED','IN_PROGRESS') AND start_date<=? AND end_date>=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1,machineId); ps.setDate(2,endDate); ps.setDate(3,startDate);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() && rs.getInt(1) > 0; }
        }
    }

    public boolean hasWorkerDateClash(int workerId, java.sql.Date startDate, java.sql.Date endDate) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings WHERE worker_id=? AND status IN ('CONFIRMED','IN_PROGRESS') AND start_date<=? AND end_date>=?";
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1,workerId); ps.setDate(2,endDate); ps.setDate(3,startDate);
            try (ResultSet rs = ps.executeQuery()) { return rs.next() && rs.getInt(1) > 0; }
        }
    }

    private String buildBase() {
        return "SELECT b.*," +
               "u.full_name AS client_name," +
               "mach.machine_name, mowner.full_name AS owner_name, mowner.phone AS owner_phone," +
               "wu.full_name AS worker_name, wu.phone AS worker_phone," +
               "w.skill AS worker_skill," +
               "(SELECT COUNT(*) FROM ratings r WHERE r.booking_id=b.booking_id) AS is_rated " +
               "FROM bookings b " +
               "JOIN users u ON b.client_id=u.user_id " +
               "LEFT JOIN machines mach ON b.machine_id=mach.machine_id " +
               "LEFT JOIN users mowner ON mach.owner_id=mowner.user_id " +
               "LEFT JOIN workers w ON b.worker_id=w.worker_id " +
               "LEFT JOIN users wu ON w.user_id=wu.user_id ";
    }

    private List<Booking> query(String sql, Object... params) throws SQLException {
        List<Booking> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection(); PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) ps.setObject(i+1, params[i]);
            try (ResultSet rs = ps.executeQuery()) { while (rs.next()) list.add(map(rs)); }
        }
        return list;
    }

    private Booking map(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setBookingId(rs.getInt("booking_id")); b.setClientId(rs.getInt("client_id"));
        b.setClientName(rs.getString("client_name")); b.setBookingType(rs.getString("booking_type"));
        b.setMachineId(rs.getInt("machine_id")); b.setMachineName(rs.getString("machine_name"));
        b.setOwnerName(rs.getString("owner_name")); b.setOwnerPhone(rs.getString("owner_phone"));
        b.setWorkerId(rs.getInt("worker_id")); b.setWorkerName(rs.getString("worker_name"));
        b.setWorkerPhone(rs.getString("worker_phone"));
        // Use skill as the display name for worker bookings in worker dashboard
        String wskill = rs.getString("worker_skill");
        if (wskill != null && !wskill.isEmpty()) b.setWorkerSkill(wskill);
        b.setStartDate(rs.getDate("start_date")); b.setEndDate(rs.getDate("end_date"));
        b.setTotalCost(rs.getDouble("total_cost")); b.setStatus(rs.getString("status"));
        b.setNotes(rs.getString("notes")); b.setRated(rs.getInt("is_rated") > 0);
        b.setCreatedAt(rs.getTimestamp("created_at"));
        return b;
    }
}
