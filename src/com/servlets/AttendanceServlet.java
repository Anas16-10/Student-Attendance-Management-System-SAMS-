package com.servlets;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.ServletException;
import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;

import com.dao.DatabaseConnection;

@WebServlet("/AttendanceServlet")
public class AttendanceServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("teacherEmail") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String teacherEmail = (String) session.getAttribute("teacherEmail");
        int subjectId = Integer.parseInt(request.getParameter("subjectId"));
        int semesterId = Integer.parseInt(request.getParameter("semesterId"));

        try (Connection conn = DatabaseConnection.getConnection()) {

            // Get teacherId
            int teacherId = -1;
            PreparedStatement teacherStmt = conn.prepareStatement("SELECT id FROM teachers WHERE email = ?");
            teacherStmt.setString(1, teacherEmail);
            ResultSet teacherRs = teacherStmt.executeQuery();
            if (teacherRs.next()) {
                teacherId = teacherRs.getInt("id");
            } else {
                response.getWriter().println("Teacher not found.");
                return;
            }

            String currentDate = LocalDate.now().toString();

            // Get students in that semester
            PreparedStatement studentStmt = conn.prepareStatement("SELECT id FROM students WHERE semester = ?");
            studentStmt.setInt(1, semesterId);
            ResultSet studentRs = studentStmt.executeQuery();

            PreparedStatement insertStmt = conn.prepareStatement(
                "INSERT INTO attendance (student_id, teacher_id, subject_id, semester_id, date, status) VALUES (?, ?, ?, ?, ?, ?)");

            while (studentRs.next()) {
                int studentId = studentRs.getInt("id");
                String statusParam = request.getParameter("status_" + studentId);

                if (statusParam != null) {
                    boolean isPresent = "Present".equalsIgnoreCase(statusParam);
                    insertStmt.setInt(1, studentId);
                    insertStmt.setInt(2, teacherId);
                    insertStmt.setInt(3, subjectId);
                    insertStmt.setInt(4, semesterId);
                    insertStmt.setString(5, currentDate);
                    insertStmt.setBoolean(6, isPresent);
                    insertStmt.addBatch();
                }
            }

            insertStmt.executeBatch();
            response.sendRedirect("teacher/dashboard.jsp?message=Attendance+Marked+Successfully");

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error marking attendance: " + e.getMessage());
        }
    }
}
