package com.agribuild.model;
import java.sql.Date;
import java.sql.Timestamp;
public class Booking {
    private int bookingId, clientId, machineId, workerId;
    private String clientName, bookingType, machineName, ownerName, ownerPhone, workerName, workerPhone;
    private String status, notes, workerSkill;
    private Date startDate, endDate;
    private double totalCost, pricePerDay;
    private boolean rated;
    private Timestamp createdAt;
    public Booking() {}
    public int getBookingId()                        { return bookingId; }
    public void setBookingId(int v)                  { bookingId = v; }
    public int getClientId()                         { return clientId; }
    public void setClientId(int v)                   { clientId = v; }
    public String getClientName()                    { return clientName; }
    public void setClientName(String v)              { clientName = v; }
    public String getBookingType()                   { return bookingType; }
    public void setBookingType(String v)             { bookingType = v; }
    public int getMachineId()                        { return machineId; }
    public void setMachineId(int v)                  { machineId = v; }
    public String getMachineName()                   { return machineName; }
    public void setMachineName(String v)             { machineName = v; }
    public String getOwnerName()                     { return ownerName; }
    public void setOwnerName(String v)               { ownerName = v; }
    public String getOwnerPhone()                    { return ownerPhone; }
    public void setOwnerPhone(String v)              { ownerPhone = v; }
    public int getWorkerId()                         { return workerId; }
    public void setWorkerId(int v)                   { workerId = v; }
    public String getWorkerName()                    { return workerName; }
    public void setWorkerName(String v)              { workerName = v; }
    public String getWorkerPhone()                   { return workerPhone; }
    public void setWorkerPhone(String v)             { workerPhone = v; }
    public String getWorkerSkill()                   { return workerSkill; }
    public void setWorkerSkill(String v)             { workerSkill = v; }
    public Date getStartDate()                       { return startDate; }
    public void setStartDate(Date v)                 { startDate = v; }
    public Date getEndDate()                         { return endDate; }
    public void setEndDate(Date v)                   { endDate = v; }
    public double getTotalCost()                     { return totalCost; }
    public void setTotalCost(double v)               { totalCost = v; }
    public double getPricePerDay()                   { return pricePerDay; }
    public void setPricePerDay(double v)             { pricePerDay = v; }
    public String getStatus()                        { return status; }
    public void setStatus(String v)                  { status = v; }
    public String getNotes()                         { return notes; }
    public void setNotes(String v)                   { notes = v; }
    public boolean isRated()                         { return rated; }
    public void setRated(boolean v)                  { rated = v; }
    public Timestamp getCreatedAt()                  { return createdAt; }
    public void setCreatedAt(Timestamp v)            { createdAt = v; }
    public long getDays() {
        if (startDate == null || endDate == null) return 0;
        return Math.max(1, (endDate.getTime() - startDate.getTime()) / (1000*60*60*24));
    }
}
