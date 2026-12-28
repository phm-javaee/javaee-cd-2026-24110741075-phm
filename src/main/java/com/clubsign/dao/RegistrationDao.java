package com.clubsign.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.clubsign.entity.Registration;
import com.clubsign.util.DBUtil;

public class RegistrationDao {

    private static final String BASE_SELECT =
            "SELECT r.id, r.activity_id, r.user_id, r.reg_time, r.status, r.remark, "
          + "u.username, u.real_name, a.title AS activity_title, a.location AS activity_location, "
          + "a.start_time, a.end_time, a.sign_deadline, a.status AS activity_status, "
          + "k.id AS checkin_id, k.checkin_time, k.checkin_type "
          + "FROM cs_registration r "
          + "JOIN cs_user u ON r.user_id = u.id "
          + "JOIN cs_activity a ON r.activity_id = a.id "
          + "LEFT JOIN cs_checkin k ON k.registration_id = r.id ";

    public Registration findByActivityAndUser(Integer activityId, Integer userId) {
        String sql = BASE_SELECT + "WHERE r.activity_id = ? AND r.user_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, activityId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        } catch (SQLException e) {
            throw new RuntimeException("查询报名记录失败：" + e.getMessage(), e);
        }
    }

    public Registration findById(Integer id) {
        String sql = BASE_SELECT + "WHERE r.id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        } catch (SQLException e) {
            throw new RuntimeException("查询报名记录失败：" + e.getMessage(), e);
        }
    }

    public List<Registration> findByUser(Integer userId) {
        String sql = BASE_SELECT + "WHERE r.user_id = ? ORDER BY r.reg_time DESC";
        return queryList(sql, userId);
    }

    public List<Registration> findByActivity(Integer activityId) {
        String sql = BASE_SELECT + "WHERE r.activity_id = ? ORDER BY r.status DESC, r.reg_time ASC";
        return queryList(sql, activityId);
    }

    public int insert(Integer activityId, Integer userId, String remark) {
        String sql = "INSERT INTO cs_registration (activity_id, user_id, reg_time, status, remark) "
                + "VALUES (?, ?, NOW(), 1, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, activityId);
            ps.setInt(2, userId);
            ps.setString(3, remark);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
            return 0;
        } catch (SQLException e) {
            throw new RuntimeException("保存报名记录失败：" + e.getMessage(), e);
        }
    }

    /** 已取消的报名重新生效 */
    public void reactivate(Integer id, String remark) {
        String sql = "UPDATE cs_registration SET status = 1, reg_time = NOW(), remark = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, remark);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("恢复报名记录失败：" + e.getMessage(), e);
        }
    }

    public void cancel(Integer id) {
        String sql = "UPDATE cs_registration SET status = 0 WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("取消报名失败：" + e.getMessage(), e);
        }
    }

    public int countActive(Integer activityId) {
        String sql = "SELECT COUNT(*) FROM cs_registration WHERE activity_id = ? AND status = 1";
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

    private List<Registration> queryList(String sql, Integer param) {
        List<Registration> list = new ArrayList<Registration>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, param);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(map(rs));
                }
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询报名列表失败：" + e.getMessage(), e);
        }
    }

    private Registration map(ResultSet rs) throws SQLException {
        Registration r = new Registration();
        r.setId(rs.getInt("id"));
        r.setActivityId(rs.getInt("activity_id"));
        r.setUserId(rs.getInt("user_id"));
        r.setUsername(rs.getString("username"));
        r.setRealName(rs.getString("real_name"));
        r.setRegTime(rs.getTimestamp("reg_time"));
        r.setStatus(rs.getInt("status"));
        r.setRemark(rs.getString("remark"));
        r.setActivityTitle(rs.getString("activity_title"));
        r.setActivityLocation(rs.getString("activity_location"));
        r.setStartTime(rs.getTimestamp("start_time"));
        r.setEndTime(rs.getTimestamp("end_time"));
        r.setSignDeadline(rs.getTimestamp("sign_deadline"));
        r.setActivityStatus(rs.getInt("activity_status"));
        int checkinId = rs.getInt("checkin_id");
        r.setCheckinId(rs.wasNull() ? null : checkinId);
        r.setCheckinTime(rs.getTimestamp("checkin_time"));
        r.setCheckinType(rs.getString("checkin_type"));
        return r;
    }
}
