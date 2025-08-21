<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Prevent caching for security
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    // Session and role check
    if (session == null || !"teacher".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/index.jsp?error=Please+login+first");
        return;
    }

    String teacherEmail = (String) session.getAttribute("teacherEmail");
    
    // Get teacher's statistics
    int totalClasses = 0;
    int totalStudents = 0;
    int totalSubjects = 0;
    Map<String, Integer> subjectStats = new LinkedHashMap<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get teacher's ID
        PreparedStatement stmt = conn.prepareStatement("SELECT id FROM teachers WHERE email = ?");
        stmt.setString(1, teacherEmail);
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            int teacherId = rs.getInt("id");
            
            // Get total classes and students
            stmt = conn.prepareStatement(
                "SELECT COUNT(DISTINCT a.id) as total_classes, " +
                "COUNT(DISTINCT a.student_id) as total_students " +
                "FROM attendance a " +
                "JOIN teacher_subject_semester tss ON a.subject_id = tss.subject_id AND a.semester_id = tss.semester_id " +
                "WHERE tss.teacher_id = ?"
            );
            stmt.setInt(1, teacherId);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                totalClasses = rs.getInt("total_classes");
                totalStudents = rs.getInt("total_students");
            }
            
            // Get subject-wise statistics
            stmt = conn.prepareStatement(
                "SELECT s.name, COUNT(DISTINCT a.id) as class_count " +
                "FROM subjects s " +
                "JOIN teacher_subject_semester tss ON s.id = tss.subject_id " +
                "LEFT JOIN attendance a ON s.id = a.subject_id AND tss.semester_id = a.semester_id " +
                "WHERE tss.teacher_id = ? " +
                "GROUP BY s.name"
            );
            stmt.setInt(1, teacherId);
            rs = stmt.executeQuery();
            
            while (rs.next()) {
                subjectStats.put(rs.getString("name"), rs.getInt("class_count"));
            }
            
            totalSubjects = subjectStats.size();
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
    // Build JS arrays for chart
    StringBuilder subjectsArray = new StringBuilder();
    StringBuilder classCountsArray = new StringBuilder();
    int idx = 0, size = subjectStats.size();
    for (Map.Entry<String, Integer> entry : subjectStats.entrySet()) {
        subjectsArray.append("\"").append(entry.getKey()).append("\"");
        classCountsArray.append(entry.getValue());
        if (++idx < size) {
            subjectsArray.append(",");
            classCountsArray.append(",");
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Teacher Dashboard</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
        body {
            font-family: 'Poppins', sans-serif;
            background: #f3f4f6;
            margin: 0;
            padding: 20px;
            color: #1f2937;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .welcome {
            font-size: 24px;
            font-weight: 600;
            color: #111827;
        }

        .nav-buttons {
            display: flex;
            gap: 15px;
        }

        .nav-btn {
            padding: 10px 20px;
            background: #06b6d4;
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            transition: background-color 0.3s;
        }

        .nav-btn:hover {
            background: #0891b2;
        }

        .logout-btn {
            background: #ef4444;
        }

        .logout-btn:hover {
            background: #dc2626;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            text-align: center;
            transition: transform 0.3s;
        }

        .stat-card:hover {
            transform: translateY(-5px);
        }

        .stat-icon {
            font-size: 24px;
            margin-bottom: 10px;
        }

        .stat-value {
            font-size: 28px;
            font-weight: 600;
            color: #06b6d4;
            margin: 10px 0;
        }

        .stat-label {
            color: #6b7280;
            font-size: 14px;
        }

        .actions-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .action-card {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }

        .action-card h3 {
            margin-top: 0;
            color: #111827;
            font-size: 18px;
            margin-bottom: 15px;
        }

        .action-btn {
            display: block;
            width: 100%;
            padding: 12px;
            background: #f0f9ff;
            color: #06b6d4;
            border: 1px solid #e0f2fe;
            border-radius: 8px;
            text-align: center;
            text-decoration: none;
            font-weight: 500;
            margin-bottom: 10px;
            transition: all 0.3s;
        }

        .action-btn:hover {
            background: #e0f2fe;
            transform: translateY(-2px);
        }

        .action-btn i {
            margin-right: 8px;
        }

        .subject-chart {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            margin-bottom: 30px;
        }

        .subject-chart h3 {
            margin-top: 0;
            color: #111827;
            font-size: 18px;
            margin-bottom: 15px;
        }

        .chart-container {
            height: 300px;
            position: relative;
        }
    </style>
</head>
<body>
    <div class="main-content">
        <div class="navbar">
            <div class="nav-title">Welcome, <%= session.getAttribute("name") %></div>
            <div class="nav-links">
                <a href="update_profile.jsp" class="btn btn-primary"><i>👤</i> Update Profile</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger"><i>🚪</i> Logout</a>
            </div>
        </div>
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon">📚</div>
                <div class="stat-value"><%= totalSubjects %></div>
                <div class="stat-label">Total Subjects</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">👨‍🎓</div>
                <div class="stat-value"><%= totalStudents %></div>
                <div class="stat-label">Total Students</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">📅</div>
                <div class="stat-value"><%= totalClasses %></div>
                <div class="stat-label">Classes Taken</div>
            </div>
        </div>

        <div class="subject-chart">
            <h3>Classes by Subject</h3>
            <div class="chart-container">
                <canvas id="subjectChart"></canvas>
            </div>
        </div>

        <div class="actions-grid">
            <div class="action-card">
                <h3>Attendance Management</h3>
                <a href="<%= request.getContextPath() %>/TeacherMarkAttendanceServlet" class="action-btn">
                    <i>📝</i> Mark Attendance
                </a>
                <a href="<%= request.getContextPath() %>/TeacherViewAttendanceServlet" class="action-btn">
                    <i>📊</i> View Attendance
                </a>
                <a href="<%= request.getContextPath() %>/UpdateAttendanceServlet" class="action-btn">
                    <i>✏️</i> Update Attendance
                </a>
            </div>

            <div class="action-card">
                <h3>Reports & Analytics</h3>
                <a href="<%= request.getContextPath() %>/TeacherViewAttendanceServlet?view=summary" class="action-btn">
                    <i>📈</i> Attendance Summary
                </a>
                <a href="<%= request.getContextPath() %>/TeacherViewAttendanceServlet?view=detailed" class="action-btn">
                    <i>📋</i> Detailed Reports
                </a>
                <a href="generate_reports.jsp" class="action-btn">
                    <i>📊</i> Generate Reports
                </a>
            </div>
        </div>
    </div>

    <script>
        const ctx = document.getElementById('subjectChart').getContext('2d');
        const subjects = [<%=subjectsArray.toString()%>];
        const classCounts = [<%=classCountsArray.toString()%>];
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: subjects,
                datasets: [{
                    label: 'Classes Taken',
                    data: classCounts,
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
                },
                plugins: {
                    legend: {
                        display: false
                    }
                }
            }
        });
    </script>
</body>
</html>
