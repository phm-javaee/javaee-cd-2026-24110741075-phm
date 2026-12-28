package com.clubsign.entity;

import java.sql.Timestamp;

public class Activity {

    private Integer id;
    private String title;
    private Integer clubId;
    private String clubName;
    private String location;
    private Timestamp startTime;
    private Timestamp endTime;
    private Timestamp signDeadline;
    private Integer maxParticipants;
    private Integer status;
    private String description;
    private Timestamp createTime;
    private int regCount;
    private int checkinCount;

    /** 报名是否开放：已发布、未到截止时间、且名额未满 */
    public boolean isRegistrationOpen() {
        if (status == null || status != 1) {
            return false;
        }
        long now = System.currentTimeMillis();
        return signDeadline != null && now <= signDeadline.getTime() && !isFull();
    }

    public boolean isFull() {
        return maxParticipants != null && regCount >= maxParticipants;
    }

    /** 当前是否处于可自助签到的时间段（活动开始前30分钟至活动结束） */
    public boolean isCheckInWindow() {
        if (startTime == null || endTime == null) {
            return false;
        }
        long now = System.currentTimeMillis();
        return now >= startTime.getTime() - 30L * 60 * 1000 && now <= endTime.getTime();
    }

    public String getStatusText() {
        if (status == null) {
            return "未知";
        }
        if (status == 0) {
            return "草稿";
        }
        if (status == 2) {
            return "已结束";
        }
        long now = System.currentTimeMillis();
        if (signDeadline != null && now > signDeadline.getTime()) {
            return "报名截止";
        }
        if (startTime != null && now >= startTime.getTime()) {
            return "进行中";
        }
        return "报名中";
    }

    public String getStatusCss() {
        String text = getStatusText();
        if ("草稿".equals(text)) {
            return "badge-draft";
        }
        if ("已结束".equals(text) || "报名截止".equals(text)) {
            return "badge-ended";
        }
        if ("进行中".equals(text)) {
            return "badge-live";
        }
        return "badge-open";
    }

    /** 为卡片/详情页提供状态 class，用于边框、hover 色条、阴影的状态化 */
    public String getCardCss() {
        String text = getStatusText();
        if ("草稿".equals(text))      return "card-draft";
        if ("已结束".equals(text))    return "card-ended";
        if ("报名截止".equals(text))  return "card-deadline";
        if ("进行中".equals(text))    return "card-live";
        return "card-open";
    }

    /** 签到率（百分比整数） */
    public int getAttendanceRate() {
        if (regCount <= 0) {
            return 0;
        }
        return (int) Math.round(checkinCount * 100.0 / regCount);
    }

    /** 报名进度（百分比，用于进度条） */
    public int getCapacityRate() {
        if (maxParticipants == null || maxParticipants <= 0) {
            return 0;
        }
        int rate = (int) Math.round(regCount * 100.0 / maxParticipants);
        return Math.min(rate, 100);
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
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

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public Timestamp getStartTime() {
        return startTime;
    }

    public void setStartTime(Timestamp startTime) {
        this.startTime = startTime;
    }

    public Timestamp getEndTime() {
        return endTime;
    }

    public void setEndTime(Timestamp endTime) {
        this.endTime = endTime;
    }

    public Timestamp getSignDeadline() {
        return signDeadline;
    }

    public void setSignDeadline(Timestamp signDeadline) {
        this.signDeadline = signDeadline;
    }

    public Integer getMaxParticipants() {
        return maxParticipants;
    }

    public void setMaxParticipants(Integer maxParticipants) {
        this.maxParticipants = maxParticipants;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Timestamp getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Timestamp createTime) {
        this.createTime = createTime;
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
