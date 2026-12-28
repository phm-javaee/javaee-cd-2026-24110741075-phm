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
    private MineStat mineStat;
    private List<Registration> registrations;

    public String index() {
        requireAdmin();
        overview = statService.getOverview();
        activityStats = statService.getActivityStats();
        clubStats = statService.getClubStats();
        return "index";
    }

    public String mine() {
        mineStat = statService.getMineStat(getLoginUser().getId());
        registrations = registrationService.listMy(getLoginUser().getId());
        return "mine";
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
}
