package com.clubsign.entity;

import java.sql.Timestamp;

/**
 * 报名记录，同时聚合对应活动的信息与签到信息，便于页面展示。
 */
public class Registration {

    private Integer id;
    private Integer activityId;
    private Integer userId;
    private String username;
    private String realName;
    private Timestamp regTime;
    private Integer status;
    private String remark;

    private String activityTitle;
    private String activityLocation;
    private Timestamp startTime;
    private Timestamp endTime;
    private Timestamp signDeadline;
    private Integer activityStatus;

    private Integer checkinId;
    private Timestamp checkinTime;
    private String checkinType;

    public boolean isActive() {
        return status != null && status == 1;
    }

    public boolean isCheckedIn() {
        return checkinTime != null;
    }

    /** 学生自助签到条件：报名有效、未签到、活动进行中（开始前30分钟至结束） */
    public boolean isCanCheckIn() {
        if (!isActive() || isCheckedIn()) {
            return false;
        }
        if (activityStatus == null || activityStatus != 1) {
            return false;
        }
        if (startTime == null || endTime == null) {
            return false;
        }
        long now = System.currentTimeMillis();
        return now >= startTime.getTime() - 30L * 60 * 1000 && now <= endTime.getTime();
    }

    /** 取消报名条件：报名有效、未签到、活动尚未开始 */
    public boolean isCanCancel() {
        if (!isActive() || isCheckedIn()) {
            return false;
        }
        return startTime != null && System.currentTimeMillis() < startTime.getTime();
    }

    public String getStatusText() {
        if (status == null || status == 0) {
            return "已取消";
        }
        return "已报名";
    }

    public String getCheckinTypeText() {
        if ("ADMIN".equals(checkinType)) {
            return "管理员代签";
        }
        return "自助签到";
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getActivityId() {
        return activityId;
    }

    public void setActivityId(Integer activityId) {
        this.activityId = activityId;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getRealName() {
        return realName;
    }

    public void setRealName(String realName) {
        this.realName = realName;
    }

    public Timestamp getRegTime() {
        return regTime;
    }

    public void setRegTime(Timestamp regTime) {
        this.regTime = regTime;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public String getActivityTitle() {
        return activityTitle;
    }

    public void setActivityTitle(String activityTitle) {
        this.activityTitle = activityTitle;
    }

    public String getActivityLocation() {
        return activityLocation;
    }

    public void setActivityLocation(String activityLocation) {
        this.activityLocation = activityLocation;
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

    public Integer getActivityStatus() {
        return activityStatus;
    }

    public void setActivityStatus(Integer activityStatus) {
        this.activityStatus = activityStatus;
    }

    public Integer getCheckinId() {
        return checkinId;
    }

    public void setCheckinId(Integer checkinId) {
        this.checkinId = checkinId;
    }

    public Timestamp getCheckinTime() {
        return checkinTime;
    }

    public void setCheckinTime(Timestamp checkinTime) {
        this.checkinTime = checkinTime;
    }

    public String getCheckinType() {
        return checkinType;
    }

    public void setCheckinType(String checkinType) {
        this.checkinType = checkinType;
    }
}
