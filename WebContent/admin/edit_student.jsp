<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page session="false" %>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Students</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        .container { width: 90%; margin: auto; padding-top: 20px; }
        .card { background: #fff; padding: 20px; border-radius: 8px; margin-bottom: 30px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { padding: 10px; border: 1px solid #ddd; text-align: center; }
        th { background-color: #f4f4f4; }
        h2 { color: #333; }
        .back-btn {
            display: inline-block; margin-bottom: 20px; padding: 10px 20px;
            background: #4CAF50; color: white; text-decoration: none;
            border-radius: 5px; transition: 0.3s;
        }
        .back-btn:hover { background: #45a049; }
    </style>
</head>
<body>
<div class="container">
    <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="back-btn">⬅ Back to Dashboard</a>
    <h1>Edit Students</h1>
<%
    Connection conn = null;
    PreparedStatement semStmt = null;
    PreparedStatement studentStmt = null;
    ResultSet semRs = null;
    ResultSet studentRs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/sams", "root", "anas019");

        semStmt = conn.prepareStatement("SELECT id, name FROM semesters ORDER BY id ASC");
        semRs = semStmt.executeQuery();

        while (semRs.next()) {
            int semNumber = semRs.getInt("id"); // assuming this matches students.semester
            String semName = semRs.getString("name");
%>
    <div class="card">
        <h2>Semester: <%= semName %></h2>
        <%
            studentStmt = conn.prepareStatement("SELECT id, name, usn FROM students WHERE semester = ?");
            studentStmt.setInt(1, semNumber);
            studentRs = studentStmt.executeQuery();

            boolean hasData = false;
        %>
        <table>
            <tr>
                <th>Name</th>
                <th>USN</th>
                <th>Actions</th>
            </tr>
            <%
                while (studentRs.next()) {
                    hasData = true;
            %>
            <tr>
                <td><%= studentRs.getString("name") %></td>
                <td><%= studentRs.getString("usn") %></td>
                <td>
                    <a href="edit_student_form.jsp?usn=<%= studentRs.getString("usn") %>">Edit</a>
                </td>
            </tr>
            <%
                }
                if (!hasData) {
            %>
            <tr><td colspan="3">No students found for this semester.</td></tr>
            <%
                }
            %>
        </table>
    </div>
<%
        }
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    } finally {
        try { if (semRs != null) semRs.close(); } catch (Exception ignored) {}
        try { if (studentRs != null) studentRs.close(); } catch (Exception ignored) {}
        try { if (semStmt != null) semStmt.close(); } catch (Exception ignored) {}
        try { if (studentStmt != null) studentStmt.close(); } catch (Exception ignored) {}
        try { if (conn != null) conn.close(); } catch (Exception ignored) {}
    }
%>
</div>
</body>
</html>
