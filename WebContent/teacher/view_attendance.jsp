<%@ page import="java.util.*, com.dao.AttendanceRecord" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Map<String, List<AttendanceRecord>> attendanceData =
            (Map<String, List<AttendanceRecord>>) request.getAttribute("studentAttendanceMap");

    Map<Integer, String> semesterMap =
            (Map<Integer, String>) request.getAttribute("semesterMap");

    Map<Integer, String> subjectMap =
            (Map<Integer, String>) request.getAttribute("subjectMap");

    boolean attendanceQueried = request.getAttribute("attendanceQueried") != null
            && (boolean) request.getAttribute("attendanceQueried");

    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html>
<head>
    <title>View Attendance</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Poppins', sans-serif;
            background: #f6f8fc;
            padding: 20px;
        }
        .container {
            max-width: 1000px;
            margin: auto;
        }
        h2 {
            color: #333;
            margin-bottom: 10px;
        }
        .back-btn {
            display: inline-block;
            margin-bottom: 20px;
            padding: 8px 16px;
            font-size: 14px;
            background-color: #5f27cd;
            color: #fff;
            text-decoration: none;
            border-radius: 8px;
            transition: background 0.3s ease;
        }
        .back-btn:hover {
            background-color: #341f97;
        }
        .form-box {
            background: white;
            padding: 20px;
            border-radius: 12px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        select, input[type="date"], button {
            padding: 10px;
            margin: 5px 10px 5px 0;
            border-radius: 8px;
            border: 1px solid #ccc;
        }
        button {
            background-color: #5f27cd;
            color: white;
            border: none;
            cursor: pointer;
        }
        button:hover {
            background-color: #341f97;
        }
        .student-card {
            background: #fff;
            margin-bottom: 20px;
            padding: 15px;
            border-radius: 10px;
            border-left: 5px solid #5f27cd;
            box-shadow: 0 2px 8px rgba(0,0,0,0.07);
        }
        .student-card h4 {
            margin: 0 0 10px;
            color: #222;
        }
        .attendance-record {
            margin-left: 20px;
        }
        .attendance-record span {
            display: inline-block;
            padding: 5px 10px;
            border-radius: 6px;
            background-color: #dfe6e9;
            margin: 5px;
        }
        .present {
            background-color: #55efc4;
            color: #00695c;
        }
        .absent {
            background-color: #ff7675;
            color: #c0392b;
        }
        .error-msg {
            color: red;
            font-weight: bold;
            margin-bottom: 10px;
        }
    </style>
</head>
<body>
<div class="container">
    <h2>View Attendance</h2>
    <a href="<%= request.getContextPath() %>/teacher/dashboard.jsp" class="back-btn">← Back to Dashboard</a>

    <% if (error != null) { %>
        <div class="error-msg"><%= error %></div>
    <% } %>

    <div class="form-box">
        <form action="TeacherViewAttendanceServlet" method="get">
            <label>Semester:</label>
            <select name="semesterId" required onchange="this.form.submit()">
                <option value="">--Select--</option>
                <% if (semesterMap != null) {
                    for (Map.Entry<Integer, String> entry : semesterMap.entrySet()) { %>
                        <option value="<%= entry.getKey() %>"
                            <%= request.getParameter("semesterId") != null &&
                                    request.getParameter("semesterId").equals(entry.getKey().toString()) ? "selected" : "" %>>
                            <%= entry.getValue() %>
                        </option>
                <% } } %>
            </select>

            <% if (subjectMap != null && !subjectMap.isEmpty()) { %>
                <label>Subject:</label>
                <select name="subjectId" required>
                    <option value="">--Select--</option>
                    <% for (Map.Entry<Integer, String> entry : subjectMap.entrySet()) { %>
                        <option value="<%= entry.getKey() %>"
                            <%= request.getParameter("subjectId") != null &&
                                    request.getParameter("subjectId").equals(entry.getKey().toString()) ? "selected" : "" %>>
                            <%= entry.getValue() %>
                        </option>
                    <% } %>
                </select>
            <% } %>

            <label>From Date:</label>
            <input type="date" name="fromDate" value="<%= request.getParameter("fromDate") != null ? request.getParameter("fromDate") : "" %>">

            <label>To Date:</label>
            <input type="date" name="toDate" value="<%= request.getParameter("toDate") != null ? request.getParameter("toDate") : "" %>">

            <button type="submit">View Attendance</button>
        </form>
    </div>

    <% if (attendanceQueried && attendanceData != null) {
        for (Map.Entry<String, List<AttendanceRecord>> entry : attendanceData.entrySet()) {
            String student = entry.getKey();
            List<AttendanceRecord> records = entry.getValue();
            long present = records.stream().filter(r -> "Present".equals(r.getStatus())).count();
            long total = records.size();
    %>
        <div class="student-card">
            <h4><%= student %></h4>
            <p><strong>Attendance:</strong> <%= present %> / <%= total %></p>
            <div class="attendance-record">
                <% for (AttendanceRecord record : records) { %>
                    <span class="<%= "Present".equals(record.getStatus()) ? "present" : "absent" %>">
                        <%= record.getDate() %>: <%= record.getStatus() %>
                    </span>
                <% } %>
            </div>
        </div>
    <% } } %>
</div>
</body>
</html>
