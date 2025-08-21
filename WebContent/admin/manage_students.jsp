<%@ page import="java.sql.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Students</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Lexend:wght@400;600&display=swap" rel="stylesheet">
    <style>
        /* Same styles as before + updated button */
        body {
            font-family: 'Lexend', sans-serif;
            background: linear-gradient(to right, #fdfbfb, #ebedee);
            padding: 50px 20px;
        }
        h2 {
            text-align: center;
            font-size: 2rem;
            margin-bottom: 30px;
            color: #333;
        }
        .back-btn {
            display: inline-block;
            margin-bottom: 30px;
            background: #e11d48;
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: bold;
            transition: 0.3s;
        }
        .back-btn:hover {
            background: #be123c;
        }
        .tab-buttons {
            display: flex;
            justify-content: center;
            gap: 20px;
            margin-bottom: 30px;
        }
        .tab-buttons button {
            padding: 12px 30px;
            background-color: #06b6d4;
            color: white;
            border: none;
            border-radius: 25px;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .tab-buttons button.active {
            background-color: #0ea5e9;
            transform: scale(1.05);
        }
        .form-container {
            max-width: 600px;
            margin: auto;
            display: none;
            background: white;
            padding: 30px;
            border-radius: 25px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.08);
        }
        .form-container.active {
            display: block;
        }
        .form-group {
            margin-bottom: 20px;
        }
        label {
            font-weight: 600;
            margin-bottom: 6px;
        }
        input, select {
            width: 100%;
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 10px;
        }
        button[type="submit"] {
            background-color: #06b6d4;
            color: white;
            border: none;
            padding: 12px;
            width: 100%;
            border-radius: 12px;
            font-weight: bold;
            cursor: pointer;
        }
        button[type="submit"]:hover {
            background-color: #0284c7;
        }
        .edit-link-btn {
            background-color: #14b8a6;
            text-align: center;
            display: block;
            margin: 30px auto 0;
            padding: 10px 20px;
            color: white;
            font-weight: bold;
            text-decoration: none;
            border-radius: 20px;
            width: fit-content;
        }
        .edit-link-btn:hover {
            background-color: #0d9488;
        }
    </style>
</head>
<body>

    <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="back-btn">← Back to Dashboard</a>
    <h2>Manage Students</h2>

    <div class="tab-buttons">
        <button id="addBtn" class="active" onclick="showForm('add')">Add</button>
        <button id="deleteBtn" onclick="showForm('delete')">Delete</button>
        <button id="editBtn" onclick="window.location='edit_student.jsp'">Edit</button>
    </div>

    <!-- ADD -->
    <div id="addForm" class="form-container active">
        <form action="../AdminServlet" method="post">
            <input type="hidden" name="role" value="student">
            <input type="hidden" name="action" value="add">
            <div class="form-group">
                <label>Name:</label>
                <input type="text" name="name" required>
            </div>
            <div class="form-group">
                <label>USN:</label>
                <input type="text" name="usn" required>
            </div>
            <div class="form-group">
                <label>Semester:</label>
                <select name="semester_id" required>
                    <%
                        Connection conn = DatabaseConnection.getConnection();
                        PreparedStatement ps = conn.prepareStatement("SELECT id, name FROM semesters");
                        ResultSet rs = ps.executeQuery();
                        while (rs.next()) {
                    %>
                        <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                    <%
                        }
                        rs.close(); ps.close(); conn.close();
                    %>
                </select>
            </div>
            <button type="submit">Add Student</button>
        </form>
    </div>

    <!-- DELETE -->
    <div id="deleteForm" class="form-container">
        <form action="../AdminServlet" method="post">
            <input type="hidden" name="role" value="student">
            <input type="hidden" name="action" value="delete">
            <label>USN to Delete:</label>
            <input type="text" name="usn" required>
            <button type="submit">Delete Student</button>
        </form>
    </div>

    <script>
        function showForm(type) {
            ['addForm', 'deleteForm'].forEach(id => {
                document.getElementById(id).classList.remove('active');
            });
            document.getElementById(type + 'Form').classList.add('active');

            ['addBtn', 'deleteBtn'].forEach(id => {
                document.getElementById(id).classList.remove('active');
            });
            document.getElementById(type + 'Btn').classList.add('active');
        }
    </script>

</body>
</html>
