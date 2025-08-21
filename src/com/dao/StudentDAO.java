package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class StudentDAO {

    public static boolean validateStudent(String name, String usn) {
        boolean status = false;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "SELECT * FROM students WHERE name = ? AND usn = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, name);
            ps.setString(2, usn);
            ResultSet rs = ps.executeQuery();
            status = rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return status;
    }

    public static ResultSet getAttendance(String usn) {
        ResultSet rs = null;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "SELECT date, status FROM attendance WHERE student_usn = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, usn);
            rs = ps.executeQuery();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rs;
    }
}
