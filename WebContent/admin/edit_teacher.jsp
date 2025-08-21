<%@ page import="java.sql.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Teacher Details</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        body {
            background: linear-gradient(135deg, #f8fafc 0%, #f3f4f6 100%);
        }
        .back-btn {
            background: #f43f5e;
            color: #fff;
            border-radius: 999px;
            padding: 0.8rem 2rem;
            font-size: 1.1rem;
            font-weight: 600;
            border: none;
            margin-bottom: 2rem;
            display: inline-block;
            box-shadow: 0 2px 8px rgba(244,63,94,0.08);
        }
        .back-btn:hover {
            background: #e11d48;
        }
        .card {
            border-radius: 2rem;
            box-shadow: 0 8px 32px rgba(0,0,0,0.10);
            background: #fff;
            padding: 0;
            margin: 0 auto 2.5rem auto;
            max-width: 700px;
        }
        .teacher-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 1.2rem 2rem;
        }
        .teacher-row:not(:first-child) {
            border-top: 1px solid #e5e7eb;
        }
        .teacher-name {
            font-weight: 600;
            font-size: 1.1rem;
            color: #16c0e0;
        }
        .teacher-email {
            color: #64748b;
            font-size: 0.98rem;
        }
        .edit-btn {
            background: #16c0e0;
            color: #fff;
            border: none;
            border-radius: 999px;
            padding: 0.7rem 2rem;
            font-size: 1.05rem;
            font-weight: 600;
            min-width: 80px;
            cursor: pointer;
            transition: background 0.2s;
        }
        .edit-btn:hover {
            background: #0ea5e9;
        }
        .main-content h2 {
            font-size:2.5rem;
            font-weight:700;
            margin-bottom:1.5rem;
        }
    </style>
</head>
<body>
    <div class="main-content">
        <a href="<%= request.getContextPath() %>/admin/manage_teachers.jsp" class="back-btn">← Back to Manage Teachers</a>
        <h2 class="text-center">Edit Teacher Details</h2>
        <div class="card">
            <div style="display: flex; flex-direction: column; gap: 0;">
                <%
                    Connection conn = DatabaseConnection.getConnection();
                    PreparedStatement ps = conn.prepareStatement("SELECT id, name, email FROM teachers");
                    ResultSet rs = ps.executeQuery();
                    boolean first = true;
                    while (rs.next()) {
                        int teacherId = rs.getInt("id");
                        String name = rs.getString("name");
                        String email = rs.getString("email");
                %>
                    <div class="teacher-row">
                        <div>
                            <div class="teacher-name"><%= name %></div>
                            <div class="teacher-email"><%= email %></div>
                        </div>
                        <form action="edit_teacher_form.jsp" method="get" style="margin: 0;">
                            <input type="hidden" name="id" value="<%= teacherId %>">
                            <button type="submit" class="edit-btn">Edit</button>
                        </form>
                    </div>
                <%
                    }
                    rs.close();
                    ps.close();
                    conn.close();
                %>
            </div>
        </div>
    </div>
</body>
</html>
