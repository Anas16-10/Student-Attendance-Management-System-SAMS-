<%@ page import="java.sql.*, java.util.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%
    response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
    response.setHeader("Pragma", "no-cache");
    response.setDateHeader("Expires", 0);

    if (session == null || !"student".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/index.jsp?error=Please+login+first");
        return;
    }

    String studentUSN = (String) session.getAttribute("studentUSN");
    Map<String, Double> subjectAttendance = new LinkedHashMap<>();
    Map<String, Integer> subjectTotal = new LinkedHashMap<>();
    Map<String, Integer> subjectPresent = new LinkedHashMap<>();

    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get student's semester
        PreparedStatement stmt = conn.prepareStatement("SELECT semester FROM students WHERE usn = ?");
        stmt.setString(1, studentUSN);
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            int semesterId = rs.getInt("semester");
            
            // Get all subjects for the semester
            stmt = conn.prepareStatement(
                "SELECT s.id, s.name, " +
                "COUNT(a.id) as total, " +
                "SUM(CASE WHEN a.status = 1 THEN 1 ELSE 0 END) as present " +
                "FROM subjects s " +
                "LEFT JOIN attendance a ON s.id = a.subject_id " +
                "WHERE a.student_id = (SELECT id FROM students WHERE usn = ?) " +
                "AND a.semester_id = ? " +
                "GROUP BY s.id, s.name"
            );
            stmt.setString(1, studentUSN);
            stmt.setInt(2, semesterId);
            rs = stmt.executeQuery();

            while (rs.next()) {
                String subjectName = rs.getString("name");
                int total = rs.getInt("total");
                int present = rs.getInt("present");
                double percentage = total > 0 ? ((double) present / total) * 100 : 0.0;
                
                subjectAttendance.put(subjectName, percentage);
                subjectTotal.put(subjectName, total);
                subjectPresent.put(subjectName, present);
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Dashboard</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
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

        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .card {
            background: white;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
        }

        .attendance-chart {
            height: 300px;
            margin-top: 20px;
        }

        .subject-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .subject-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px;
            border-bottom: 1px solid #e5e7eb;
        }

        .subject-item:last-child {
            border-bottom: none;
        }

        .subject-name {
            font-weight: 600;
        }

        .attendance-bar {
            flex: 1;
            height: 8px;
            background: #e5e7eb;
            border-radius: 4px;
            margin: 0 15px;
            overflow: hidden;
        }

        .attendance-fill {
            height: 100%;
            background: #06b6d4;
            border-radius: 4px;
        }

        .attendance-percentage {
            font-weight: 600;
            min-width: 60px;
            text-align: right;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }

        .stat-card {
            background: #f0f9ff;
            padding: 15px;
            border-radius: 8px;
            text-align: center;
        }

        .stat-value {
            font-size: 24px;
            font-weight: 600;
            color: #06b6d4;
            margin: 10px 0;
        }

        .stat-label {
            color: #6b7280;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="welcome">Welcome, <%= studentUSN %></div>
            <div class="nav-buttons">
                <a href="<%= request.getContextPath() %>/ViewAttendanceServlet" class="nav-btn">📊 View Detailed Attendance</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="nav-btn logout-btn">🚪 Logout</a>
            </div>
        </div>

        <div class="dashboard-grid">
            <div class="card">
                <h3>Attendance Overview</h3>
                <div class="attendance-chart">
                    <canvas id="attendanceChart"></canvas>
                </div>
            </div>

            <div class="card">
                <h3>Subject-wise Attendance</h3>
                <ul class="subject-list">
                    <% for (Map.Entry<String, Double> entry : subjectAttendance.entrySet()) { 
                        String subject = entry.getKey();
                        double percentage = entry.getValue();
                        int present = subjectPresent.get(subject);
                        int total = subjectTotal.get(subject);
                    %>
                        <li class="subject-item">
                            <span class="subject-name"><%= subject %></span>
                            <div class="attendance-bar">
                                <div class="attendance-fill" style="width: <%= percentage %>%;"></div>
                            </div>
                            <span class="attendance-percentage"><%= String.format("%.1f", percentage) %>%</span>
                        </li>
                    <% } %>
                </ul>
            </div>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-label">Total Classes</div>
                <div class="stat-value"><%= subjectTotal.values().stream().mapToInt(Integer::intValue).sum() %></div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Classes Attended</div>
                <div class="stat-value"><%= subjectPresent.values().stream().mapToInt(Integer::intValue).sum() %></div>
            </div>
            <div class="stat-card">
                <div class="stat-label">Overall Attendance</div>
                <div class="stat-value">
                    <%= String.format("%.1f", 
                        subjectTotal.values().stream().mapToInt(Integer::intValue).sum() > 0 ?
                        ((double) subjectPresent.values().stream().mapToInt(Integer::intValue).sum() / 
                         subjectTotal.values().stream().mapToInt(Integer::intValue).sum()) * 100 : 0) %>%
                </div>
            </div>
        </div>
    </div>

    <script>
        const ctx = document.getElementById('attendanceChart').getContext('2d');
        const subjects = [
            <% for (String subject : subjectAttendance.keySet()) { %>
                "<%= subject %>",
            <% } %>
        ];
        const percentages = [
            <% for (Double percentage : subjectAttendance.values()) { %>
                <%= percentage %>,
            <% } %>
        ];
        
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: subjects,
                datasets: [{
                    label: 'Attendance Percentage',
                    data: percentages,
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
                        max: 100,
                        title: {
                            display: true,
                            text: 'Percentage'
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
