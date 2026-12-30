package com.clubsign.action;

import java.util.List;

import com.clubsign.entity.Activity;
import com.clubsign.entity.ClubStat;
import com.clubsign.entity.MineStat;
import com.clubsign.entity.OverviewStat;
import com.clubsign.entity.Registration;
import com.clubsign.service.RegistrationService;
import com.clubsign.service.StatService;

public class StatAction extends BaseAction {

    private static final long serialVersionUID = 1L;

    private final StatService statService = new StatService();
    private final RegistrationService registrationService = new RegistrationService();

    private OverviewStat overview;
    private List<Activity> activityStats;
    private List<ClubStat> clubStats;
    private ClubStat clubStat;
    private MineStat mineStat;
    private List<Registration> registrations;
    private Integer clubId;

    public String index() {
        requireAdmin();
        loadAdminOverview();
        return "index";
    }

    /** 全局统计查看入口（管理员）：总览指标 + 活动/社团维度统计聚合。 */
    public String global() {
        requireAdmin();
        loadAdminOverview();
        return "index";
    }

    /** 社团统计查看入口（管理员）：按 clubId 查询指定社团的报名与签到统计。 */
    public String club() {
        requireAdmin();
        clubStat = statService.getClubStat(clubId);
        return "club";
    }

    public String mine() {
        loadMine();
        return "mine";
    }

    /** 个人统计查看入口（学生）：当前登录学生的报名 / 签到 / 待参加统计。 */
    public String personal() {
        loadMine();
        return "mine";
    }

    private void loadAdminOverview() {
        overview = statService.getOverview();
        activityStats = statService.getActivityStats();
        clubStats = statService.getClubStats();
    }

    private void loadMine() {
        mineStat = statService.getMineStat(getLoginUser().getId());
        registrations = registrationService.listMy(getLoginUser().getId());
    }

    public OverviewStat getOverview() {
        return overview;
    }

    public List<Activity> getActivityStats() {
        return activityStats;
    }

    public List<ClubStat> getClubStats() {
        return clubStats;
    }

    public MineStat getMineStat() {
        return mineStat;
    }

    public List<Registration> getRegistrations() {
        return registrations;
    }

    public ClubStat getClubStat() {
        return clubStat;
    }

    public void setClubStat(ClubStat clubStat) {
        this.clubStat = clubStat;
    }

    public Integer getClubId() {
        return clubId;
    }

    public void setClubId(Integer clubId) {
        this.clubId = clubId;
    }
}
