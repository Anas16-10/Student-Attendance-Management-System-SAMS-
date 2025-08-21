<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    if (session == null || !"teacher".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/index.jsp?error=Please+login+first");
        return;
    }

    String teacherId = (String) session.getAttribute("teacherId");
    String message = request.getParameter("message");
    String error = request.getParameter("error");
    
    Map<String, Object> teacher = new LinkedHashMap<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        PreparedStatement stmt = conn.prepareStatement(
            "SELECT * FROM teachers WHERE id = ?"
        );
        stmt.setInt(1, Integer.parseInt(teacherId));
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            teacher.put("id", rs.getInt("id"));
            teacher.put("name", rs.getString("name"));
            teacher.put("email", rs.getString("email"));
        }
    } catch (Exception e) {
        e.printStackTrace();
        error = "Error loading teacher details: " + e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Update Profile</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <style>
        .main-content {
            max-width: 600px;
            margin: 0 auto;
        }
        .navbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: var(--primary-light);
            padding: 1rem 2rem;
            border-radius: var(--radius);
            margin-bottom: 2rem;
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .navbar .nav-title {
            font-size: 1.5rem;
            font-weight: 600;
            color: var(--primary-color);
        }
        .navbar .nav-links {
            display: flex;
            gap: 1rem;
        }
        .navbar .btn {
            margin: 0;
        }
        .form-grid {
            display: flex;
            flex-direction: column;
            gap: 1.5rem;
        }
        .form-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }
        .card {
            padding: 2rem 2rem 1.5rem 2rem;
            border-radius: 1.25rem;
            background: #fff;
            box-shadow: 0 4px 24px rgba(0,0,0,0.07);
            margin-top: 1.5rem;
        }
        .btn.w-full {
            width: 100%;
        }
    </style>
</head>
<body>
    <div class="main-content">
        <div class="navbar">
            <div class="nav-title">Update Profile</div>
            <div class="nav-links">
                <a href="dashboard.jsp" class="btn btn-primary"><i>🏠</i> Dashboard</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger"><i>🚪</i> Logout</a>
            </div>
        </div>
        <% if (message != null) { %>
            <div class="alert alert-success animate-fade-in">
                <%= message %>
            </div>
        <% } %>
        <% if (error != null) { %>
            <div class="alert alert-danger animate-fade-in">
                <%= error %>
            </div>
        <% } %>
        <div class="card animate-fade-in">
            <form action="<%= request.getContextPath() %>/UpdateTeacherProfileServlet" method="post" class="form-grid">
                <input type="hidden" name="id" value="<%= teacher.get("id") %>">
                <div class="form-group">
                    <label for="name" class="form-label">Full Name</label>
                    <input type="text" id="name" name="name" class="form-control" value="<%= teacher.get("name") %>" required>
                </div>
                <div class="form-group">
                    <label for="email" class="form-label">Email</label>
                    <input type="email" id="email" name="email" class="form-control" value="<%= teacher.get("email") %>" required>
                </div>
                <div class="form-group">
                    <label for="current_password" class="form-label">Current Password</label>
                    <input type="password" id="current_password" name="current_password" class="form-control" required>
                </div>
                <div class="form-group">
                    <label for="new_password" class="form-label">New Password (leave blank to keep current)</label>
                    <input type="password" id="new_password" name="new_password" class="form-control">
                </div>
                <div class="form-group">
                    <label for="confirm_password" class="form-label">Confirm New Password</label>
                    <input type="password" id="confirm_password" name="confirm_password" class="form-control">
                </div>
                <div class="form-group">
                    <button type="submit" class="btn btn-success w-full"><i>💾</i> Save Changes</button>
                </div>
            </form>
        </div>
    </div>
    <script>
        document.querySelector('form').addEventListener('submit', function(e) {
            const newPassword = document.getElementById('new_password').value;
            const confirmPassword = document.getElementById('confirm_password').value;
            if (newPassword && newPassword !== confirmPassword) {
                e.preventDefault();
                alert('New passwords do not match!');
            }
        });
    </script>
</body>
</html> 