package com.clubsign.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.clubsign.entity.Activity;
import com.clubsign.entity.ClubStat;
import com.clubsign.entity.MineStat;
import com.clubsign.entity.OverviewStat;
import com.clubsign.util.DBUtil;

public class StatDao {

    public OverviewStat getOverview() {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM cs_activity) AS total_activities, "
                + "(SELECT COUNT(*) FROM cs_activity WHERE status = 1) AS published_activities, "
                + "(SELECT COUNT(*) FROM cs_activity WHERE status = 0) AS draft_activities, "
                + "(SELECT COUNT(*) FROM cs_activity WHERE status = 1 AND NOW() BETWEEN start_time AND end_time) AS ongoing_activities, "
                + "(SELECT COUNT(*) FROM cs_user WHERE role = 'STUDENT') AS total_students, "
                + "(SELECT COUNT(*) FROM cs_registration WHERE status = 1) AS total_regs, "
                + "(SELECT COUNT(*) FROM cs_checkin) AS total_checkins";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            OverviewStat stat = new OverviewStat();
            if (rs.next()) {
                stat.setTotalActivities(rs.getInt("total_activities"));
                stat.setPublishedActivities(rs.getInt("published_activities"));
                stat.setDraftActivities(rs.getInt("draft_activities"));
                stat.setOngoingActivities(rs.getInt("ongoing_activities"));
                stat.setTotalStudents(rs.getInt("total_students"));
                stat.setTotalRegs(rs.getInt("total_regs"));
                stat.setTotalCheckins(rs.getInt("total_checkins"));
            }
            return stat;
        } catch (SQLException e) {
            throw new RuntimeException("查询统计总览失败：" + e.getMessage(), e);
        }
    }

    public List<Activity> findActivityStats() {
        String sql = "SELECT a.id, a.title, a.location, a.start_time, a.end_time, a.status, "
                + "c.name AS club_name, "
                + "COALESCE(SUM(CASE WHEN r.status = 1 THEN 1 ELSE 0 END), 0) AS reg_count, "
                + "COALESCE(SUM(CASE WHEN k.id IS NOT NULL AND r.status = 1 THEN 1 ELSE 0 END), 0) AS checkin_count "
                + "FROM cs_activity a "
                + "JOIN cs_club c ON a.club_id = c.id "
                + "LEFT JOIN cs_registration r ON r.activity_id = a.id "
                + "LEFT JOIN cs_checkin k ON k.registration_id = r.id "
                + "GROUP BY a.id, c.name, a.title, a.location, a.start_time, a.end_time, a.status "
                + "ORDER BY a.start_time DESC";
        List<Activity> list = new ArrayList<Activity>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Activity a = new Activity();
                a.setId(rs.getInt("id"));
                a.setTitle(rs.getString("title"));
                a.setLocation(rs.getString("location"));
                a.setStartTime(rs.getTimestamp("start_time"));
                a.setEndTime(rs.getTimestamp("end_time"));
                a.setStatus(rs.getInt("status"));
                a.setClubName(rs.getString("club_name"));
                a.setRegCount(rs.getInt("reg_count"));
                a.setCheckinCount(rs.getInt("checkin_count"));
                list.add(a);
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询活动统计失败：" + e.getMessage(), e);
        }
    }

    public List<ClubStat> findClubStats() {
        String sql = "SELECT c.id AS club_id, c.name AS club_name, "
                + "COUNT(DISTINCT a.id) AS activity_count, "
                + "COUNT(DISTINCT CASE WHEN r.status = 1 THEN r.id END) AS reg_count, "
                + "COUNT(DISTINCT CASE WHEN r.status = 1 THEN k.id END) AS checkin_count "
                + "FROM cs_club c "
                + "LEFT JOIN cs_activity a ON a.club_id = c.id "
                + "LEFT JOIN cs_registration r ON r.activity_id = a.id "
                + "LEFT JOIN cs_checkin k ON k.registration_id = r.id "
                + "GROUP BY c.id, c.name "
                + "ORDER BY reg_count DESC";
        List<ClubStat> list = new ArrayList<ClubStat>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                ClubStat s = new ClubStat();
                s.setClubId(rs.getInt("club_id"));
                s.setClubName(rs.getString("club_name"));
                s.setActivityCount(rs.getInt("activity_count"));
                s.setRegCount(rs.getInt("reg_count"));
                s.setCheckinCount(rs.getInt("checkin_count"));
                list.add(s);
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询社团统计失败：" + e.getMessage(), e);
        }
    }

    public ClubStat findClubStatById(Integer clubId) {
        String sql = "SELECT c.id AS club_id, c.name AS club_name, "
                + "COUNT(DISTINCT a.id) AS activity_count, "
                + "COUNT(DISTINCT CASE WHEN r.status = 1 THEN r.id END) AS reg_count, "
                + "COUNT(DISTINCT CASE WHEN r.status = 1 THEN k.id END) AS checkin_count "
                + "FROM cs_club c "
                + "LEFT JOIN cs_activity a ON a.club_id = c.id "
                + "LEFT JOIN cs_registration r ON r.activity_id = a.id "
                + "LEFT JOIN cs_checkin k ON k.registration_id = r.id "
                + "WHERE c.id = ? "
                + "GROUP BY c.id, c.name";
        ClubStat stat = new ClubStat();
        stat.setClubId(clubId);
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, clubId == null ? -1 : clubId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    stat.setClubName(rs.getString("club_name"));
                    stat.setActivityCount(rs.getInt("activity_count"));
                    stat.setRegCount(rs.getInt("reg_count"));
                    stat.setCheckinCount(rs.getInt("checkin_count"));
                }
            }
            return stat;
        } catch (SQLException e) {
            throw new RuntimeException("查询社团统计失败：" + e.getMessage(), e);
        }
    }

    public MineStat getMineStat(Integer userId) {
        String sql = "SELECT COUNT(*) AS reg_count, "
                + "COALESCE(SUM(CASE WHEN k.id IS NOT NULL THEN 1 ELSE 0 END), 0) AS checkin_count, "
                + "COALESCE(SUM(CASE WHEN a.status = 1 AND a.start_time > NOW() THEN 1 ELSE 0 END), 0) AS upcoming_count "
                + "FROM cs_registration r "
                + "JOIN cs_activity a ON r.activity_id = a.id "
                + "LEFT JOIN cs_checkin k ON k.registration_id = r.id "
                + "WHERE r.user_id = ? AND r.status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                MineStat stat = new MineStat();
                if (rs.next()) {
                    stat.setRegCount(rs.getInt("reg_count"));
                    stat.setCheckinCount(rs.getInt("checkin_count"));
                    stat.setUpcomingCount(rs.getInt("upcoming_count"));
                }
                return stat;
            }
        } catch (SQLException e) {
            throw new RuntimeException("查询个人统计失败：" + e.getMessage(), e);
        }
    }
}
