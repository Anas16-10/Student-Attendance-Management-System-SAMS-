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

    Map<Integer, String> semesterMap = new LinkedHashMap<>();
    Map<Integer, String> subjectMap = new LinkedHashMap<>();
    Map<Integer, String> teacherMap = new LinkedHashMap<>();

    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get all semesters
        PreparedStatement stmt = conn.prepareStatement("SELECT id, name FROM semesters ORDER BY name");
        ResultSet rs = stmt.executeQuery();
        while (rs.next()) {
            semesterMap.put(rs.getInt("id"), rs.getString("name"));
        }

        // Get all subjects
        stmt = conn.prepareStatement("SELECT id, name FROM subjects ORDER BY name");
        rs = stmt.executeQuery();
        while (rs.next()) {
            subjectMap.put(rs.getInt("id"), rs.getString("name"));
        }

        // Get all teachers
        stmt = conn.prepareStatement("SELECT id, name FROM teachers ORDER BY name");
        rs = stmt.executeQuery();
        while (rs.next()) {
            teacherMap.put(rs.getInt("id"), rs.getString("name"));
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Generate Reports</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
    <style>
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
        .main-content {
            max-width: 1100px;
            margin: 0 auto;
        }
    </style>
</head>
<body>
    <div class="main-content">
        <div class="navbar">
            <div class="nav-title">Generate Reports</div>
            <div class="nav-links">
                <a href="dashboard.jsp" class="btn btn-primary"><i>🏠</i> Dashboard</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger"><i>🚪</i> Logout</a>
            </div>
        </div>

        <div class="report-form">
            <form action="<%= request.getContextPath() %>/GenerateReportServlet" method="post">
                <input type="hidden" name="reportFor" value="admin">
                
                <div class="report-type">
                    <label>
                        <input type="radio" name="reportType" value="pdf" checked>
                        PDF Report
                    </label>
                    <label>
                        <input type="radio" name="reportType" value="csv">
                        CSV Report
                    </label>
                </div>

                <div class="form-group">
                    <label for="semester">Semester</label>
                    <select name="semesterId" id="semester">
                        <option value="">All Semesters</option>
                        <% for (Map.Entry<Integer, String> entry : semesterMap.entrySet()) { %>
                            <option value="<%= entry.getKey() %>"><%= entry.getValue() %></option>
                        <% } %>
                    </select>
                </div>

                <div class="form-group">
                    <label for="subject">Subject</label>
                    <select name="subjectId" id="subject">
                        <option value="">All Subjects</option>
                        <% for (Map.Entry<Integer, String> entry : subjectMap.entrySet()) { %>
                            <option value="<%= entry.getKey() %>"><%= entry.getValue() %></option>
                        <% } %>
                    </select>
                </div>

                <div class="form-group">
                    <label for="teacher">Teacher</label>
                    <select name="teacherId" id="teacher">
                        <option value="">All Teachers</option>
                        <% for (Map.Entry<Integer, String> entry : teacherMap.entrySet()) { %>
                            <option value="<%= entry.getKey() %>"><%= entry.getValue() %></option>
                        <% } %>
                    </select>
                </div>

                <div class="form-group">
                    <label for="fromDate">From Date</label>
                    <input type="date" name="fromDate" id="fromDate">
                </div>

                <div class="form-group">
                    <label for="toDate">To Date</label>
                    <input type="date" name="toDate" id="toDate">
                </div>

                <button type="submit" class="submit-btn">Generate Report</button>
            </form>
        </div>
    </div>
</body>
</html>
