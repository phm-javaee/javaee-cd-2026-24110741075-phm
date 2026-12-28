package com.clubsign.action;

import java.util.List;

import com.clubsign.entity.CheckIn;
import com.clubsign.exception.BizException;
import com.clubsign.service.CheckInService;

public class CheckInAction extends BaseAction {

    private static final long serialVersionUID = 1L;

    private final CheckInService checkInService = new CheckInService();

    private Integer registrationId;
    private Integer activityId;
    private List<CheckIn> checkins;

    public String doCheckIn() {
        try {
            requireStudent();
            checkInService.checkIn(registrationId, getLoginUser(), true);
            flashSuccess("签到成功，祝你活动愉快");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return activityId != null ? "detail" : "my";
    }

    public String manual() {
        try {
            requireAdmin();
            checkInService.checkIn(registrationId, getLoginUser(), false);
            flashSuccess("代签到成功");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return "participants";
    }

    public String revoke() {
        try {
            requireAdmin();
            checkInService.revoke(registrationId);
            flashSuccess("已撤销该签到记录");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return "participants";
    }

    public String list() {
        requireAdmin();
        checkins = checkInService.listAll();
        return "list";
    }

    public Integer getRegistrationId() {
        return registrationId;
    }

    public void setRegistrationId(Integer registrationId) {
        this.registrationId = registrationId;
    }

    public Integer getActivityId() {
        return activityId;
    }

    public void setActivityId(Integer activityId) {
        this.activityId = activityId;
    }

    public List<CheckIn> getCheckins() {
        return checkins;
    }
}
