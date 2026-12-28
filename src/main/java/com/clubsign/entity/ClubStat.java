package com.clubsign.entity;

public class ClubStat {

    private Integer clubId;
    private String clubName;
    private int activityCount;
    private int regCount;
    private int checkinCount;

    public int getAttendanceRate() {
        if (regCount <= 0) {
            return 0;
        }
        return (int) Math.round(checkinCount * 100.0 / regCount);
    }

    public Integer getClubId() {
        return clubId;
    }

    public void setClubId(Integer clubId) {
        this.clubId = clubId;
    }

    public String getClubName() {
        return clubName;
    }

    public void setClubName(String clubName) {
        this.clubName = clubName;
    }

    public int getActivityCount() {
        return activityCount;
    }

    public void setActivityCount(int activityCount) {
        this.activityCount = activityCount;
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
}
