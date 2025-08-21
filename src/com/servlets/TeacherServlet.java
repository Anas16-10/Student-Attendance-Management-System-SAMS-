package com.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import com.dao.DatabaseConnection;

@WebServlet("/TeacherServlet")
public class TeacherServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String teacherEmail = request.getParameter("teacherEmail");
        String subject = request.getParameter("subject");

        try {
            Connection conn = DatabaseConnection.getConnection();
            PreparedStatement stmt = conn.prepareStatement("UPDATE teachers SET subject=? WHERE email=?");
            stmt.setString(1, subject);
            stmt.setString(2, teacherEmail);
            stmt.executeUpdate();

            response.sendRedirect("teacher/dashboard.jsp");
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
