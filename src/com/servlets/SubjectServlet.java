package com.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.dao.DatabaseConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

@WebServlet("/SubjectServlet")
public class SubjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addSubject(request, response);
        } else if ("edit".equals(action)) {
            editSubject(request, response);
        } else if ("delete".equals(action)) {
            deleteSubject(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Invalid+action");
        }
    }

    private void addSubject(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String name = request.getParameter("name");
        String code = request.getParameter("code");
        int semester = Integer.parseInt(request.getParameter("semester"));
        int teacherId = Integer.parseInt(request.getParameter("teacher_id"));
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "INSERT INTO subjects (name, code, semester, teacher_id) VALUES (?, ?, ?, ?)"
            );
            stmt.setString(1, name);
            stmt.setString(2, code);
            stmt.setInt(3, semester);
            stmt.setInt(4, teacherId);
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?message=Subject+added+successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Failed+to+add+subject");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=" + e.getMessage());
        }
    }

    private void editSubject(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int id = Integer.parseInt(request.getParameter("id"));
        String name = request.getParameter("name");
        String code = request.getParameter("code");
        int semester = Integer.parseInt(request.getParameter("semester"));
        int teacherId = Integer.parseInt(request.getParameter("teacher_id"));
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "UPDATE subjects SET name = ?, code = ?, semester = ?, teacher_id = ? WHERE id = ?"
            );
            stmt.setString(1, name);
            stmt.setString(2, code);
            stmt.setInt(3, semester);
            stmt.setInt(4, teacherId);
            stmt.setInt(5, id);
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?message=Subject+updated+successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Failed+to+update+subject");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=" + e.getMessage());
        }
    }

    private void deleteSubject(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        int id = Integer.parseInt(request.getParameter("id"));
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            // First check if subject is being used in attendance records
            PreparedStatement checkStmt = conn.prepareStatement(
                "SELECT COUNT(*) FROM attendance WHERE subject_id = ?"
            );
            checkStmt.setInt(1, id);
            
            if (checkStmt.executeQuery().next() && checkStmt.getResultSet().getInt(1) > 0) {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Cannot+delete+subject+with+existing+attendance+records");
                return;
            }
            
            // If no attendance records, proceed with deletion
            PreparedStatement stmt = conn.prepareStatement("DELETE FROM subjects WHERE id = ?");
            stmt.setInt(1, id);
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?message=Subject+deleted+successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Failed+to+delete+subject");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=" + e.getMessage());
        }
    }
} 