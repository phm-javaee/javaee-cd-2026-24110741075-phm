package com.clubsign.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.clubsign.entity.Activity;
import com.clubsign.util.DBUtil;

public class ActivityDao {

    private static final String BASE_SELECT =
            "SELECT a.id, a.title, a.club_id, c.name AS club_name, a.location, a.start_time, "
          + "a.end_time, a.sign_deadline, a.max_participants, a.status, a.description, a.create_time, "
          + "COALESCE(rc.reg_count, 0) AS reg_count, COALESCE(cc.checkin_count, 0) AS checkin_count "
          + "FROM cs_activity a "
          + "JOIN cs_club c ON a.club_id = c.id "
          + "LEFT JOIN (SELECT activity_id, COUNT(*) AS reg_count FROM cs_registration "
          + "           WHERE status = 1 GROUP BY activity_id) rc ON rc.activity_id = a.id "
          + "LEFT JOIN (SELECT r.activity_id, COUNT(*) AS checkin_count FROM cs_checkin k "
          + "           JOIN cs_registration r ON k.registration_id = r.id "
          + "           WHERE r.status = 1 GROUP BY r.activity_id) cc ON cc.activity_id = a.id ";

    /**
     * 查询活动列表。includeDraft=false 时仅展示已发布/已结束的活动。
     */
    public List<Activity> findAll(String keyword, Integer status, boolean includeDraft) {
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        List<String> conditions = new ArrayList<String>();
        List<Object> params = new ArrayList<Object>();

        if (status != null) {
            conditions.add("a.status = ?");
            params.add(status);
        } else if (!includeDraft) {
            conditions.add("a.status <> 0");
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            conditions.add("(a.title LIKE ? OR c.name LIKE ? OR a.location LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (!conditions.isEmpty()) {
            sql.append(" WHERE ").append(String.join(" AND ", conditions));
        }
        sql.append(" ORDER BY a.status ASC, a.start_time ASC");

        List<Activity> list = new ArrayList<Activity>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询活动列表失败：" + e.getMessage(), e);
        }
    }

    public Activity findById(Integer id) {
        String sql = BASE_SELECT + " WHERE a.id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        } catch (SQLException e) {
            throw new RuntimeException("查询活动失败：" + e.getMessage(), e);
        }
    }

    public int insert(Activity activity) {
        String sql = "INSERT INTO cs_activity "
                + "(title, club_id, location, start_time, end_time, sign_deadline, max_participants, status, description) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, activity.getTitle());
            ps.setInt(2, activity.getClubId());
            ps.setString(3, activity.getLocation());
            ps.setTimestamp(4, activity.getStartTime());
            ps.setTimestamp(5, activity.getEndTime());
            ps.setTimestamp(6, activity.getSignDeadline());
            ps.setInt(7, activity.getMaxParticipants());
            ps.setInt(8, activity.getStatus());
            ps.setString(9, activity.getDescription());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
            return 0;
        } catch (SQLException e) {
            throw new RuntimeException("新增活动失败：" + e.getMessage(), e);
        }
    }

    public void update(Activity activity) {
        String sql = "UPDATE cs_activity SET title = ?, club_id = ?, location = ?, start_time = ?, "
                + "end_time = ?, sign_deadline = ?, max_participants = ?, status = ?, description = ? "
                + "WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, activity.getTitle());
            ps.setInt(2, activity.getClubId());
            ps.setString(3, activity.getLocation());
            ps.setTimestamp(4, activity.getStartTime());
            ps.setTimestamp(5, activity.getEndTime());
            ps.setTimestamp(6, activity.getSignDeadline());
            ps.setInt(7, activity.getMaxParticipants());
            ps.setInt(8, activity.getStatus());
            ps.setString(9, activity.getDescription());
            ps.setInt(10, activity.getId());
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("更新活动失败：" + e.getMessage(), e);
        }
    }

    public void delete(Integer id) {
        String sql = "DELETE FROM cs_activity WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("删除活动失败：" + e.getMessage(), e);
        }
    }

    public void updateStatus(Integer id, int status) {
        String sql = "UPDATE cs_activity SET status = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, status);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("更新活动状态失败：" + e.getMessage(), e);
        }
    }

    /** 活动下的报名记录总数（含已取消），用于删除前校验 */
    public int countAllRegistrations(Integer activityId) {
        String sql = "SELECT COUNT(*) FROM cs_registration WHERE activity_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, activityId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        } catch (SQLException e) {
            throw new RuntimeException("统计报名人数失败：" + e.getMessage(), e);
        }
    }

    private Activity map(ResultSet rs) throws SQLException {
        Activity a = new Activity();
        a.setId(rs.getInt("id"));
        a.setTitle(rs.getString("title"));
        a.setClubId(rs.getInt("club_id"));
        a.setClubName(rs.getString("club_name"));
        a.setLocation(rs.getString("location"));
        a.setStartTime(rs.getTimestamp("start_time"));
        a.setEndTime(rs.getTimestamp("end_time"));
        a.setSignDeadline(rs.getTimestamp("sign_deadline"));
        a.setMaxParticipants(rs.getInt("max_participants"));
        a.setStatus(rs.getInt("status"));
        a.setDescription(rs.getString("description"));
        a.setCreateTime(rs.getTimestamp("create_time"));
        a.setRegCount(rs.getInt("reg_count"));
        a.setCheckinCount(rs.getInt("checkin_count"));
        return a;
    }
}
