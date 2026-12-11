package com.agribuild.model;
import java.sql.Timestamp;
public class Rating {
    private int ratingId, bookingId, clientId, machineId, workerId;
    private String bookingType, review;
    private double rating;
    private Timestamp createdAt;
    public Rating() {}
    public int getRatingId()                         { return ratingId; }
    public void setRatingId(int v)                   { ratingId = v; }
    public int getBookingId()                        { return bookingId; }
    public void setBookingId(int v)                  { bookingId = v; }
    public int getClientId()                         { return clientId; }
    public void setClientId(int v)                   { clientId = v; }
    public String getBookingType()                   { return bookingType; }
    public void setBookingType(String v)             { bookingType = v; }
    public int getMachineId()                        { return machineId; }
    public void setMachineId(int v)                  { machineId = v; }
    public int getWorkerId()                         { return workerId; }
    public void setWorkerId(int v)                   { workerId = v; }
    public double getRating()                        { return rating; }
    public void setRating(double v)                  { rating = v; }
    public String getReview()                        { return review; }
    public void setReview(String v)                  { review = v; }
    public Timestamp getCreatedAt()                  { return createdAt; }
    public void setCreatedAt(Timestamp v)            { createdAt = v; }
}
