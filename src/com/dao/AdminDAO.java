package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AdminDAO {

    public static boolean addTeacher(String name, String email, String password) {
        boolean status = false;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "INSERT INTO teachers (name, email, password) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            status = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return status;
    }

    public static boolean deleteTeacher(String email) {
        boolean status = false;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "DELETE FROM teachers WHERE email = ?";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, email);
            status = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return status;
    }

    public static boolean addStudent(String name, String usn, String password) {
        boolean status = false;
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "INSERT INTO students (name, usn, password) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(query);
            ps.setString(1, name);
            ps.setString(2, usn);
            ps.setString(3, password);
            status = ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return status;
    }
}
