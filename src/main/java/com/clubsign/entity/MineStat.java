package com.clubsign.entity;

public class MineStat {

    private int regCount;
    private int checkinCount;
    private int upcomingCount;

    public int getAttendanceRate() {
        if (regCount <= 0) {
            return 0;
        }
        return (int) Math.round(checkinCount * 100.0 / regCount);
    }

    public int getRegCount() {
        return regCount;
    }

    public void setRegCount(int regCount) {
        this.regCount = regCount;
    }

    public int getCheckinCount() {
        return checkinCount;
    }

    public void setCheckinCount(int checkinCount) {
        this.checkinCount = checkinCount;
    }

    public int getUpcomingCount() {
        return upcomingCount;
    }

    public void setUpcomingCount(int upcomingCount) {
        this.upcomingCount = upcomingCount;
    }
}
