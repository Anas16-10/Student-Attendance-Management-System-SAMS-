package com.servlets;

import com.dao.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String role = request.getParameter("role");
        String action = request.getParameter("action");

        if ("teacher".equals(role)) {
            switch (action) {
                case "add":
                    addTeacher(request, response);
                    break;
                case "edit":
                    editTeacher(request, response);
                    break;
                case "delete":
                    deleteTeacher(request, response);
                    break;
            }
        } else if ("student".equals(role)) {
            switch (action) {
                case "add":
                    addStudent(request, response);
                    break;
                case "edit":
                    editStudent(request, response);
                    break;
                case "delete":
                    deleteStudent(request, response);
                    break;
            }
        }
    }

    private void addTeacher(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        String[] semesterIds = request.getParameterValues("semester_id[]");
        String[] subjectIds = request.getParameterValues("subject_id[]");

        try (Connection conn = DatabaseConnection.getConnection()) {
            String insertTeacher = "INSERT INTO teachers (name, email, password) VALUES (?, ?, ?)";
            PreparedStatement teacherStmt = conn.prepareStatement(insertTeacher, Statement.RETURN_GENERATED_KEYS);
            teacherStmt.setString(1, name);
            teacherStmt.setString(2, email);
            teacherStmt.setString(3, password);
            teacherStmt.executeUpdate();

            ResultSet generatedKeys = teacherStmt.getGeneratedKeys();
            if (generatedKeys.next()) {
                int teacherId = generatedKeys.getInt(1);

                if (semesterIds != null && subjectIds != null) {
                    String mappingSQL = "INSERT INTO teacher_subject_semester (teacher_id, subject_id, semester_id) VALUES (?, ?, ?)";
                    PreparedStatement mappingStmt = conn.prepareStatement(mappingSQL);

                    for (String semId : semesterIds) {
                        for (String subId : subjectIds) {
                            mappingStmt.setInt(1, teacherId);
                            mappingStmt.setInt(2, Integer.parseInt(subId));
                            mappingStmt.setInt(3, Integer.parseInt(semId));
                            mappingStmt.addBatch();
                        }
                    }
                    mappingStmt.executeBatch();
                    mappingStmt.close();
                }
            }
            response.sendRedirect("admin/manage_teachers.jsp?status=added");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/manage_teachers.jsp?status=error");
        }
    }

    private void editTeacher(HttpServletRequest request, HttpServletResponse response)
        throws IOException {
    int teacherId = Integer.parseInt(request.getParameter("teacher_id"));
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String password = request.getParameter("password");  // Handle password

    String[] assignments = request.getParameterValues("assignments");  // Handle subject-semester mapping

    try (Connection conn = DatabaseConnection.getConnection()) {
        // Update teacher information
        String updateTeacher = "UPDATE teachers SET name = ?, email = ?, password = ? WHERE id = ?";
        PreparedStatement updateStmt = conn.prepareStatement(updateTeacher);
        updateStmt.setString(1, name);
        updateStmt.setString(2, email);
        updateStmt.setString(3, password);  // Update password
        updateStmt.setInt(4, teacherId);
        updateStmt.executeUpdate();
        updateStmt.close();

        // Remove old subject-semester mappings
        String deleteMappings = "DELETE FROM teacher_subject_semester WHERE teacher_id = ?";
        PreparedStatement deleteStmt = conn.prepareStatement(deleteMappings);
        deleteStmt.setInt(1, teacherId);
        deleteStmt.executeUpdate();
        deleteStmt.close();

        // Insert new subject-semester mappings based on assignments
        if (assignments != null) {
            String mappingSQL = "INSERT INTO teacher_subject_semester (teacher_id, subject_id, semester_id) VALUES (?, ?, ?)";
            PreparedStatement mappingStmt = conn.prepareStatement(mappingSQL);

            for (String assignment : assignments) {
                String[] parts = assignment.split("-");
                int subjectId = Integer.parseInt(parts[0]);
                int semesterId = Integer.parseInt(parts[1]);

                mappingStmt.setInt(1, teacherId);
                mappingStmt.setInt(2, subjectId);
                mappingStmt.setInt(3, semesterId);
                mappingStmt.addBatch();
            }
            mappingStmt.executeBatch();
            mappingStmt.close();
        }

        response.sendRedirect("admin/manage_teachers.jsp?status=edited");
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("admin/manage_teachers.jsp?status=error");
    }
}


    private void deleteTeacher(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String email = request.getParameter("email");

        try (Connection conn = DatabaseConnection.getConnection()) {
            String getTeacherIdSQL = "SELECT id FROM teachers WHERE email = ?";
            PreparedStatement getTeacherStmt = conn.prepareStatement(getTeacherIdSQL);
            getTeacherStmt.setString(1, email);
            ResultSet rs = getTeacherStmt.executeQuery();

            if (rs.next()) {
                int teacherId = rs.getInt("id");

                PreparedStatement deleteMappingStmt = conn.prepareStatement("DELETE FROM teacher_subject_semester WHERE teacher_id = ?");
                deleteMappingStmt.setInt(1, teacherId);
                deleteMappingStmt.executeUpdate();

                PreparedStatement deleteTeacherStmt = conn.prepareStatement("DELETE FROM teachers WHERE id = ?");
                deleteTeacherStmt.setInt(1, teacherId);
                deleteTeacherStmt.executeUpdate();

                deleteMappingStmt.close();
                deleteTeacherStmt.close();
            }
            getTeacherStmt.close();
            response.sendRedirect("admin/manage_teachers.jsp?status=deleted");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/manage_teachers.jsp?status=error");
        }
    }


    private void addStudent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String name = request.getParameter("name");
        String usn = request.getParameter("usn");
        int semester = Integer.parseInt(request.getParameter("semester_id"));

        try (Connection conn = DatabaseConnection.getConnection()) {
            String sql = "INSERT INTO students (name, usn, semester) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, usn);
            ps.setInt(3, semester);
            ps.executeUpdate();
            ps.close();

            response.sendRedirect("admin/manage_students.jsp?status=added");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/manage_students.jsp?status=error");
        }
    }

    private void editStudent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String usn = request.getParameter("usn");
        String name = request.getParameter("name");
        int semester = Integer.parseInt(request.getParameter("semester"));

        try (Connection conn = DatabaseConnection.getConnection()) {
            String sql = "UPDATE students SET name = ?, semester = ? WHERE usn = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, name);
            ps.setInt(2, semester);
            ps.setString(3, usn);
            ps.executeUpdate();
            ps.close();

            response.sendRedirect("admin/manage_students.jsp?status=edited");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/manage_students.jsp?status=error");
        }
    }

    private void deleteStudent(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String usn = request.getParameter("usn");

        try (Connection conn = DatabaseConnection.getConnection()) {
            String sql = "DELETE FROM students WHERE usn = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, usn);
            ps.executeUpdate();
            ps.close();

            response.sendRedirect("admin/manage_students.jsp?status=deleted");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("admin/manage_students.jsp?status=error");
        }
    }
}
