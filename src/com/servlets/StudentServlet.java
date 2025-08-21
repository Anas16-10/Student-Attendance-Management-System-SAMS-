package com.servlets;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import com.dao.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/StudentServlet")
public class StudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class AttendanceRecord {
        public String date;
        public String status;
        public String subject;

        public AttendanceRecord(String date, String status, String subject) {
            this.date = date;
            this.status = status;
            this.subject = subject;
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String studentUSN = (session != null) ? (String) session.getAttribute("studentUSN") : null;

        if (studentUSN == null) {
            response.sendRedirect(request.getContextPath() + "/student/login.jsp");
            return;
        }

        try (Connection conn = DatabaseConnection.getConnection()) {
            // 1. Get student ID
            PreparedStatement stmt = conn.prepareStatement("SELECT id FROM students WHERE usn = ?");
            stmt.setString(1, studentUSN);
            ResultSet rs = stmt.executeQuery();

            if (!rs.next()) {
                request.setAttribute("error", "Student not found");
                request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);
                return;
            }

            int studentId = rs.getInt("id");

            // 2. Get attendance details with subject name
            PreparedStatement attStmt = conn.prepareStatement(
                "SELECT a.date, a.status, s.name AS subject_name " +
                "FROM attendance a " +
                "JOIN subjects s ON a.subject_id = s.id " +
                "WHERE a.student_id = ? ORDER BY a.date DESC"
            );
            attStmt.setInt(1, studentId);
            ResultSet attRs = attStmt.executeQuery();

            List<AttendanceRecord> attendanceRecords = new ArrayList<>();
            while (attRs.next()) {
                String date = attRs.getString("date");
                String status = attRs.getBoolean("status") ? "Present" : "Absent";
                String subject = attRs.getString("subject_name");
                attendanceRecords.add(new AttendanceRecord(date, status, subject));
            }

            request.setAttribute("attendanceRecords", attendanceRecords);
            request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Unable to fetch attendance");
            request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);
        }
    }
}
