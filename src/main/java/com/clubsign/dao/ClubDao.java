package com.clubsign.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import com.clubsign.entity.Club;
import com.clubsign.util.DBUtil;

public class ClubDao {

    public List<Club> findAll() {
        String sql = "SELECT id, name, leader, description FROM cs_club ORDER BY id";
        List<Club> list = new ArrayList<Club>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Club club = new Club();
                club.setId(rs.getInt("id"));
                club.setName(rs.getString("name"));
                club.setLeader(rs.getString("leader"));
                club.setDescription(rs.getString("description"));
                list.add(club);
            }
            return list;
        } catch (Exception e) {
            throw new RuntimeException("查询社团失败：" + e.getMessage(), e);
        }
    }
}
