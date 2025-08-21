package com.servlets;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import jakarta.servlet.*;
import java.io.IOException;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

import com.dao.DatabaseConnection;

@WebServlet("/TeacherMarkAttendanceServlet")
public class TeacherMarkAttendanceServlet extends HttpServlet {
    private Connection conn;

    public void init() {
        try {
            conn = DatabaseConnection.getConnection();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        String teacherEmail = (session != null) ? (String) session.getAttribute("teacherEmail") : null;

        if (teacherEmail == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String semesterIdParam = request.getParameter("semesterId");
        String subjectIdParam = request.getParameter("subjectId");

        int selectedSemesterId = (semesterIdParam != null && !semesterIdParam.isEmpty()) ? Integer.parseInt(semesterIdParam) : -1;
        int selectedSubjectId = (subjectIdParam != null && !subjectIdParam.isEmpty()) ? Integer.parseInt(subjectIdParam) : -1;

        try {
            int teacherId = getTeacherIdByEmail(teacherEmail);
            Map<Integer, String> semesters = getSemestersByTeacher(teacherId);
            request.setAttribute("semesters", semesters);
            request.setAttribute("selectedSemesterId", selectedSemesterId);

            if (selectedSemesterId != -1) {
                Map<Integer, String> subjects = getSubjectsByTeacherAndSemester(teacherId, selectedSemesterId);
                request.setAttribute("subjects", subjects);
                request.setAttribute("selectedSubjectId", selectedSubjectId);
            }

            if (selectedSemesterId != -1 && selectedSubjectId != -1) {
                String currentDate = LocalDate.now().toString();

                // Check if attendance is already marked
                String checkSql = "SELECT a.date, s.name, s.usn, a.status FROM attendance a JOIN students s ON a.student_id = s.id " +
                                  "WHERE a.teacher_id = ? AND a.subject_id = ? AND a.semester_id = ? AND a.date = ?";
                PreparedStatement ps = conn.prepareStatement(checkSql);
                ps.setInt(1, teacherId);
                ps.setInt(2, selectedSubjectId);
                ps.setInt(3, selectedSemesterId);
                ps.setString(4, currentDate);
                ResultSet rs = ps.executeQuery();

                List<AttendanceRecord> markedAttendance = new ArrayList<>();
                while (rs.next()) {
                    markedAttendance.add(new AttendanceRecord(
                        rs.getString("name"),
                        rs.getString("usn"),
                        rs.getBoolean("status") ? "Present" : "Absent"
                    ));
                }

                if (!markedAttendance.isEmpty()) {
                    request.setAttribute("attendanceAlreadyMarked", true);
                    request.setAttribute("markedAttendance", markedAttendance);
                } else {
                    List<Student> students = getStudentsBySemester(selectedSemesterId);
                    request.setAttribute("students", students);
                }
            }

            request.getRequestDispatcher("teacher/mark_attendance.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error: " + e.getMessage());
        }
    }

    private int getTeacherIdByEmail(String email) throws SQLException {
        PreparedStatement ps = conn.prepareStatement("SELECT id FROM teachers WHERE email = ?");
        ps.setString(1, email);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) return rs.getInt("id");
        throw new SQLException("Teacher not found");
    }

    private Map<Integer, String> getSemestersByTeacher(int teacherId) throws SQLException {
        Map<Integer, String> semesters = new LinkedHashMap<>();
        String sql = "SELECT DISTINCT s.id, s.name FROM semesters s " +
                     "JOIN teacher_subject_semester tss ON s.id = tss.semester_id " +
                     "WHERE tss.teacher_id = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, teacherId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            semesters.put(rs.getInt("id"), rs.getString("name"));
        }
        return semesters;
    }

    private Map<Integer, String> getSubjectsByTeacherAndSemester(int teacherId, int semesterId) throws SQLException {
        Map<Integer, String> subjects = new LinkedHashMap<>();
        String sql = "SELECT sub.id, sub.name FROM subjects sub " +
                     "JOIN teacher_subject_semester tss ON sub.id = tss.subject_id " +
                     "WHERE tss.teacher_id = ? AND tss.semester_id = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, teacherId);
        ps.setInt(2, semesterId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            subjects.put(rs.getInt("id"), rs.getString("name"));
        }
        return subjects;
    }

    private List<Student> getStudentsBySemester(int semesterId) throws SQLException {
        List<Student> students = new ArrayList<>();
        String sql = "SELECT id, name, usn FROM students WHERE semester = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, semesterId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            students.add(new Student(rs.getInt("id"), rs.getString("name"), rs.getString("usn")));
        }
        return students;
    }

    public static class Student {
        private final int id;
        private final String name;
        private final String usn;

        public Student(int id, String name, String usn) {
            this.id = id;
            this.name = name;
            this.usn = usn;
        }

        public int getId() { return id; }
        public String getName() { return name; }
        public String getUsn() { return usn; }
    }

    public static class AttendanceRecord {
        private final String name;
        private final String usn;
        private final String status;

        public AttendanceRecord(String name, String usn, String status) {
            this.name = name;
            this.usn = usn;
            this.status = status;
        }

        public String getName() { return name; }
        public String getUsn() { return usn; }
        public String getStatus() { return status; }
    }

    public void destroy() {
        try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }
}
