package com.agribuild.dao;

import com.agribuild.model.User;
import com.agribuild.util.DBConnection;

import java.sql.*;

public class UserDAO {

    public int register(User user) throws SQLException {
        String sql = "INSERT INTO users (user_id, full_name, email, password, phone, location, user_type) " +
                     "VALUES (users_seq.NEXTVAL, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, new String[]{"USER_ID"})) {
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, user.getPhone());
            ps.setString(5, user.getLocation());
            ps.setString(6, user.getUserType());
            ps.executeUpdate();
            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return -1;
    }

    public User login(String email, String password) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ? AND password = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        }
        return null;
    }

    public boolean emailExists(String email) throws SQLException {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public User findById(int userId) throws SQLException {
        String sql = "SELECT * FROM users WHERE user_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapUser(rs);
            }
        }
        return null;
    }

    public boolean updateProfile(User user) throws SQLException {
        String sql = "UPDATE users SET full_name=?, phone=?, location=? WHERE user_id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, user.getFullName());
            ps.setString(2, user.getPhone());
            ps.setString(3, user.getLocation());
            ps.setInt(4, user.getUserId());
            return ps.executeUpdate() > 0;
        }
    }

    /**
     * Deletes the user account and all their associated data.
     * Order: ratings → bookings → workers/machines → user
     */
    public void deleteAccount(int userId) throws SQLException {
        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try {
                // Delete ratings made by this user
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM ratings WHERE client_id=?")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                // Delete bookings made by this user as client
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM bookings WHERE client_id=?")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                // If owner: delete bookings on their machines, then machines
                try (PreparedStatement ps = con.prepareStatement(
                        "DELETE FROM bookings WHERE machine_id IN (SELECT machine_id FROM machines WHERE owner_id=?)")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM machines WHERE owner_id=?")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                // If worker: delete bookings on their worker profiles, then profiles
                try (PreparedStatement ps = con.prepareStatement(
                        "DELETE FROM bookings WHERE worker_id IN (SELECT worker_id FROM workers WHERE user_id=?)")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM workers WHERE user_id=?")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                // Finally delete the user
                try (PreparedStatement ps = con.prepareStatement("DELETE FROM users WHERE user_id=?")) {
                    ps.setInt(1, userId); ps.executeUpdate();
                }
                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        }
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setUserId(rs.getInt("user_id"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPassword(rs.getString("password"));
        u.setPhone(rs.getString("phone"));
        u.setLocation(rs.getString("location"));
        u.setUserType(rs.getString("user_type"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        return u;
    }
}
