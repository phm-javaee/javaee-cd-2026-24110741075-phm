package com.clubsign.service;

import java.util.List;

import com.clubsign.dao.StatDao;
import com.clubsign.entity.Activity;
import com.clubsign.entity.ClubStat;
import com.clubsign.entity.MineStat;
import com.clubsign.entity.OverviewStat;

public class StatService {

    private final StatDao statDao = new StatDao();

    public OverviewStat getOverview() {
        return statDao.getOverview();
    }

    public List<Activity> getActivityStats() {
        return statDao.findActivityStats();
    }

    public List<ClubStat> getClubStats() {
        return statDao.findClubStats();
    }

    public ClubStat getClubStat(Integer clubId) {
        return statDao.findClubStatById(clubId);
    }

    public MineStat getMineStat(Integer userId) {
        return statDao.getMineStat(userId);
    }
}
