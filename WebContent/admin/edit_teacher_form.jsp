<%@ page import="java.util.*, java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String teacherIdParam = request.getParameter("id");
    if (teacherIdParam == null || teacherIdParam.isEmpty()) {
        response.sendRedirect("edit_teacher.jsp?status=missing_id");
        return;
    }

    int teacherId = Integer.parseInt(teacherIdParam);
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    Map<Integer, String> semesters = new LinkedHashMap<>();
    Map<Integer, String> subjects = new LinkedHashMap<>();
    Set<String> assignedMappings = new HashSet<>();
    String name = "", email = "", password = "";

    try {
        conn = com.dao.DatabaseConnection.getConnection();

        // Get teacher name/email/password
        ps = conn.prepareStatement("SELECT name, email, password FROM teachers WHERE id = ?");
        ps.setInt(1, teacherId);
        rs = ps.executeQuery();
        if (rs.next()) {
            name = rs.getString("name");
            email = rs.getString("email");
            password = rs.getString("password"); // Store the current password
        }
        rs.close();
        ps.close();

        // Get all semesters
        ps = conn.prepareStatement("SELECT id, name FROM semesters");
        rs = ps.executeQuery();
        while (rs.next()) {
            semesters.put(rs.getInt("id"), rs.getString("name"));
        }
        rs.close();
        ps.close();

        // Get all subjects
        ps = conn.prepareStatement("SELECT id, name FROM subjects");
        rs = ps.executeQuery();
        while (rs.next()) {
            subjects.put(rs.getInt("id"), rs.getString("name"));
        }
        rs.close();
        ps.close();

        // Get existing subject-semester mappings
        ps = conn.prepareStatement("SELECT subject_id, semester_id FROM teacher_subject_semester WHERE teacher_id = ?");
        ps.setInt(1, teacherId);
        rs = ps.executeQuery();
        while (rs.next()) {
            assignedMappings.add(rs.getInt("subject_id") + "-" + rs.getInt("semester_id"));
        }
        rs.close();
        ps.close();

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (conn != null) conn.close(); } catch (Exception e) {}
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Edit Teacher</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Lexend:wght@400;600&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Lexend', sans-serif;
            background: #f3f4f6;
            padding: 40px;
        }
        .form-container {
            max-width: 800px;
            margin: auto;
            background: white;
            border-radius: 20px;
            padding: 30px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.05);
        }
        h2 {
            text-align: center;
            margin-bottom: 25px;
            color: #333;
        }
        .form-section {
            margin-bottom: 30px;
            padding: 20px;
            background: #f9fafb;
            border-radius: 12px;
        }
        label {
            font-weight: bold;
            display: block;
            margin: 10px 0 5px;
            color: #374151;
        }
        input[type="text"],
        input[type="email"],
        input[type="password"] {
            width: 100%;
            padding: 12px;
            border-radius: 10px;
            border: 1px solid #e5e7eb;
            background: white;
            transition: border-color 0.3s;
        }
        input[type="text"]:focus,
        input[type="email"]:focus,
        input[type="password"]:focus {
            border-color: #06b6d4;
            outline: none;
        }
        .mapping-section {
            margin-top: 30px;
        }
        .semester-tabs {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            overflow-x: auto;
            padding-bottom: 10px;
        }
        .semester-tab {
            padding: 10px 20px;
            background: #e5e7eb;
            border-radius: 8px;
            cursor: pointer;
            white-space: nowrap;
            transition: all 0.3s;
        }
        .semester-tab.active {
            background: #06b6d4;
            color: white;
        }
        .subjects-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
            gap: 15px;
        }
        .subject-card {
            padding: 15px;
            background: white;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            transition: all 0.3s;
        }
        .subject-card:hover {
            border-color: #06b6d4;
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        .subject-card.selected {
            border-color: #06b6d4;
            background: #f0f9ff;
        }
        .subject-card input[type="checkbox"] {
            margin-right: 8px;
        }
        .submit-btn {
            margin-top: 20px;
            width: 100%;
            padding: 12px;
            background-color: #06b6d4;
            border: none;
            border-radius: 10px;
            color: white;
            font-weight: bold;
            cursor: pointer;
            transition: background-color 0.3s;
        }
        .submit-btn:hover {
            background-color: #0891b2;
        }
        .back-btn {
            display: inline-block;
            margin-bottom: 20px;
            text-decoration: none;
            color: #06b6d4;
            font-weight: bold;
            padding: 8px 16px;
            border-radius: 8px;
            background: white;
            box-shadow: 0 2px 4px rgba(0,0,0,0.05);
        }
        .back-btn:hover {
            background: #f0f9ff;
        }
        .password-note {
            font-size: 0.9em;
            color: #6b7280;
            margin-top: 5px;
        }
    </style>
</head>
<body>

    <a href="edit_teacher.jsp" class="back-btn">← Back to Teacher List</a>

    <div class="form-container">
        <h2>Edit Teacher</h2>
        <form method="post" action="<%= request.getContextPath() %>/AdminServlet">
            <input type="hidden" name="role" value="teacher">
            <input type="hidden" name="action" value="edit">
            <input type="hidden" name="teacher_id" value="<%= teacherId %>">

            <div class="form-section">
                <label>Name:</label>
                <input type="text" name="name" value="<%= name %>" required>

                <label>Email:</label>
                <input type="email" name="email" value="<%= email %>" required>

                <label>Password:</label>
                <input type="password" name="password" placeholder="Leave blank to keep current password">
                <div class="password-note">Leave blank if you don't want to change the password</div>
            </div>
            <button type="submit">Save Changes</button>
        </form>
    </div>

    <script>
        // Show first semester by default
        document.addEventListener('DOMContentLoaded', function() {
            const firstTab = document.querySelector('.semester-tab');
            if (firstTab) {
                firstTab.classList.add('active');
                const firstSemesterId = firstTab.textContent.trim().split(' ')[1];
                showSubjects(firstSemesterId);
            }
        });

        function showSubjects(semesterId) {
            // Hide all subject containers
            document.querySelectorAll('.subjects-container').forEach(container => {
                container.style.display = 'none';
            });
            
            // Show selected semester's subjects
            document.getElementById('subjects-' + semesterId).style.display = 'block';
            
            // Update active tab
            document.querySelectorAll('.semester-tab').forEach(tab => {
                tab.classList.remove('active');
                if (tab.textContent.trim().includes(semesterId)) {
                    tab.classList.add('active');
                }
            });
        }

        function toggleSubject(checkbox) {
            const card = checkbox.closest('.subject-card');
            if (checkbox.checked) {
                card.classList.add('selected');
            } else {
                card.classList.remove('selected');
            }
        }
    </script>

</body>
</html>
