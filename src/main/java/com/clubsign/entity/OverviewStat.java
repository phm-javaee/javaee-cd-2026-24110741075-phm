package com.clubsign.entity;

public class OverviewStat {

    private int totalActivities;
    private int publishedActivities;
    private int draftActivities;
    private int ongoingActivities;
    private int totalStudents;
    private int totalRegs;
    private int totalCheckins;

    public int getAttendanceRate() {
        if (totalRegs <= 0) {
            return 0;
        }
        return (int) Math.round(totalCheckins * 100.0 / totalRegs);
    }

    public int getTotalActivities() {
        return totalActivities;
    }

    public void setTotalActivities(int totalActivities) {
        this.totalActivities = totalActivities;
    }

    public int getPublishedActivities() {
        return publishedActivities;
    }

    public void setPublishedActivities(int publishedActivities) {
        this.publishedActivities = publishedActivities;
    }

    public int getDraftActivities() {
        return draftActivities;
    }

    public void setDraftActivities(int draftActivities) {
        this.draftActivities = draftActivities;
    }

    public int getOngoingActivities() {
        return ongoingActivities;
    }

    public void setOngoingActivities(int ongoingActivities) {
        this.ongoingActivities = ongoingActivities;
    }

    public int getTotalStudents() {
        return totalStudents;
    }

    public void setTotalStudents(int totalStudents) {
        this.totalStudents = totalStudents;
    }

    public int getTotalRegs() {
        return totalRegs;
    }

    public void setTotalRegs(int totalRegs) {
        this.totalRegs = totalRegs;
    }

    public int getTotalCheckins() {
        return totalCheckins;
    }

    public void setTotalCheckins(int totalCheckins) {
        this.totalCheckins = totalCheckins;
    }
}
