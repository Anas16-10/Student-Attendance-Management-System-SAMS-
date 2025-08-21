<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    if (session == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/index.jsp?error=Please+login+first");
        return;
    }

    String id = request.getParameter("id");
    if (id == null) {
        response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Invalid+subject+ID");
        return;
    }

    Map<String, Object> subject = new LinkedHashMap<>();
    Map<Integer, String> teachers = new LinkedHashMap<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get subject details
        PreparedStatement stmt = conn.prepareStatement(
            "SELECT s.*, t.name as teacher_name " +
            "FROM subjects s " +
            "LEFT JOIN teachers t ON s.teacher_id = t.id " +
            "WHERE s.id = ?"
        );
        stmt.setInt(1, Integer.parseInt(id));
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            subject.put("id", rs.getInt("id"));
            subject.put("name", rs.getString("name"));
            subject.put("code", rs.getString("code"));
            subject.put("semester", rs.getInt("semester"));
            subject.put("teacher_id", rs.getInt("teacher_id"));
            subject.put("teacher_name", rs.getString("teacher_name"));
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=Subject+not+found");
            return;
        }
        
        // Get all teachers for dropdown
        stmt = conn.prepareStatement("SELECT id, name FROM teachers ORDER BY name");
        rs = stmt.executeQuery();
        while (rs.next()) {
            teachers.put(rs.getInt("id"), rs.getString("name"));
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect(request.getContextPath() + "/admin/manage_subjects.jsp?error=" + e.getMessage());
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Edit Subject</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="welcome">
                <h2>Edit Subject</h2>
                <p class="text-muted">Update subject details</p>
            </div>
            <div class="nav-buttons">
                <a href="manage_subjects.jsp" class="btn btn-primary">
                    <i>←</i> Back to Subjects
                </a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger">
                    <i>🚪</i> Logout
                </a>
            </div>
        </div>

        <div class="card animate-fade-in">
            <form action="<%= request.getContextPath() %>/SubjectServlet" method="post" class="form-grid">
                <input type="hidden" name="action" value="edit">
                <input type="hidden" name="id" value="<%= subject.get("id") %>">
                
                <div class="form-group">
                    <label for="name" class="form-label">Subject Name</label>
                    <input type="text" id="name" name="name" class="form-control" 
                           value="<%= subject.get("name") %>" required>
                </div>
                
                <div class="form-group">
                    <label for="code" class="form-label">Subject Code</label>
                    <input type="text" id="code" name="code" class="form-control" 
                           value="<%= subject.get("code") %>" required>
                </div>
                
                <div class="form-group">
                    <label for="semester" class="form-label">Semester</label>
                    <select id="semester" name="semester" class="form-control" required>
                        <% for (int i = 1; i <= 8; i++) { %>
                            <option value="<%= i %>" <%= i == (int)subject.get("semester") ? "selected" : "" %>>
                                Semester <%= i %>
                            </option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="teacher_id" class="form-label">Assigned Teacher</label>
                    <select id="teacher_id" name="teacher_id" class="form-control" required>
                        <option value="">Select Teacher</option>
                        <% for (Map.Entry<Integer, String> teacher : teachers.entrySet()) { %>
                            <option value="<%= teacher.getKey() %>" 
                                    <%= teacher.getKey() == (int)subject.get("teacher_id") ? "selected" : "" %>>
                                <%= teacher.getValue() %>
                            </option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <button type="submit" class="btn btn-success w-full">
                        <i>💾</i> Save Changes
                    </button>
                </div>
            </form>
        </div>
    </div>

    <style>
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: var(--spacing);
        }
    </style>
</body>
</html> 