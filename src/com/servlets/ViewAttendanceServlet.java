package com.servlets;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import com.dao.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/ViewAttendanceServlet")
public class ViewAttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class AttendanceRecord {
        public String date;
        public String status;

        public AttendanceRecord(String date, String status) {
            this.date = date;
            this.status = status;
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        // Check login session
        if (session == null || session.getAttribute("studentUSN") == null) {
            response.sendRedirect("student/login.jsp");
            return;
        }

        String studentUSN = (String) session.getAttribute("studentUSN");
        String selectedSubjectIdStr = request.getParameter("subjectId");

        try (Connection conn = DatabaseConnection.getConnection()) {

            // ✅ 1. Fetch student ID and semester
            PreparedStatement studentStmt = conn.prepareStatement("SELECT id, semester FROM students WHERE usn = ?");
            studentStmt.setString(1, studentUSN);
            ResultSet studentRs = studentStmt.executeQuery();

            if (!studentRs.next()) {
                request.setAttribute("error", "Student not found.");
                request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);
                return;
            }

            int studentId = studentRs.getInt("id");
            int semesterId = studentRs.getInt("semester"); // ✅ correct column name

            // ✅ 2. Fetch subject list for the student's semester
            PreparedStatement subjectStmt = conn.prepareStatement(
                "SELECT DISTINCT s.id, s.name FROM subjects s " +
                "JOIN teacher_subject_semester tss ON s.id = tss.subject_id " +
                "WHERE tss.semester_id = ?"
            );
            subjectStmt.setInt(1, semesterId);
            ResultSet subjectRs = subjectStmt.executeQuery();

            Map<Integer, String> subjectMap = new LinkedHashMap<>();
            while (subjectRs.next()) {
                subjectMap.put(subjectRs.getInt("id"), subjectRs.getString("name"));
            }

            request.setAttribute("subjectMap", subjectMap);

            // ✅ 3. If subject is selected, fetch attendance
            if (selectedSubjectIdStr != null && !selectedSubjectIdStr.isEmpty()) {
                int subjectId = Integer.parseInt(selectedSubjectIdStr);

                // Safety check
                if (!subjectMap.containsKey(subjectId)) {
                    request.setAttribute("error", "Invalid subject selected.");
                    request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);
                    return;
                }

                PreparedStatement attStmt = conn.prepareStatement(
                    "SELECT date, status FROM attendance " +
                    "WHERE student_id = ? AND subject_id = ? AND semester_id = ? " +
                    "ORDER BY date DESC"
                );
                attStmt.setInt(1, studentId);
                attStmt.setInt(2, subjectId);
                attStmt.setInt(3, semesterId);
                ResultSet attRs = attStmt.executeQuery();

                List<AttendanceRecord> records = new ArrayList<>();
                int present = 0, total = 0;

                while (attRs.next()) {
                    String date = attRs.getString("date");
                    boolean status = attRs.getBoolean("status");

                    records.add(new AttendanceRecord(date, status ? "Present" : "Absent"));
                    if (status) present++;
                    total++;
                }

                double percentage = total > 0 ? ((double) present / total) * 100 : 0.0;

                request.setAttribute("attendanceRecords", records);
                request.setAttribute("selectedSubject", subjectMap.get(subjectId));
                request.setAttribute("attendancePercentage", String.format("%.2f", percentage));
            }

            request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Unable to load attendance.");
            request.getRequestDispatcher("student/view_attendance.jsp").forward(request, response);
        }
    }
}
