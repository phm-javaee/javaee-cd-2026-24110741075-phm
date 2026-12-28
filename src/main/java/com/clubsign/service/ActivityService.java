package com.clubsign.service;

import java.util.List;

import com.clubsign.dao.ActivityDao;
import com.clubsign.dao.ClubDao;
import com.clubsign.entity.Activity;
import com.clubsign.entity.Club;
import com.clubsign.exception.BizException;

public class ActivityService {

    private final ActivityDao activityDao = new ActivityDao();
    private final ClubDao clubDao = new ClubDao();

    public List<Activity> list(String keyword, Integer status, boolean includeDraft) {
        return activityDao.findAll(keyword, status, includeDraft);
    }

    public Activity getRequired(Integer id) {
        if (id == null) {
            throw new BizException("活动编号不能为空");
        }
        Activity activity = activityDao.findById(id);
        if (activity == null) {
            throw new BizException("活动不存在或已被删除");
        }
        return activity;
    }

    public List<Club> listClubs() {
        return clubDao.findAll();
    }

    public void save(Activity activity) {
        validate(activity);
        if (activity.getId() == null) {
            activity.setId(activityDao.insert(activity));
        } else {
            activityDao.update(activity);
        }
    }

    public void delete(Integer id) {
        Activity activity = getRequired(id);
        if (activityDao.countAllRegistrations(id) > 0) {
            throw new BizException("活动「" + activity.getTitle() + "」已有报名记录，不能删除，可将状态改为已结束");
        }
        activityDao.delete(id);
    }

    public void updateStatus(Integer id, int status) {
        getRequired(id);
        if (status < 0 || status > 2) {
            throw new BizException("非法的活动状态");
        }
        activityDao.updateStatus(id, status);
    }

    private void validate(Activity activity) {
        if (activity.getTitle() == null || activity.getTitle().trim().isEmpty()) {
            throw new BizException("活动名称不能为空");
        }
        if (activity.getClubId() == null) {
            throw new BizException("请选择主办社团");
        }
        if (activity.getLocation() == null || activity.getLocation().trim().isEmpty()) {
            throw new BizException("活动地点不能为空");
        }
        if (activity.getStartTime() == null || activity.getEndTime() == null
                || activity.getSignDeadline() == null) {
            throw new BizException("请完整填写活动时间与报名截止时间");
        }
        if (activity.getStartTime().after(activity.getEndTime())) {
            throw new BizException("开始时间不能晚于结束时间");
        }
        if (activity.getSignDeadline().after(activity.getStartTime())) {
            throw new BizException("报名截止时间不能晚于活动开始时间");
        }
        if (activity.getMaxParticipants() == null || activity.getMaxParticipants() <= 0) {
            throw new BizException("人数上限必须大于 0");
        }
        if (activity.getStatus() == null || activity.getStatus() < 0 || activity.getStatus() > 2) {
            activity.setStatus(0);
        }
    }
}
