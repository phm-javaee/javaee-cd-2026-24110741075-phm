package com.clubsign.action;

import java.util.List;

import com.clubsign.entity.Registration;
import com.clubsign.exception.BizException;
import com.clubsign.service.RegistrationService;

public class RegistrationAction extends BaseAction {

    private static final long serialVersionUID = 1L;

    private final RegistrationService registrationService = new RegistrationService();

    private Integer activityId;
    private Integer registrationId;
    private String remark;
    private List<Registration> registrations;

    public String register() {
        try {
            requireStudent();
            registrationService.register(activityId, getLoginUser(), remark);
            flashSuccess("报名成功，请按时参加活动");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return detailRedirect();
    }

    public String cancel() {
        try {
            requireStudent();
            registrationService.cancel(registrationId, getLoginUser());
            flashSuccess("已取消报名");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return detailRedirect();
    }

    public String my() {
        registrations = registrationService.listMy(getLoginUser().getId());
        return "my";
    }

    private String detailRedirect() {
        if (activityId != null) {
            return "detail";
        }
        return "my";
    }

    public Integer getActivityId() {
        return activityId;
    }

    public void setActivityId(Integer activityId) {
        this.activityId = activityId;
    }

    public Integer getRegistrationId() {
        return registrationId;
    }

    public void setRegistrationId(Integer registrationId) {
        this.registrationId = registrationId;
    }

    public String getRemark() {
        return remark;
    }

    public void setRemark(String remark) {
        this.remark = remark;
    }

    public List<Registration> getRegistrations() {
        return registrations;
    }
}
