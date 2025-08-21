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

    String attendanceId = request.getParameter("id");
    if (attendanceId == null || attendanceId.isEmpty()) {
        response.sendRedirect("view_attendance.jsp?error=Invalid+attendance+ID");
        return;
    }

    Map<String, Object> attendanceInfo = new LinkedHashMap<>();
    List<Map<String, Object>> studentRecords = new ArrayList<>();
    
    try (Connection conn = DatabaseConnection.getConnection()) {
        // Get attendance session info
        PreparedStatement stmt = conn.prepareStatement(
            "SELECT a.id, a.date, s.name as subject_name, s.code as subject_code, " +
            "t.name as teacher_name, sem.name as semester_name " +
            "FROM attendance a " +
            "JOIN subjects s ON a.subject_id = s.id " +
            "JOIN teachers t ON a.teacher_id = t.id " +
            "JOIN semesters sem ON s.semester = sem.id " +
            "WHERE a.id = ?"
        );
        stmt.setInt(1, Integer.parseInt(attendanceId));
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            attendanceInfo.put("id", rs.getInt("id"));
            attendanceInfo.put("date", rs.getTimestamp("date"));
            attendanceInfo.put("subject_name", rs.getString("subject_name"));
            attendanceInfo.put("subject_code", rs.getString("subject_code"));
            attendanceInfo.put("teacher_name", rs.getString("teacher_name"));
            attendanceInfo.put("semester_name", rs.getString("semester_name"));
        } else {
            response.sendRedirect("view_attendance.jsp?error=Attendance+record+not+found");
            return;
        }
        
        // Get student attendance records
        stmt = conn.prepareStatement(
            "SELECT ar.id, s.id as student_id, s.name as student_name, " +
            "s.roll_number, ar.status, ar.remarks " +
            "FROM attendance_records ar " +
            "JOIN students s ON ar.student_id = s.id " +
            "WHERE ar.attendance_id = ? " +
            "ORDER BY s.roll_number"
        );
        stmt.setInt(1, Integer.parseInt(attendanceId));
        rs = stmt.executeQuery();
        
        while (rs.next()) {
            Map<String, Object> record = new LinkedHashMap<>();
            record.put("id", rs.getInt("id"));
            record.put("student_id", rs.getInt("student_id"));
            record.put("student_name", rs.getString("student_name"));
            record.put("roll_number", rs.getString("roll_number"));
            record.put("status", rs.getString("status"));
            record.put("remarks", rs.getString("remarks"));
            studentRecords.add(record);
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Attendance Details</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600&display=swap" rel="stylesheet">
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="welcome">
                <h2>Attendance Details</h2>
                <p class="text-muted">View detailed attendance records</p>
            </div>
            <div class="nav-buttons">
                <a href="view_attendance.jsp" class="btn btn-primary">
                    <i>←</i> Back to Attendance
                </a>
                <a href="dashboard.jsp" class="btn btn-info">
                    <i>🏠</i> Dashboard
                </a>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-danger">
                    <i>🚪</i> Logout
                </a>
            </div>
        </div>

        <div class="card animate-fade-in">
            <h3>Session Information</h3>
            <div class="info-grid">
                <div class="info-item">
                    <label>Subject</label>
                    <span><%= attendanceInfo.get("subject_name") %> (<%= attendanceInfo.get("subject_code") %>)</span>
                </div>
                <div class="info-item">
                    <label>Teacher</label>
                    <span><%= attendanceInfo.get("teacher_name") %></span>
                </div>
                <div class="info-item">
                    <label>Semester</label>
                    <span><%= attendanceInfo.get("semester_name") %></span>
                </div>
                <div class="info-item">
                    <label>Date & Time</label>
                    <span><%= attendanceInfo.get("date") %></span>
                </div>
            </div>
        </div>

        <div class="card animate-fade-in">
            <h3>Student Attendance Records</h3>
            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Roll Number</th>
                            <th>Student Name</th>
                            <th>Status</th>
                            <th>Remarks</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Map<String, Object> record : studentRecords) { %>
                            <tr>
                                <td><%= record.get("roll_number") %></td>
                                <td><%= record.get("student_name") %></td>
                                <td>
                                    <span class="status-badge <%= record.get("status") %>">
                                        <%= record.get("status") %>
                                    </span>
                                </td>
                                <td><%= record.get("remarks") != null ? record.get("remarks") : "-" %></td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <style>
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: var(--spacing);
            margin-top: var(--spacing);
        }
        
        .info-item {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }
        
        .info-item label {
            color: var(--text-muted);
            font-size: 0.875rem;
        }
        
        .info-item span {
            font-weight: 500;
        }
        
        .status-badge {
            display: inline-block;
            padding: 0.25rem 0.75rem;
            border-radius: var(--radius);
            font-size: 0.875rem;
            font-weight: 500;
            text-transform: capitalize;
        }
        
        .status-badge.present {
            background: var(--success-color);
            color: white;
        }
        
        .status-badge.absent {
            background: var(--danger-color);
            color: white;
        }
        
        .status-badge.late {
            background: var(--warning-color);
            color: var(--dark-color);
        }
        
        .table-responsive {
            overflow-x: auto;
            margin-top: var(--spacing);
        }
    </style>
</body>
</html> 