<%@ page import="java.sql.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String usn = request.getParameter("usn");
    Connection conn = DatabaseConnection.getConnection();
    PreparedStatement ps = conn.prepareStatement("SELECT * FROM students WHERE usn = ?");
    ps.setString(1, usn);
    ResultSet rs = ps.executeQuery();

    String name = "";
    int semester = 0;
    if (rs.next()) {
        name = rs.getString("name");
        semester = rs.getInt("semester");
    }
    rs.close();
    ps.close();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Student</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        body {
            font-family: 'Lexend', sans-serif;
            background: #f3f4f6;
            padding: 50px;
        }
        h2 {
            text-align: center;
            font-size: 2rem;
            margin-bottom: 30px;
        }
        .back-btn {
            display: inline-block;
            background: #e11d48;
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: bold;
            margin-bottom: 30px;
        }
        .form-container {
            max-width: 500px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 20px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
        }
        .form-group {
            margin-bottom: 20px;
        }
        label {
            font-weight: 600;
        }
        input, select {
            width: 100%;
            padding: 10px;
            border-radius: 10px;
            border: 1px solid #ccc;
        }
        button {
            background-color: #0ea5e9;
            color: white;
            border: none;
            padding: 12px;
            width: 100%;
            border-radius: 12px;
            font-weight: bold;
            cursor: pointer;
        }
        button:hover {
            background-color: #0284c7;
        }
    </style>
</head>
<body>

<a href="edit_student.jsp" class="back-btn">← Back</a>
<h2>Edit Student</h2>

<div class="form-container">
    <form action="../AdminServlet" method="post">
        <input type="hidden" name="role" value="student">
        <input type="hidden" name="action" value="edit">
        <input type="hidden" name="usn" value="<%= usn %>">

        <div class="form-group">
            <label>New Name:</label>
            <input type="text" name="name" value="<%= name %>" required>
        </div>

        <div class="form-group">
            <label>New Semester:</label>
            <select name="semester" required>
                <%
                    PreparedStatement semPs = conn.prepareStatement("SELECT id, name FROM semesters ORDER BY id ASC");
                    ResultSet semRs = semPs.executeQuery();
                    while (semRs.next()) {
                        int id = semRs.getInt("id");
                        String semName = semRs.getString("name");
                        String selected = (id == semester) ? "selected" : "";
                %>
                    <option value="<%= id %>" <%= selected %>><%= semName %></option>
                <%
                    }
                    semRs.close();
                    semPs.close();
                    conn.close();
                %>
            </select>
        </div>

        <button type="submit">Update Student</button>
    </form>
</div>

</body>
</html>
