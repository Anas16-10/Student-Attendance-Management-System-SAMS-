<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<!DOCTYPE html>
<html>
<head>
    <title>Update Attendance</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<div class="container">
    <h2 class="text-center">Update Attendance</h2>
    <form action="UpdateAttendanceServlet" method="post" class="form-grid">
        <div class="form-group">
            <label class="form-label">Select Semester:</label>
            <select name="semesterId" class="form-control" onchange="this.form.submit()">
                <option value="">-- Select Semester --</option>
                <%
                    Map<Integer, String> semesterMap = (Map<Integer, String>) request.getAttribute("semesterMap");
                    String selectedSemesterId = (String) request.getAttribute("selectedSemesterId");
                    if (semesterMap != null) {
                        for (Map.Entry<Integer, String> entry : semesterMap.entrySet()) {
                %>
                <option value="<%= entry.getKey() %>" <%= entry.getKey().toString().equals(selectedSemesterId) ? "selected" : "" %>>
                    <%= entry.getValue() %>
                </option>
                <% }} %>
            </select>
        </div>

        <%
            Map<Integer, String> subjectMap = (Map<Integer, String>) request.getAttribute("subjectMap");
            String selectedSubjectId = (String) request.getAttribute("selectedSubjectId");
            if (selectedSemesterId != null && !selectedSemesterId.isEmpty()) {
        %>
        <div class="form-group">
            <label class="form-label">Select Subject:</label>
            <select name="subjectId" class="form-control" required>
                <option value="">-- Select Subject --</option>
                <% if (subjectMap != null) {
                    for (Map.Entry<Integer, String> entry : subjectMap.entrySet()) {
                %>
                <option value="<%= entry.getKey() %>" <%= entry.getKey().toString().equals(selectedSubjectId) ? "selected" : "" %>>
                    <%= entry.getValue() %>
                </option>
                <% }} %>
            </select>
        </div>

        <div class="form-group">
            <label class="form-label">Enter Student USN:</label>
            <input type="text" name="usn" class="form-control" value="<%= request.getAttribute("usn") != null ? request.getAttribute("usn") : "" %>" required>
        </div>

        <div class="form-group">
            <label class="form-label">Select Date:</label>
            <input type="date" name="date" class="form-control" value="<%= request.getAttribute("date") != null ? request.getAttribute("date") : "" %>" required>
        </div>

        <div class="form-group">
            <label class="form-label">Status:</label>
            <select name="status" class="form-control" required>
                <option value="true" <%= "true".equals(request.getAttribute("status")) ? "selected" : "" %>>Present</option>
                <option value="false" <%= "false".equals(request.getAttribute("status")) ? "selected" : "" %>>Absent</option>
            </select>
        </div>

        <button type="submit" class="btn btn-primary w-full">Update Attendance</button>
        <% } %>
    </form>

    <div class="message">
        <p class="message-success"><%= request.getAttribute("success") != null ? request.getAttribute("success") : "" %></p>
        <p class="message-error"><%= request.getAttribute("error") != null ? request.getAttribute("error") : "" %></p>
    </div>

    <a href="<%= request.getContextPath() %>/teacher/dashboard.jsp" class="back-btn">← Back to Dashboard</a>
</div>
</body>
</html>
