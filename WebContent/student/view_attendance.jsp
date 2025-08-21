<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.servlets.ViewAttendanceServlet.AttendanceRecord" %>
<!DOCTYPE html>
<html>
<head>
    <title>My Attendance</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
    <div class="container">
        <h2 class="text-center">My Attendance</h2>

        <form method="get" action="ViewAttendanceServlet" class="form-grid">
            <div class="form-group">
                <label for="subjectId" class="form-label">Select Subject:</label>
                <select name="subjectId" id="subjectId" class="form-control" required>
                    <option value="">-- Select --</option>
                    <%
                        Map<Integer, String> subjectMap = (Map<Integer, String>) request.getAttribute("subjectMap");
                        String selectedSubject = request.getParameter("subjectId");

                        if (subjectMap != null) {
                            for (Map.Entry<Integer, String> entry : subjectMap.entrySet()) {
                                int id = entry.getKey();
                                String name = entry.getValue();
                                boolean isSelected = String.valueOf(id).equals(selectedSubject);
                    %>
                            <option value="<%= id %>" <%= isSelected ? "selected" : "" %>><%= name %></option>
                    <%
                            }
                        }
                    %>
                </select>
            </div>
            <div class="form-group">
                <button type="submit" class="btn btn-primary w-full">View</button>
            </div>
        </form>

        <%
            List<AttendanceRecord> records = (List<AttendanceRecord>) request.getAttribute("attendanceRecords");
            String percentage = (String) request.getAttribute("attendancePercentage");
            String subjectName = (String) request.getAttribute("selectedSubject");
            String error = (String) request.getAttribute("error");

            if (records != null && !records.isEmpty()) {
        %>
            <h3 class="text-center"><%= subjectName %></h3>
            <div class="table-responsive">
                <table class="table">
                    <tr>
                        <th>Date</th>
                        <th>Status</th>
                    </tr>
                    <%
                        for (AttendanceRecord record : records) {
                    %>
                    <tr>
                        <td><%= record.date %></td>
                        <td class="<%= record.status.equalsIgnoreCase("Present") ? "text-success" : "text-danger" %>">
                            <%= record.status %>
                        </td>
                    </tr>
                    <%
                        }
                    %>
                </table>
            </div>
            <div class="text-center mt-4">
                Attendance Percentage: <strong><%= percentage %> %</strong>
            </div>
        <%
            } else if (error != null) {
        %>
            <div class="alert alert-danger"><%= error %></div>
        <%
            } else if (selectedSubject != null) {
        %>
            <div class="alert alert-warning">No attendance records found for the selected subject.</div>
        <%
            }
        %>

        <div class="text-center mt-4">
            <a href="<%= request.getContextPath() %>/student/dashboard.jsp" class="back-btn">⬅ Back to Dashboard</a>
        </div>
    </div>
</body>
</html>
