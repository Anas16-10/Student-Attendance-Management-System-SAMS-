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

    // Get filter parameters
    String subjectId = request.getParameter("subject_id");
    String teacherId = request.getParameter("teacher_id");
    String semester = request.getParameter("semester");
    String date = request.getParameter("date");
    
    // Get dropdown data
    Map<Integer, String> subjects = new LinkedHashMap<>();
    Map<Integer, String> teachers = new LinkedHashMap<>();
    Map<Integer, String> semesters = new LinkedHashMap<>();
    List<Map<String, Object>> attendanceRecords = new ArrayList<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get all subjects
        PreparedStatement stmt = conn.prepareStatement("SELECT id, name FROM subjects ORDER BY name");
        ResultSet rs = stmt.executeQuery();
        while (rs.next()) {
            subjects.put(rs.getInt("id"), rs.getString("name"));
        }
        
        // Get all teachers
        stmt = conn.prepareStatement("SELECT id, name FROM teachers ORDER BY name");
        rs = stmt.executeQuery();
        while (rs.next()) {
            teachers.put(rs.getInt("id"), rs.getString("name"));
        }
        
        // Get all semesters
        stmt = conn.prepareStatement("SELECT id, name FROM semesters ORDER BY id");
        rs = stmt.executeQuery();
        while (rs.next()) {
            semesters.put(rs.getInt("id"), rs.getString("name"));
        }
        request.setAttribute("semesters", semesters);
        
        // Build attendance query
        StringBuilder query = new StringBuilder(
            "SELECT a.id, a.date, s.name as subject_name, t.name as teacher_name, sem.name as semester_name, " +
            "COUNT(a.student_id) as total_students, SUM(CASE WHEN a.status = 1 THEN 1 ELSE 0 END) as present_count " +
            "FROM attendance a " +
            "JOIN subjects s ON a.subject_id = s.id " +
            "JOIN teachers t ON a.teacher_id = t.id " +
            "JOIN semesters sem ON a.semester_id = sem.id "
        );
        
        List<String> conditions = new ArrayList<>();
        List<Object> params = new ArrayList<>();
        
        if (subjectId != null && !subjectId.isEmpty()) {
            conditions.add("a.subject_id = ?");
            params.add(Integer.parseInt(subjectId));
        }
        if (teacherId != null && !teacherId.isEmpty()) {
            conditions.add("a.teacher_id = ?");
            params.add(Integer.parseInt(teacherId));
        }
        if (semester != null && !semester.isEmpty()) {
            conditions.add("a.semester_id = ?");
            params.add(Integer.parseInt(semester));
        }
        if (date != null && !date.isEmpty()) {
            conditions.add("DATE(a.date) = ?");
            params.add(date);
        }
        
        if (!conditions.isEmpty()) {
            query.append("WHERE ").append(String.join(" AND ", conditions));
        }
        
        query.append(" GROUP BY a.id, a.date, s.name, t.name, sem.name ORDER BY a.date DESC");
        
        // Execute query
        stmt = conn.prepareStatement(query.toString());
        for (int i = 0; i < params.size(); i++) {
            stmt.setObject(i + 1, params.get(i));
        }
        
        rs = stmt.executeQuery();
        while (rs.next()) {
            Map<String, Object> record = new LinkedHashMap<>();
            record.put("id", rs.getInt("id"));
            record.put("date", rs.getTimestamp("date"));
            record.put("subject_name", rs.getString("subject_name"));
            record.put("teacher_name", rs.getString("teacher_name"));
            record.put("semester_name", rs.getString("semester_name"));
            record.put("total_students", rs.getInt("total_students"));
            record.put("present_count", rs.getInt("present_count"));
            attendanceRecords.add(record);
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>View Attendance</title>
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
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: var(--spacing);
        }
        .table-responsive {
            overflow-x: auto;
        }
        .btn-sm {
            padding: 0.25rem 0.5rem;
            font-size: 0.875rem;
        }
        .action-buttons {
            display: flex;
            gap: 0.5rem;
        }
        .attendance-bar {
            background: #e2e8f0;
            border-radius: var(--radius);
            height: 1.5rem;
            position: relative;
            overflow: hidden;
        }
        .attendance-fill {
            background: var(--primary-color);
            height: 100%;
            transition: width 0.3s ease;
        }
        .attendance-text {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            color: var(--dark-color);
            font-size: 0.875rem;
            font-weight: 500;
            text-shadow: 0 0 2px white;
        }
    </style>
</head>
<body>
    <div class="main-content">
        <div class="navbar">
            <div class="nav-title">Admin &mdash; View Attendance</div>
            <div class="nav-links">
                <a href="dashboard.jsp" class="btn btn-primary"><i>🏠</i> Dashboard</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger"><i>🚪</i> Logout</a>
            </div>
        </div>
        <div class="card animate-fade-in">
            <h3>Filter Records</h3>
            <form method="get" class="form-grid">
                <div class="form-group">
                    <label for="subject_id" class="form-label">Subject</label>
                    <select id="subject_id" name="subject_id" class="form-control">
                        <option value="">All Subjects</option>
                        <% for (Map.Entry<Integer, String> subject : subjects.entrySet()) { %>
                            <option value="<%= subject.getKey() %>" 
                                    <%= subjectId != null && subjectId.equals(subject.getKey().toString()) ? "selected" : "" %>>
                                <%= subject.getValue() %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label for="teacher_id" class="form-label">Teacher</label>
                    <select id="teacher_id" name="teacher_id" class="form-control">
                        <option value="">All Teachers</option>
                        <% for (Map.Entry<Integer, String> teacher : teachers.entrySet()) { %>
                            <option value="<%= teacher.getKey() %>"
                                    <%= teacherId != null && teacherId.equals(teacher.getKey().toString()) ? "selected" : "" %>>
                                <%= teacher.getValue() %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label for="semester" class="form-label">Semester</label>
                    <select id="semester" name="semester" class="form-control">
                        <option value="">All Semesters</option>
                        <% for (Map.Entry<Integer, String> sem : semesters.entrySet()) { %>
                            <option value="<%= sem.getKey() %>" <%= semester != null && semester.equals(sem.getKey().toString()) ? "selected" : "" %>>
                                <%= sem.getValue() %>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label for="date" class="form-label">Date</label>
                    <input type="date" id="date" name="date" class="form-control" 
                           value="<%= date != null ? date : "" %>">
                </div>
                <div class="form-group">
                    <button type="submit" class="btn btn-primary w-full">
                        <i>🔍</i> Apply Filters
                    </button>
                </div>
            </form>
        </div>
        <div class="card animate-fade-in">
            <h3>Attendance Records</h3>
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Date & Time</th>
                            <th>Subject</th>
                            <th>Teacher</th>
                            <th>Semester</th>
                            <th>Attendance</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (attendanceRecords.isEmpty()) { %>
                            <tr><td colspan="6" class="text-center text-gray">No attendance records found.</td></tr>
                        <% } else { %>
                            <% for (Map<String, Object> record : attendanceRecords) { %>
                                <tr>
                                    <td><%= record.get("date") %></td>
                                    <td><%= record.get("subject_name") %></td>
                                    <td><%= record.get("teacher_name") %></td>
                                    <td><%= record.get("semester_name") %></td>
                                    <td>
                                        <% 
                                            int total = (int)record.get("total_students");
                                            int present = (int)record.get("present_count");
                                            double percentage = total > 0 ? (present * 100.0 / total) : 0;
                                        %>
                                        <div class="attendance-bar">
                                            <div class="attendance-fill" style="width: <%= percentage %>%"></div>
                                            <span class="attendance-text"><%= present %>/<%= total %> (<%= String.format("%.1f", percentage) %>%)</span>
                                        </div>
                                    </td>
                                    <td>
                                        <div class="action-buttons">
                                            <a href="view_attendance_details.jsp?id=<%= record.get("id") %>" class="btn btn-info btn-sm">
                                                <i>👥</i> Details
                                            </a>
                                            <a href="<%= request.getContextPath() %>/GenerateReportServlet?attendance_id=<%= record.get("id") %>" 
                                               class="btn btn-success btn-sm">
                                                <i>📊</i> Report
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html> 