package com.clubsign.service;

import java.util.List;

import com.clubsign.dao.CheckInDao;
import com.clubsign.dao.RegistrationDao;
import com.clubsign.entity.CheckIn;
import com.clubsign.entity.Registration;
import com.clubsign.entity.User;
import com.clubsign.exception.BizException;

public class CheckInService {

    private final CheckInDao checkInDao = new CheckInDao();
    private final RegistrationDao registrationDao = new RegistrationDao();

    /**
     * 签到。self=true 表示学生自助签到，需校验归属与签到时间窗口；
     * self=false 表示管理员代签，仅校验报名有效。
     */
    public void checkIn(Integer registrationId, User user, boolean self) {
        if (user == null) {
            throw new BizException("请先登录");
        }
        Registration registration = registrationDao.findById(registrationId);
        if (registration == null) {
            throw new BizException("报名记录不存在");
        }
        if (!registration.isActive()) {
            throw new BizException("该报名已取消，无法签到");
        }
        if (self && !registration.getUserId().equals(user.getId())) {
            throw new BizException("只能为自己的报名签到");
        }
        if (registration.isCheckedIn() || checkInDao.existsByRegistration(registrationId)) {
            throw new BizException("该报名已经签到，请勿重复签到");
        }
        if (self && !registration.isCanCheckIn()) {
            throw new BizException("当前不在签到时间内（活动开始前 30 分钟至活动结束）");
        }
        if (self) {
            checkInDao.insert(registrationId, "SELF", null);
        } else {
            checkInDao.insert(registrationId, "ADMIN", user.getId());
        }
    }

    public void revoke(Integer registrationId) {
        Registration registration = registrationDao.findById(registrationId);
        if (registration == null) {
            throw new BizException("报名记录不存在");
        }
        if (!checkInDao.existsByRegistration(registrationId)) {
            throw new BizException("该报名尚未签到，无需撤销");
        }
        checkInDao.deleteByRegistration(registrationId);
    }

    public List<CheckIn> listAll() {
        return checkInDao.findAll();
    }
}
