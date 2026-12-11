package com.agribuild.model;
import java.sql.Timestamp;
public class Machine {
    private int machineId, ownerId;
    private String ownerName, ownerPhone, machineName, machineType;
    private String category; // AGRICULTURE, CONSTRUCTION, OTHERS
    private String description, location, availability, imagePath;
    private double pricePerDay;
    private int bookingCount;
    private double avgRating;
    private Double latitude, longitude;   // GPS coordinates (nullable)
    private double distanceKm = -1;       // computed at query time, -1 = unknown
    private Timestamp createdAt;
    public Machine() {}
    public int getMachineId()                        { return machineId; }
    public void setMachineId(int v)                  { machineId = v; }
    public int getOwnerId()                          { return ownerId; }
    public void setOwnerId(int v)                    { ownerId = v; }
    public String getOwnerName()                     { return ownerName; }
    public void setOwnerName(String v)               { ownerName = v; }
    public String getOwnerPhone()                    { return ownerPhone; }
    public void setOwnerPhone(String v)              { ownerPhone = v; }
    public String getMachineName()                   { return machineName; }
    public void setMachineName(String v)             { machineName = v; }
    public String getMachineType()                   { return machineType; }
    public void setMachineType(String v)             { machineType = v; }
    public String getCategory()                      { return category; }
    public void setCategory(String v)                { category = v; }
    public String getDescription()                   { return description; }
    public void setDescription(String v)             { description = v; }
    public double getPricePerDay()                   { return pricePerDay; }
    public void setPricePerDay(double v)             { pricePerDay = v; }
    public String getLocation()                      { return location; }
    public void setLocation(String v)                { location = v; }
    public String getAvailability()                  { return availability; }
    public void setAvailability(String v)            { availability = v; }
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
