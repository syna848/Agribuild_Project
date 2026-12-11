package com.agribuild.model;
import java.sql.Timestamp;
public class Worker {
    private int workerId, userId, experienceYrs;
    private String fullName, email, phone, skill;
    private String category; // AGRICULTURE, CONSTRUCTION, OTHERS
    private double pricePerDay;
    private String location, availability, bio, imagePath;
    private int bookingCount;
    private double avgRating;
    private Double latitude, longitude;   // GPS coordinates (nullable)
    private double distanceKm = -1;       // computed at query time, -1 = unknown
    private Timestamp createdAt;
    public Worker() {}
    public int getWorkerId()                         { return workerId; }
    public void setWorkerId(int v)                   { workerId = v; }
    public int getUserId()                           { return userId; }
    public void setUserId(int v)                     { userId = v; }
    public String getFullName()                      { return fullName; }
    public void setFullName(String v)                { fullName = v; }
    public String getEmail()                         { return email; }
    public void setEmail(String v)                   { email = v; }
    public String getPhone()                         { return phone; }
    public void setPhone(String v)                   { phone = v; }
    public String getSkill()                         { return skill; }
    public void setSkill(String v)                   { skill = v; }
    public String getCategory()                      { return category; }
    public void setCategory(String v)                { category = v; }
    public int getExperienceYrs()                    { return experienceYrs; }
    public void setExperienceYrs(int v)              { experienceYrs = v; }
    public double getPricePerDay()                   { return pricePerDay; }
    public void setPricePerDay(double v)             { pricePerDay = v; }
    public String getLocation()                      { return location; }
    public void setLocation(String v)                { location = v; }
    public String getAvailability()                  { return availability; }
    public void setAvailability(String v)            { availability = v; }
    public String getBio()                           { return bio; }
    public void setBio(String v)                     { bio = v; }
    public String getImagePath()                     { return imagePath; }
    public void setImagePath(String v)               { imagePath = v; }
    public int getBookingCount()                     { return bookingCount; }
    public void setBookingCount(int v)               { bookingCount = v; }
    public double getAvgRating()                     { return avgRating; }
    public void setAvgRating(double v)               { avgRating = v; }
    public Double getLatitude()                      { return latitude; }
    public void setLatitude(Double v)                { latitude = v; }
    public Double getLongitude()                     { return longitude; }
    public void setLongitude(Double v)               { longitude = v; }
    public double getDistanceKm()                    { return distanceKm; }
    public void setDistanceKm(double v)              { distanceKm = v; }
    public Timestamp getCreatedAt()                  { return createdAt; }
    public void setCreatedAt(Timestamp v)            { createdAt = v; }
}
