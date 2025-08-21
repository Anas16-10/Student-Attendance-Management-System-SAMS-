package com.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.dao.DatabaseConnection;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String role = request.getParameter("role");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        System.out.println("Login attempt -> Role: " + role + ", Username: " + username);

        try (Connection conn = DatabaseConnection.getConnection()) {

            PreparedStatement stmt = null;
            ResultSet rs = null;
            HttpSession session = request.getSession();

            if ("admin".equalsIgnoreCase(role)) {
                stmt = conn.prepareStatement("SELECT * FROM admins WHERE email=? AND password=?");
                stmt.setString(1, username);
                stmt.setString(2, password);

            } else if ("teacher".equalsIgnoreCase(role)) {
                stmt = conn.prepareStatement("SELECT * FROM teachers WHERE email=? AND password=?");
                stmt.setString(1, username);
                stmt.setString(2, password);

            } else if ("student".equalsIgnoreCase(role)) {
                stmt = conn.prepareStatement("SELECT * FROM students WHERE name=? AND usn=?");
                stmt.setString(1, username);
                stmt.setString(2, password); // here password = USN

            } else {
                response.sendRedirect("index.jsp?error=Invalid+role+selected");
                return;
            }

            rs = stmt.executeQuery();
            if (rs.next()) {
                session.setAttribute("role", role);
                session.setAttribute("username", username);

                switch (role.toLowerCase()) {
                    case "admin":
                        response.sendRedirect("admin/dashboard.jsp");
                        break;

                    case "teacher":
                        String teacherEmail = rs.getString("email");
                        String teacherName = rs.getString("name");
                        int teacherId = rs.getInt("id");
                        session.setAttribute("teacherEmail", teacherEmail);
                        session.setAttribute("name", teacherName);
                        session.setAttribute("teacherId", String.valueOf(teacherId));
                        response.sendRedirect("teacher/dashboard.jsp");
                        break;

                    case "student":
                        String usn = rs.getString("usn");
                        session.setAttribute("studentUSN", usn);
                        response.sendRedirect("student/dashboard.jsp");
                        break;
                }

            } else {
                System.out.println("Login failed: Invalid credentials");
                response.sendRedirect("index.jsp?error=Invalid+credentials");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("index.jsp?error=Something+went+wrong");
        }
    }
}
