package com.servlets;

import java.io.IOException;
import java.sql.*;
import java.util.*;

import com.dao.AttendanceRecord;
import com.dao.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/TeacherViewAttendanceServlet")
public class TeacherViewAttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("teacherEmail") == null) {
            response.sendRedirect("teacher/login.jsp");
            return;
        }

        String teacherEmail = (String) session.getAttribute("teacherEmail");
        String semesterIdStr = request.getParameter("semesterId");
        String subjectIdStr = request.getParameter("subjectId");
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");

        boolean attendanceQueried = false;

        try (Connection conn = DatabaseConnection.getConnection()) {

            // Step 1: Get teacher ID
            int teacherId = -1;
            PreparedStatement ps = conn.prepareStatement("SELECT id FROM teachers WHERE email = ?");
            ps.setString(1, teacherEmail);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                teacherId = rs.getInt("id");
            } else {
                request.setAttribute("error", "Teacher not found.");
                request.getRequestDispatcher("teacher/view_attendance.jsp").forward(request, response);
                return;
            }

            // Step 2: Get all semesters taught by the teacher
            Map<Integer, String> semesterMap = new LinkedHashMap<>();
            PreparedStatement semStmt = conn.prepareStatement(
                    "SELECT DISTINCT sem.id, sem.name FROM teacher_subject_semester tss " +
                    "JOIN semesters sem ON tss.semester_id = sem.id WHERE tss.teacher_id = ?");
            semStmt.setInt(1, teacherId);
            ResultSet semRs = semStmt.executeQuery();
            while (semRs.next()) {
                semesterMap.put(semRs.getInt("id"), semRs.getString("name"));
            }
            request.setAttribute("semesterMap", semesterMap);

            // Step 3: Get all subjects taught by the teacher in the selected semester
            Map<Integer, String> subjectMap = new LinkedHashMap<>();
            if (semesterIdStr != null && !semesterIdStr.isEmpty()) {
                int semesterId = Integer.parseInt(semesterIdStr);
                PreparedStatement subStmt = conn.prepareStatement(
                        "SELECT s.id, s.name FROM teacher_subject_semester tss " +
                        "JOIN subjects s ON tss.subject_id = s.id " +
                        "WHERE tss.teacher_id = ? AND tss.semester_id = ?");
                subStmt.setInt(1, teacherId);
                subStmt.setInt(2, semesterId);
                ResultSet subRs = subStmt.executeQuery();
                while (subRs.next()) {
                    subjectMap.put(subRs.getInt("id"), subRs.getString("name"));
                }
                request.setAttribute("subjectMap", subjectMap);
            }

            // Step 4: If subject and semester selected, fetch attendance records
            if (semesterIdStr != null && subjectIdStr != null &&
                    !semesterIdStr.isEmpty() && !subjectIdStr.isEmpty()) {

                attendanceQueried = true;

                int semesterId = Integer.parseInt(semesterIdStr);
                int subjectId = Integer.parseInt(subjectIdStr);

                Map<String, List<AttendanceRecord>> studentAttendanceMap = new LinkedHashMap<>();

                PreparedStatement studentStmt = conn.prepareStatement(
                        "SELECT id, name, usn FROM students WHERE semester = ?");
                studentStmt.setInt(1, semesterId);
                ResultSet studentRs = studentStmt.executeQuery();

                while (studentRs.next()) {
                    int studentId = studentRs.getInt("id");
                    String studentName = studentRs.getString("name");
                    String studentUSN = studentRs.getString("usn");
                    String studentKey = studentName + " (" + studentUSN + ")";

                    StringBuilder query = new StringBuilder(
                            "SELECT date, status FROM attendance WHERE student_id = ? " +
                            "AND subject_id = ? AND teacher_id = ?");

                    if (fromDate != null && !fromDate.isEmpty()) {
                        query.append(" AND date >= '").append(fromDate).append("'");
                    }
                    if (toDate != null && !toDate.isEmpty()) {
                        query.append(" AND date <= '").append(toDate).append("'");
                    }

                    query.append(" ORDER BY date DESC");

                    PreparedStatement attendanceStmt = conn.prepareStatement(query.toString());
                    attendanceStmt.setInt(1, studentId);
                    attendanceStmt.setInt(2, subjectId);
                    attendanceStmt.setInt(3, teacherId);
                    ResultSet attendanceRs = attendanceStmt.executeQuery();

                    List<AttendanceRecord> records = new ArrayList<>();
                    while (attendanceRs.next()) {
                        String date = attendanceRs.getString("date");
                        String status = attendanceRs.getBoolean("status") ? "Present" : "Absent";
                        records.add(new AttendanceRecord(date, status));
                    }

                    studentAttendanceMap.put(studentKey, records);
                }

                request.setAttribute("studentAttendanceMap", studentAttendanceMap);
            }

            request.setAttribute("attendanceQueried", attendanceQueried);
            request.getRequestDispatcher("teacher/view_attendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Something went wrong while loading attendance.");
            request.getRequestDispatcher("teacher/view_attendance.jsp").forward(request, response);
        }
    }
}
