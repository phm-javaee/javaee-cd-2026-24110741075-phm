package com.clubsign.service;

import java.util.List;

import com.clubsign.dao.ActivityDao;
import com.clubsign.dao.RegistrationDao;
import com.clubsign.entity.Activity;
import com.clubsign.entity.Registration;
import com.clubsign.entity.User;
import com.clubsign.exception.BizException;

public class RegistrationService {

    private final RegistrationDao registrationDao = new RegistrationDao();
    private final ActivityDao activityDao = new ActivityDao();

    public void register(Integer activityId, User user, String remark) {
        if (user == null) {
            throw new BizException("请先登录");
        }
        Activity activity = activityDao.findById(activityId);
        if (activity == null) {
            throw new BizException("活动不存在或已被删除");
        }
        if (activity.getStatus() == null || activity.getStatus() != 1) {
            throw new BizException("该活动暂未开放报名");
        }
        long now = System.currentTimeMillis();
        if (activity.getSignDeadline() != null && now > activity.getSignDeadline().getTime()) {
            throw new BizException("该活动报名已截止");
        }
        if (activity.getStartTime() != null && now >= activity.getStartTime().getTime()) {
            throw new BizException("活动已经开始，无法报名");
        }
        if (activity.isFull()) {
            throw new BizException("报名名额已满（上限 " + activity.getMaxParticipants() + " 人）");
        }

        Registration existing = registrationDao.findByActivityAndUser(activityId, user.getId());
        if (existing != null && existing.isActive()) {
            throw new BizException("你已报名该活动，无需重复报名");
        }
        if (existing != null) {
            registrationDao.reactivate(existing.getId(), remark);
        } else {
            registrationDao.insert(activityId, user.getId(), remark);
        }
    }

    public void cancel(Integer registrationId, User user) {
        Registration registration = registrationDao.findById(registrationId);
        if (registration == null) {
            throw new BizException("报名记录不存在");
        }
        if (!registration.getUserId().equals(user.getId())) {
            throw new BizException("只能取消自己的报名记录");
        }
        if (!registration.isActive()) {
            throw new BizException("该报名已取消");
        }
        if (registration.isCheckedIn()) {
            throw new BizException("已签到，不能取消报名");
        }
        if (!registration.isCanCancel()) {
            throw new BizException("活动已经开始，无法取消报名");
        }
        registrationDao.cancel(registrationId);
    }

    public Registration findByActivityAndUser(Integer activityId, Integer userId) {
        if (activityId == null || userId == null) {
            return null;
        }
        return registrationDao.findByActivityAndUser(activityId, userId);
    }

    public List<Registration> listMy(Integer userId) {
        return registrationDao.findByUser(userId);
    }

    public List<Registration> listByActivity(Integer activityId) {
        return registrationDao.findByActivity(activityId);
    }

    public int countActive(Integer activityId) {
        return registrationDao.countActive(activityId);
    }
}
