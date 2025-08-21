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

    String message = request.getParameter("message");
    String error = request.getParameter("error");
    
    List<Map<String, Object>> subjects = new ArrayList<>();
    Map<Integer, String> teachers = new LinkedHashMap<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get all subjects with teacher names
        PreparedStatement stmt = conn.prepareStatement(
            "SELECT s.*, t.name as teacher_name " +
            "FROM subjects s " +
            "LEFT JOIN teachers t ON s.teacher_id = t.id " +
            "ORDER BY s.name"
        );
        ResultSet rs = stmt.executeQuery();
        while (rs.next()) {
            Map<String, Object> subject = new LinkedHashMap<>();
            subject.put("id", rs.getInt("id"));
            subject.put("name", rs.getString("name"));
            subject.put("code", rs.getString("code"));
            subject.put("semester", rs.getInt("semester"));
            subject.put("teacher_id", rs.getInt("teacher_id"));
            subject.put("teacher_name", rs.getString("teacher_name"));
            subjects.add(subject);
        }
        
        // Get all teachers for dropdown
        stmt = conn.prepareStatement("SELECT id, name FROM teachers ORDER BY name");
        rs = stmt.executeQuery();
        while (rs.next()) {
            teachers.put(rs.getInt("id"), rs.getString("name"));
        }
    } catch (Exception e) {
        e.printStackTrace();
        error = "Error loading subjects: " + e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manage Subjects</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
    <div class="main-content">
        <div class="navbar">
            <div class="nav-title">Manage Subjects</div>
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
            <h3 class="text-center">Add New Subject</h3>
            <form action="<%= request.getContextPath() %>/AddSubjectServlet" method="post" class="form-grid">
                <div class="form-group">
                    <label for="name" class="form-label">Subject Name</label>
                    <input type="text" id="name" name="name" class="form-control" required>
                </div>
                
                <div class="form-group">
                    <label for="code" class="form-label">Subject Code</label>
                    <input type="text" id="code" name="code" class="form-control" required>
                </div>
                
                <div class="form-group">
                    <label for="semester" class="form-label">Semester</label>
                    <select id="semester" name="semester" class="form-control" required>
                        <% for (int i = 1; i <= 8; i++) { %>
                            <option value="<%= i %>">Semester <%= i %></option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="teacher_id" class="form-label">Assigned Teacher</label>
                    <select id="teacher_id" name="teacher_id" class="form-control" required>
                        <option value="">Select Teacher</option>
                        <% for (Map.Entry<Integer, String> teacher : teachers.entrySet()) { %>
                            <option value="<%= teacher.getKey() %>"><%= teacher.getValue() %></option>
                        <% } %>
                    </select>
                </div>
                
                <div class="form-group">
                    <button type="submit" class="btn btn-success w-full">
                        <i>➕</i> Add Subject
                    </button>
                </div>
            </form>
        </div>

        <div class="card animate-fade-in">
            <h3 class="text-center">Subject List</h3>
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Code</th>
                            <th>Name</th>
                            <th>Semester</th>
                            <th>Teacher</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, Object> subject : subjects) { %>
                            <tr>
                                <td><%= subject.get("code") %></td>
                                <td><%= subject.get("name") %></td>
                                <td>Semester <%= subject.get("semester") %></td>
                                <td><%= subject.get("teacher_name") != null ? subject.get("teacher_name") : "Not Assigned" %></td>
                                <td>
                                    <div class="action-buttons">
                                        <a href="edit_subject.jsp?id=<%= subject.get("id") %>" class="btn btn-info btn-sm">
                                            <i>✏️</i> Edit
                                        </a>
                                        <form action="<%= request.getContextPath() %>/DeleteSubjectServlet" method="post" class="inline-form">
                                            <input type="hidden" name="id" value="<%= subject.get("id") %>">
                                            <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Are you sure you want to delete this subject?')">
                                                <i>🗑️</i> Delete
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html> 