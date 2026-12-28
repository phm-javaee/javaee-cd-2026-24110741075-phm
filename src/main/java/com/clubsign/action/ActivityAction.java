package com.clubsign.action;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.clubsign.entity.Activity;
import com.clubsign.entity.Club;
import com.clubsign.entity.Registration;
import com.clubsign.exception.BizException;
import com.clubsign.service.ActivityService;
import com.clubsign.service.RegistrationService;

public class ActivityAction extends BaseAction {

    private static final long serialVersionUID = 1L;
    private static final DateTimeFormatter INPUT_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");

    private final ActivityService activityService = new ActivityService();
    private final RegistrationService registrationService = new RegistrationService();

    private Integer id;
    private String keyword;
    private String status;
    private List<Activity> activities;
    private Activity activity;
    private List<Club> clubs;
    private List<Registration> registrations;
    private Registration myRegistration;
    private Map<Integer, Registration> myRegistrations;

    private String title;
    private Integer clubId;
    private String location;
    private String startTimeStr;
    private String endTimeStr;
    private String signDeadlineStr;
    private Integer maxParticipants;
    private String description;
    private Integer formStatus;

    public String list() {
        Integer statusFilter = null;
        if (status != null && !status.trim().isEmpty()) {
            try {
                statusFilter = Integer.valueOf(status.trim());
            } catch (NumberFormatException ignored) {
                statusFilter = null;
            }
        }
        activities = activityService.list(keyword, statusFilter, isAdmin());
        if (!isAdmin() && getLoginUser() != null) {
            myRegistrations = new HashMap<Integer, Registration>();
            for (Registration registration : registrationService.listMy(getLoginUser().getId())) {
                myRegistrations.put(registration.getActivityId(), registration);
            }
        }
        return "list";
    }

    public String detail() {
        try {
            activity = activityService.getRequired(id);
            if (!isAdmin() && activity.getStatus() != null && activity.getStatus() == 0) {
                throw new BizException("该活动尚未发布");
            }
            if (getLoginUser() != null && !isAdmin()) {
                myRegistration = registrationService.findByActivityAndUser(id, getLoginUser().getId());
            }
            return "detail";
        } catch (BizException e) {
            addActionError(e.getMessage());
            return "detailError";
        }
    }

    public String input() {
        requireAdmin();
        clubs = activityService.listClubs();
        activity = new Activity();
        formStatus = 0;
        return "form";
    }

    public String edit() {
        try {
            requireAdmin();
            activity = activityService.getRequired(id);
            clubs = activityService.listClubs();
            fillForm(activity);
            return "form";
        } catch (BizException e) {
            flashError(e.getMessage());
            return "list";
        }
    }

    public String save() {
        try {
            requireAdmin();
            boolean isNew = id == null;
            Activity entity = bindActivity();
            activityService.save(entity);
            flashSuccess(isNew ? "活动创建成功" : "活动信息已更新");
            return "saved";
        } catch (BizException e) {
            addActionError(e.getMessage());
            clubs = activityService.listClubs();
            return "form";
        }
    }

    public String delete() {
        try {
            requireAdmin();
            activityService.delete(id);
            flashSuccess("活动已删除");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return "deleted";
    }

    public String publish() {
        try {
            requireAdmin();
            activityService.updateStatus(id, 1);
            flashSuccess("活动已发布，学生现在可以报名");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return "changed";
    }

    public String close() {
        try {
            requireAdmin();
            activityService.updateStatus(id, 2);
            flashSuccess("活动已结束，将不再接受报名");
        } catch (BizException e) {
            flashError(e.getMessage());
        }
        return "changed";
    }

    public String participants() {
        try {
            requireAdmin();
            activity = activityService.getRequired(id);
            registrations = registrationService.listByActivity(id);
            return "participants";
        } catch (BizException e) {
            flashError(e.getMessage());
            return "participantsError";
        }
    }

    private Activity bindActivity() {
        Activity entity = new Activity();
        entity.setId(id);
        entity.setTitle(title == null ? null : title.trim());
        entity.setClubId(clubId);
        entity.setLocation(location == null ? null : location.trim());
        entity.setStartTime(parseTime(startTimeStr, "开始时间"));
        entity.setEndTime(parseTime(endTimeStr, "结束时间"));
        entity.setSignDeadline(parseTime(signDeadlineStr, "报名截止时间"));
        entity.setMaxParticipants(maxParticipants);
        entity.setDescription(description);
        entity.setStatus(formStatus == null ? 0 : formStatus);
        return entity;
    }

    private Timestamp parseTime(String value, String label) {
        if (value == null || value.trim().isEmpty()) {
            throw new BizException("请填写" + label);
        }
        try {
            return Timestamp.valueOf(LocalDateTime.parse(value.trim()));
        } catch (DateTimeParseException e) {
            throw new BizException(label + "格式不正确");
        }
    }

    private void fillForm(Activity entity) {
        title = entity.getTitle();
        clubId = entity.getClubId();
        location = entity.getLocation();
        startTimeStr = entity.getStartTime() == null ? ""
                : entity.getStartTime().toLocalDateTime().format(INPUT_FORMAT);
        endTimeStr = entity.getEndTime() == null ? ""
                : entity.getEndTime().toLocalDateTime().format(INPUT_FORMAT);
        signDeadlineStr = entity.getSignDeadline() == null ? ""
                : entity.getSignDeadline().toLocalDateTime().format(INPUT_FORMAT);
        maxParticipants = entity.getMaxParticipants();
        description = entity.getDescription();
        formStatus = entity.getStatus() == 2 ? 2 : entity.getStatus();
    }

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public List<Activity> getActivities() {
        return activities;
    }

    public Activity getActivity() {
        return activity;
    }

    public List<Club> getClubs() {
        return clubs;
    }

    public List<Registration> getRegistrations() {
        return registrations;
    }

    public Registration getMyRegistration() {
        return myRegistration;
    }

    public Map<Integer, Registration> getMyRegistrations() {
        return myRegistrations;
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

    public String getLocation() {
        return location;
    }

    public void setLocation(String location) {
        this.location = location;
    }

    public String getStartTimeStr() {
        return startTimeStr;
    }

    public void setStartTimeStr(String startTimeStr) {
        this.startTimeStr = startTimeStr;
    }

    public String getEndTimeStr() {
        return endTimeStr;
    }

    public void setEndTimeStr(String endTimeStr) {
        this.endTimeStr = endTimeStr;
    }

    public String getSignDeadlineStr() {
        return signDeadlineStr;
    }

    public void setSignDeadlineStr(String signDeadlineStr) {
        this.signDeadlineStr = signDeadlineStr;
    }

    public Integer getMaxParticipants() {
        return maxParticipants;
    }

    public void setMaxParticipants(Integer maxParticipants) {
        this.maxParticipants = maxParticipants;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Integer getFormStatus() {
        return formStatus;
    }

    public void setFormStatus(Integer formStatus) {
        this.formStatus = formStatus;
    }
}
