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

    String adminName = (String) session.getAttribute("adminName");
    if (adminName == null) adminName = "Admin";
    
    // Get statistics
    int totalStudents = 0;
    int totalTeachers = 0;
    int totalSubjects = 0;
    int totalClasses = 0;
    double avgAttendance = 0.0;
    Map<String, Integer> subjectStats = new LinkedHashMap<>();
    Map<String, Integer> attendanceStats = new LinkedHashMap<>();
    Map<String, Integer> teacherStats = new LinkedHashMap<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get total students
        PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM students");
        ResultSet rs = stmt.executeQuery();
        if (rs.next()) totalStudents = rs.getInt("count");
        
        // Get total teachers
        stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM teachers");
        rs = stmt.executeQuery();
        if (rs.next()) totalTeachers = rs.getInt("count");
        
        // Get total subjects
        stmt = conn.prepareStatement("SELECT COUNT(*) as count FROM subjects");
        rs = stmt.executeQuery();
        if (rs.next()) totalSubjects = rs.getInt("count");
        
        // Get total classes
        stmt = conn.prepareStatement("SELECT COUNT(DISTINCT date) as count FROM attendance");
        rs = stmt.executeQuery();
        if (rs.next()) totalClasses = rs.getInt("count");
        
        // Get average attendance
        stmt = conn.prepareStatement(
            "SELECT AVG(CASE WHEN status = 1 THEN 1 ELSE 0 END) * 100 as avg_attendance FROM attendance"
        );
        rs = stmt.executeQuery();
        if (rs.next()) avgAttendance = rs.getDouble("avg_attendance");
        
        // Get subject-wise statistics
        stmt = conn.prepareStatement(
            "SELECT s.name, COUNT(a.id) as class_count FROM subjects s " +
            "LEFT JOIN attendance a ON s.id = a.subject_id GROUP BY s.name"
        );
        rs = stmt.executeQuery();
        while (rs.next()) subjectStats.put(rs.getString("name"), rs.getInt("class_count"));
        
        // Get attendance statistics by date (last 7 days)
        stmt = conn.prepareStatement(
            "SELECT DATE(date) as class_date, COUNT(id) as class_count FROM attendance " +
            "GROUP BY DATE(date) ORDER BY class_date DESC LIMIT 7"
        );
        rs = stmt.executeQuery();
        while (rs.next()) attendanceStats.put(rs.getString("class_date"), rs.getInt("class_count"));
        
        // Get teacher-wise statistics
        stmt = conn.prepareStatement(
            "SELECT t.name, COUNT(a.id) as class_count FROM teachers t " +
            "LEFT JOIN attendance a ON t.id = a.teacher_id GROUP BY t.name"
        );
        rs = stmt.executeQuery();
        while (rs.next()) teacherStats.put(rs.getString("name"), rs.getInt("class_count"));
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
            <div class="nav-title">Admin Dashboard</div>
            <div class="nav-links">
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger"><i>🚪</i> Logout</a>
            </div>
        </div>

        <div class="stats-grid">
            <div class="card stat-card animate-fade-in">
                <div class="stat-icon">👨‍🎓</div>
                <div class="stat-value"><%= totalStudents %></div>
                <div class="stat-label">Total Students</div>
            </div>
            <div class="card stat-card animate-fade-in">
                <div class="stat-icon">👨‍🏫</div>
                <div class="stat-value"><%= totalTeachers %></div>
                <div class="stat-label">Total Teachers</div>
            </div>
            <div class="card stat-card animate-fade-in">
                <div class="stat-icon">📚</div>
                <div class="stat-value"><%= totalSubjects %></div>
                <div class="stat-label">Total Subjects</div>
            </div>
            <div class="card stat-card animate-fade-in">
                <div class="stat-icon">📊</div>
                <div class="stat-value"><%= String.format("%.1f", avgAttendance) %>%</div>
                <div class="stat-label">Avg. Attendance</div>
            </div>
        </div>

        <div class="actions-grid">
            <div class="card action-card animate-fade-in">
                <h3>Student Management</h3>
                <div class="action-buttons">
                    <a href="manage_students.jsp" class="btn btn-primary">
                        <i>👨‍🎓</i> Manage Students
                    </a>
                </div>
            </div>

            <div class="card action-card animate-fade-in">
                <h3>Teacher Management</h3>
                <div class="action-buttons">
                    <a href="manage_teachers.jsp" class="btn btn-primary">
                        <i>👨‍🏫</i> Manage Teachers
                    </a>
                </div>
            </div>

            <div class="card action-card animate-fade-in">
                <h3>Attendance & Reports</h3>
                <div class="action-buttons">
                    <a href="view_attendance.jsp" class="btn btn-primary">
                        <i>📈</i> View Attendance
                    </a>
                    <a href="generate_reports.jsp" class="btn btn-success">
                        <i>📊</i> Generate Reports
                    </a>
                </div>
            </div>
        </div>

        <div class="charts-grid">
            <div class="card chart-card animate-fade-in">
                <h3>Classes by Subject</h3>
                <div class="chart-container">
                    <canvas id="subjectChart"></canvas>
                </div>
            </div>

            <div class="card chart-card animate-fade-in">
                <h3>Classes by Teacher</h3>
                <div class="chart-container">
                    <canvas id="teacherChart"></canvas>
                </div>
            </div>

            <div class="card chart-card animate-fade-in">
                <h3>Classes Last 7 Days</h3>
                <div class="chart-container">
                    <canvas id="attendanceChart"></canvas>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Subject Chart
        const subjectCtx = document.getElementById('subjectChart').getContext('2d');
        new Chart(subjectCtx, {
            type: 'bar',
            data: {
                labels: [
                    <%
                    StringBuilder labels = new StringBuilder();
                    for (String subject : subjectStats.keySet()) {
                        if (labels.length() > 0) labels.append(",");
                        labels.append("\"").append(subject).append("\"");
                    }
                    out.print(labels.toString());
                    %>
                ],
                datasets: [{
                    label: 'Classes Taken',
                    data: [
                        <%
                        StringBuilder values = new StringBuilder();
                        for (Integer count : subjectStats.values()) {
                            if (values.length() > 0) values.append(",");
                            values.append(count);
                        }
                        out.print(values.toString());
                        %>
                    ],
                    backgroundColor: '#06b6d4',
                    borderColor: '#0891b2',
                    borderWidth: 1
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Number of Classes'
                        }
                    }
                }
            }
        });

        // Teacher Chart
        const teacherCtx = document.getElementById('teacherChart').getContext('2d');
        new Chart(teacherCtx, {
            type: 'doughnut',
            data: {
                labels: [
                    <%
                    StringBuilder teacherLabels = new StringBuilder();
                    for (String teacher : teacherStats.keySet()) {
                        if (teacherLabels.length() > 0) teacherLabels.append(",");
                        teacherLabels.append("\"").append(teacher).append("\"");
                    }
                    out.print(teacherLabels.toString());
                    %>
                ],
                datasets: [{
                    data: [
                        <%
                        StringBuilder teacherValues = new StringBuilder();
                        for (Integer count : teacherStats.values()) {
                            if (teacherValues.length() > 0) teacherValues.append(",");
                            teacherValues.append(count);
                        }
                        out.print(teacherValues.toString());
                        %>
                    ],
                    backgroundColor: [
                        '#06b6d4',
                        '#0891b2',
                        '#0e7490',
                        '#155e75',
                        '#164e63'
                    ]
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false
            }
        });

        // Attendance Chart
        const attendanceCtx = document.getElementById('attendanceChart').getContext('2d');
        new Chart(attendanceCtx, {
            type: 'line',
            data: {
                labels: [
                    <%
                    StringBuilder dateLabels = new StringBuilder();
                    for (String date : attendanceStats.keySet()) {
                        if (dateLabels.length() > 0) dateLabels.append(",");
                        dateLabels.append("\"").append(date).append("\"");
                    }
                    out.print(dateLabels.toString());
                    %>
                ],
                datasets: [{
                    label: 'Classes',
                    data: [
                        <%
                        StringBuilder dateValues = new StringBuilder();
                        for (Integer count : attendanceStats.values()) {
                            if (dateValues.length() > 0) dateValues.append(",");
                            dateValues.append(count);
                        }
                        out.print(dateValues.toString());
                        %>
                    ],
                    borderColor: '#06b6d4',
                    tension: 0.4,
                    fill: false
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        beginAtZero: true,
                        title: {
                            display: true,
                            text: 'Number of Classes'
                        }
                    }
                }
            }
        });
    </script>
</body>
</html>
