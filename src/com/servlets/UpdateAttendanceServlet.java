package com.servlets;

import java.io.IOException;
import java.sql.*;
import java.sql.Date;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.dao.DatabaseConnection;

@WebServlet("/UpdateAttendanceServlet")
public class UpdateAttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response); // Handle GET as POST
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String teacherEmail = (String) session.getAttribute("teacherEmail");

        if (teacherEmail == null) {
            response.sendRedirect("../index.jsp?error=Session+expired");
            return;
        }

        String selectedSemesterId = request.getParameter("semesterId");
        String selectedSubjectId = request.getParameter("subjectId");
        String usn = request.getParameter("usn");
        String dateStr = request.getParameter("date");
        String statusStr = request.getParameter("status");

        try (Connection conn = DatabaseConnection.getConnection()) {
            Map<Integer, String> semesterMap = new LinkedHashMap<>();
            Map<Integer, String> subjectMap = new LinkedHashMap<>();

            // Get teacher ID
            int teacherId = -1;
            PreparedStatement teacherStmt = conn.prepareStatement("SELECT id FROM teachers WHERE email = ?");
            teacherStmt.setString(1, teacherEmail);
            ResultSet teacherRs = teacherStmt.executeQuery();
            if (teacherRs.next()) {
                teacherId = teacherRs.getInt("id");
            } else {
                request.setAttribute("error", "Teacher not found.");
                request.getRequestDispatcher("teacher/update_attendance.jsp").forward(request, response);
                return;
            }

            // Get semesters for this teacher
            PreparedStatement semStmt = conn.prepareStatement(
                "SELECT DISTINCT s.id, s.name FROM semesters s " +
                "JOIN teacher_subject_semester tss ON s.id = tss.semester_id " +
                "WHERE tss.teacher_id = ?");
            semStmt.setInt(1, teacherId);
            ResultSet semRs = semStmt.executeQuery();
            while (semRs.next()) {
                semesterMap.put(semRs.getInt("id"), semRs.getString("name"));
            }

            // Get subjects for selected semester
            if (selectedSemesterId != null && !selectedSemesterId.isEmpty()) {
                PreparedStatement subjStmt = conn.prepareStatement(
                    "SELECT sub.id, sub.name FROM subjects sub " +
                    "JOIN teacher_subject_semester tss ON sub.id = tss.subject_id " +
                    "WHERE tss.teacher_id = ? AND tss.semester_id = ?");
                subjStmt.setInt(1, teacherId);
                subjStmt.setInt(2, Integer.parseInt(selectedSemesterId));
                ResultSet subjRs = subjStmt.executeQuery();
                while (subjRs.next()) {
                    subjectMap.put(subjRs.getInt("id"), subjRs.getString("name"));
                }
            }

            // Handle attendance update
            if (usn != null && !usn.isEmpty() &&
                selectedSubjectId != null && !selectedSubjectId.isEmpty() &&
                dateStr != null && !dateStr.isEmpty() &&
                statusStr != null && !statusStr.isEmpty()) {

                PreparedStatement studentStmt = conn.prepareStatement("SELECT id FROM students WHERE usn = ?");
                studentStmt.setString(1, usn);
                ResultSet studentRs = studentStmt.executeQuery();

                if (studentRs.next()) {
                    int studentId = studentRs.getInt("id");
                    Date date = Date.valueOf(dateStr);
                    boolean status = Boolean.parseBoolean(statusStr);

                    PreparedStatement updateStmt = conn.prepareStatement(
                        "UPDATE attendance SET status = ? WHERE student_id = ? AND teacher_id = ? AND subject_id = ? AND semester_id = ? AND date = ?");
                    updateStmt.setBoolean(1, status);
                    updateStmt.setInt(2, studentId);
                    updateStmt.setInt(3, teacherId);
                    updateStmt.setInt(4, Integer.parseInt(selectedSubjectId));
                    updateStmt.setInt(5, Integer.parseInt(selectedSemesterId));
                    updateStmt.setDate(6, date);

                    int rows = updateStmt.executeUpdate();
                    if (rows > 0) {
                        request.setAttribute("success", "Attendance updated successfully.");
                    } else {
                        request.setAttribute("error", "No attendance record found to update.");
                    }
                } else {
                    request.setAttribute("error", "Student with given USN not found.");
                }
            }

            // Pass back to JSP
            request.setAttribute("semesterMap", semesterMap);
            request.setAttribute("subjectMap", subjectMap);
            request.setAttribute("selectedSemesterId", selectedSemesterId);
            request.setAttribute("selectedSubjectId", selectedSubjectId);
            request.setAttribute("usn", usn);
            request.setAttribute("date", dateStr);
            request.setAttribute("status", statusStr);

            request.getRequestDispatcher("teacher/update_attendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
            request.getRequestDispatcher("teacher/update_attendance.jsp").forward(request, response);
        }
    }
}
