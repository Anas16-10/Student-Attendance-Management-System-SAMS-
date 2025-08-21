package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AttendanceDAO {

    public static boolean markAttendance(String studentUSN, String status) {
        boolean success = false;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "INSERT INTO attendance (student_usn, date, status) VALUES (?, NOW(), ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, studentUSN);
            ps.setString(2, status);
            success = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return success;
    }

    public static ResultSet getStudentAttendance(String studentUSN) {
        ResultSet rs = null;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "SELECT date, status FROM attendance WHERE student_usn = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, studentUSN);
            rs = ps.executeQuery();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rs;
    }
}
