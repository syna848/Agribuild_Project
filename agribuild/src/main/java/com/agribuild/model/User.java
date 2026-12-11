package com.agribuild.model;

import java.sql.Timestamp;

public class User {
    private int userId;
    private String fullName;
    private String email;
    private String password;
    private String phone;
    private String location;
    private String userType; // CLIENT, OWNER, WORKER
    private Timestamp createdAt;

    public User() {}

    public User(int userId, String fullName, String email, String phone, String location, String userType) {
        this.userId = userId;
        this.fullName = fullName;
        this.email = email;
        this.phone = phone;
        this.location = location;
        this.userType = userType;
    }

    // Getters & Setters
    public int getUserId()               { return userId; }
    public void setUserId(int userId)    { this.userId = userId; }

    public String getFullName()                  { return fullName; }
    public void setFullName(String fullName)     { this.fullName = fullName; }

    public String getEmail()                     { return email; }
    public void setEmail(String email)           { this.email = email; }

    public String getPassword()                  { return password; }
    public void setPassword(String password)     { this.password = password; }

    public String getPhone()                     { return phone; }
    public void setPhone(String phone)           { this.phone = phone; }

    public String getLocation()                  { return location; }
    public void setLocation(String location)     { this.location = location; }

    public String getUserType()                  { return userType; }
    public void setUserType(String userType)     { this.userType = userType; }

    public Timestamp getCreatedAt()              { return createdAt; }
    public void setCreatedAt(Timestamp t)        { this.createdAt = t; }
}
