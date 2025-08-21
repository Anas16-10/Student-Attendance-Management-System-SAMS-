package com.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import com.dao.DatabaseConnection;
import java.sql.*;
import java.security.MessageDigest;
import java.nio.charset.StandardCharsets;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/UpdateTeacherProfileServlet")
public class UpdateTeacherProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, java.io.IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || !"teacher".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/index.jsp?error=Please+login+first");
            return;
        }

        String teacherId = request.getParameter("id");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String currentPassword = request.getParameter("current_password");
        String newPassword = request.getParameter("new_password");
        String confirmPassword = request.getParameter("confirm_password");

        try (Connection conn = DatabaseConnection.getConnection()) {
            // First verify current password
            PreparedStatement checkStmt = conn.prepareStatement(
                "SELECT password FROM teachers WHERE id = ?"
            );
            checkStmt.setInt(1, Integer.parseInt(teacherId));
            ResultSet rs = checkStmt.executeQuery();

            if (!rs.next()) {
                response.sendRedirect(request.getContextPath() + "/teacher/update_profile.jsp?error=Teacher+not+found");
                return;
            }

            String storedPassword = rs.getString("password");
            // No hashing, compare plain text
            if (!storedPassword.equals(currentPassword)) {
                response.sendRedirect(request.getContextPath() + "/teacher/update_profile.jsp?error=Current+password+is+incorrect");
                return;
            }

            // Update profile information
            StringBuilder sql = new StringBuilder(
                "UPDATE teachers SET name = ?, email = ?"
            );
            if (newPassword != null && !newPassword.trim().isEmpty()) {
                if (!newPassword.equals(confirmPassword)) {
                    response.sendRedirect(request.getContextPath() + "/teacher/update_profile.jsp?error=New+passwords+do+not+match");
                    return;
                }
                sql.append(", password = ?");
            }
            sql.append(" WHERE id = ?");

            PreparedStatement updateStmt = conn.prepareStatement(sql.toString());
            updateStmt.setString(1, name);
            updateStmt.setString(2, email);
            int paramIndex = 3;
            if (newPassword != null && !newPassword.trim().isEmpty()) {
                updateStmt.setString(paramIndex++, newPassword); // Store plain text
            }
            updateStmt.setInt(paramIndex, Integer.parseInt(teacherId));

            int result = updateStmt.executeUpdate();

            if (result > 0) {
                response.sendRedirect(request.getContextPath() + "/teacher/dashboard.jsp?message=Profile+updated+successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/teacher/update_profile.jsp?error=Failed+to+update+profile");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/teacher/update_profile.jsp?error=Error+updating+profile:+"
                + e.getMessage().replace(" ", "+"));
        }
    }
} 