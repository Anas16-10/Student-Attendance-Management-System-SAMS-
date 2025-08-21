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

    String teacherEmail = (String) session.getAttribute("teacherEmail");
    Map<Integer, String> semesterMap = new LinkedHashMap<>();
    Map<Integer, String> subjectMap = new LinkedHashMap<>();

    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get teacher's ID
        PreparedStatement stmt = conn.prepareStatement("SELECT id FROM teachers WHERE email = ?");
        stmt.setString(1, teacherEmail);
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            int teacherId = rs.getInt("id");
            
            // Get semesters and subjects for this teacher
            stmt = conn.prepareStatement(
                "SELECT DISTINCT s.id as semester_id, s.name as semester_name, " +
                "sub.id as subject_id, sub.name as subject_name " +
                "FROM teacher_subject_semester tss " +
                "JOIN semesters s ON tss.semester_id = s.id " +
                "JOIN subjects sub ON tss.subject_id = sub.id " +
                "WHERE tss.teacher_id = ? " +
                "ORDER BY s.name, sub.name"
            );
            stmt.setInt(1, teacherId);
            rs = stmt.executeQuery();
            
            while (rs.next()) {
                semesterMap.put(rs.getInt("semester_id"), rs.getString("semester_name"));
                subjectMap.put(rs.getInt("subject_id"), rs.getString("subject_name"));
            }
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
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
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

        .report-form {
            background: white;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
            margin-bottom: 30px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #374151;
        }

        .form-group select,
        .form-group input {
            width: 100%;
            padding: 10px;
            border: 1px solid #d1d5db;
            border-radius: 6px;
            font-size: 14px;
        }

        .form-group select:focus,
        .form-group input:focus {
            outline: none;
            border-color: #06b6d4;
            box-shadow: 0 0 0 3px rgba(6, 182, 212, 0.1);
        }

        .report-type {
            display: flex;
            gap: 20px;
            margin-bottom: 20px;
        }

        .report-type label {
            display: flex;
            align-items: center;
            gap: 8px;
            cursor: pointer;
        }

        .report-type input[type="radio"] {
            width: auto;
        }

        .submit-btn {
            background: #06b6d4;
            color: white;
            padding: 12px 24px;
            border: none;
            border-radius: 6px;
            font-weight: 600;
            cursor: pointer;
            transition: background-color 0.3s;
        }

        .submit-btn:hover {
            background: #0891b2;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="welcome">Generate Reports</div>
            <div class="nav-buttons">
                <a href="dashboard.jsp" class="nav-btn">← Back to Dashboard</a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="nav-btn logout-btn">🚪 Logout</a>
            </div>
        </div>

        <div class="report-form">
            <form action="<%= request.getContextPath() %>/GenerateReportServlet" method="post">
                <input type="hidden" name="reportFor" value="faculty">
                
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
                    <select name="semesterId" id="semester" required>
                        <option value="">Select Semester</option>
                        <% for (Map.Entry<Integer, String> entry : semesterMap.entrySet()) { %>
                            <option value="<%= entry.getKey() %>"><%= entry.getValue() %></option>
                        <% } %>
                    </select>
                </div>

                <div class="form-group">
                    <label for="subject">Subject</label>
                    <select name="subjectId" id="subject" required>
                        <option value="">Select Subject</option>
                        <% for (Map.Entry<Integer, String> entry : subjectMap.entrySet()) { %>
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