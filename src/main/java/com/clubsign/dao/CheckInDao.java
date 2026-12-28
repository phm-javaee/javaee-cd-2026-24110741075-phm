package com.clubsign.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.clubsign.entity.CheckIn;
import com.clubsign.util.DBUtil;

public class CheckInDao {

    public boolean existsByRegistration(Integer registrationId) {
        String sql = "SELECT COUNT(*) FROM cs_checkin WHERE registration_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, registrationId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            throw new RuntimeException("查询签到记录失败：" + e.getMessage(), e);
        }
    }

    public void insert(Integer registrationId, String type, Integer operatorId) {
        String sql = "INSERT INTO cs_checkin (registration_id, checkin_time, checkin_type, operator_id) "
                + "VALUES (?, NOW(), ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, registrationId);
            ps.setString(2, type);
            if (operatorId == null) {
                ps.setNull(3, java.sql.Types.INTEGER);
            } else {
                ps.setInt(3, operatorId);
            }
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("保存签到记录失败：" + e.getMessage(), e);
        }
    }

    public void deleteByRegistration(Integer registrationId) {
        String sql = "DELETE FROM cs_checkin WHERE registration_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, registrationId);
            ps.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("撤销签到失败：" + e.getMessage(), e);
        }
    }

    public List<CheckIn> findAll() {
        String sql = "SELECT k.id, k.registration_id, k.checkin_time, k.checkin_type, k.operator_id, "
                + "u.username, u.real_name, a.title AS activity_title, a.location AS activity_location, "
                + "a.start_time, op.real_name AS operator_name "
                + "FROM cs_checkin k "
                + "JOIN cs_registration r ON k.registration_id = r.id "
                + "JOIN cs_user u ON r.user_id = u.id "
                + "JOIN cs_activity a ON r.activity_id = a.id "
                + "LEFT JOIN cs_user op ON k.operator_id = op.id "
                + "ORDER BY k.checkin_time DESC";
        List<CheckIn> list = new ArrayList<CheckIn>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                CheckIn c = new CheckIn();
                c.setId(rs.getInt("id"));
                c.setRegistrationId(rs.getInt("registration_id"));
                c.setCheckinTime(rs.getTimestamp("checkin_time"));
                c.setCheckinType(rs.getString("checkin_type"));
                int operatorId = rs.getInt("operator_id");
                c.setOperatorId(rs.wasNull() ? null : operatorId);
                c.setUsername(rs.getString("username"));
                c.setRealName(rs.getString("real_name"));
                c.setActivityTitle(rs.getString("activity_title"));
                c.setActivityLocation(rs.getString("activity_location"));
                c.setStartTime(rs.getTimestamp("start_time"));
                c.setOperatorName(rs.getString("operator_name"));
                list.add(c);
            }
            return list;
        } catch (SQLException e) {
            throw new RuntimeException("查询签到记录失败：" + e.getMessage(), e);
        }
    }
}
