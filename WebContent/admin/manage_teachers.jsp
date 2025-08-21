<%@ page import="java.sql.*" %>
<%@ page import="com.dao.DatabaseConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Manage Teachers</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <style>
        body {
            background: linear-gradient(135deg, #f8fafc 0%, #f3f4f6 100%);
        }
        .pill-btn {
            background: #16c0e0;
            color: #fff;
            border: none;
            border-radius: 999px;
            padding: 0.8rem 2.2rem;
            font-size: 1.15rem;
            font-weight: 600;
            margin: 0 0.5rem;
            cursor: pointer;
            transition: background 0.2s;
            box-shadow: 0 2px 8px rgba(22,192,224,0.08);
        }
        .pill-btn.active, .pill-btn:focus {
            background: #0ea5e9;
        }
        .back-btn {
            background: #f43f5e;
            color: #fff;
            border-radius: 999px;
            padding: 0.8rem 2rem;
            font-size: 1.1rem;
            font-weight: 600;
            border: none;
            margin-bottom: 2rem;
            display: inline-block;
            box-shadow: 0 2px 8px rgba(244,63,94,0.08);
        }
        .back-btn:hover {
            background: #e11d48;
        }
        .card {
            border-radius: 2rem;
            box-shadow: 0 8px 32px rgba(0,0,0,0.10);
            background: #fff;
            padding: 2.5rem 2.5rem 2rem 2.5rem;
            margin: 0 auto 2.5rem auto;
            max-width: 700px;
        }
        .mapping-group {
            background: #f8fafc;
            border-radius: 1.2rem;
            border: 2px dashed #e0e7ef;
            padding: 1.5rem;
            margin-bottom: 0;
        }
        .add-mapping-btn {
            background: #19c37d;
            color: #fff;
            border: none;
            border-radius: 1.2rem;
            font-size: 1.15rem;
            font-weight: 600;
            width: 100%;
            min-height: 120px;
            margin-left: 1.5rem;
            cursor: pointer;
            transition: background 0.2s;
            box-shadow: 0 2px 8px rgba(25,195,125,0.08);
        }
        .add-mapping-btn:hover {
            background: #14a06f;
        }
        .btn-wide {
            width: 100%;
            font-size: 1.2rem;
            border-radius: 999px;
            margin-top: 1.5rem;
        }
        .input-row {
            display: flex;
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }
        .input-row .form-group {
            flex: 1;
        }
    </style>
</head>
<body>
    <div class="main-content">
        <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="back-btn">← Back to Dashboard</a>
        <h2 class="text-center" style="font-size:2.5rem; font-weight:700; margin-bottom:1.5rem;">Manage Teachers</h2>
        <div style="display: flex; gap: 1.2rem; margin-bottom: 2.5rem; justify-content: center;">
            <button id="addBtn" class="pill-btn active" onclick="showForm('add')">Add</button>
            <button id="deleteBtn" class="pill-btn" onclick="showForm('delete')">Delete</button>
            <button id="editBtn" class="pill-btn" onclick="window.location.href='edit_teacher.jsp'">Edit</button>
        </div>

        <!-- ADD TEACHER -->
        <div id="addForm" class="card form-container active" style="display:block;">
            <form action="../AdminServlet" method="post">
                <input type="hidden" name="role" value="teacher">
                <input type="hidden" name="action" value="add">
                <div class="input-row">
                    <div class="form-group">
                        <label>Name:</label>
                        <input type="text" name="name" class="form-control" required placeholder="Enter teacher's full name">
                    </div>
                    <div class="form-group">
                        <label>Email:</label>
                        <input type="email" name="email" class="form-control" required placeholder="Enter teacher's email address">
                    </div>
                    <div class="form-group">
                        <label>Password:</label>
                        <input type="password" name="password" class="form-control" required placeholder="Enter a secure password">
                    </div>
                </div>
                <div class="flex gap-3 mb-3">
                    <div class="mapping-group" style="flex:2;">
                        <div class="form-group mb-2">
                            <label>Semester:</label>
                            <select name="semester_id[]" class="form-control" required>
                                <option value="">Select Semester</option>
                                <%
                                    Connection conn = DatabaseConnection.getConnection();
                                    PreparedStatement ps = conn.prepareStatement("SELECT id, name FROM semesters");
                                    ResultSet rs = ps.executeQuery();
                                    while (rs.next()) {
                                %>
                                    <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                                <%
                                    }
                                    rs.close(); ps.close();
                                %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Subject:</label>
                            <select name="subject_id[]" class="form-control" required>
                                <option value="">Select Subject</option>
                                <%
                                    ps = conn.prepareStatement("SELECT id, name FROM subjects");
                                    rs = ps.executeQuery();
                                    while (rs.next()) {
                                %>
                                    <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                                <%
                                    }
                                    rs.close(); ps.close(); conn.close();
                                %>
                            </select>
                        </div>
                    </div>
                    <button type="button" class="add-mapping-btn" onclick="addMapping()">
                        + Add Another Mapping
                    </button>
                </div>
                <button type="submit" class="pill-btn btn-wide">Add Teacher</button>
            </form>
        </div>

        <!-- DELETE TEACHER -->
        <div id="deleteForm" class="card form-container" style="display:none;">
            <form action="../AdminServlet" method="post">
                <input type="hidden" name="role" value="teacher">
                <input type="hidden" name="action" value="delete">
                <div class="input-row">
                    <div class="form-group w-full">
                        <label>Email to Delete:</label>
                        <input type="email" name="email" class="form-control" required>
                    </div>
                </div>
                <button type="submit" class="pill-btn btn-wide">Delete Teacher</button>
            </form>
        </div>

        <script>
            function showForm(type) {
                ['add', 'delete'].forEach(id => {
                    document.getElementById(id + 'Form').style.display = 'none';
                    document.getElementById(id + 'Btn').classList.remove('active');
                });
                document.getElementById(type + 'Form').style.display = 'block';
                document.getElementById(type + 'Btn').classList.add('active');
            }
            function addMapping() {
                const container = document.querySelector('.mapping-group').parentNode;
                const existing = document.querySelector('.mapping-group');
                const clone = existing.cloneNode(true);
                // Clear selected values
                const selects = clone.querySelectorAll('select');
                selects.forEach(select => select.selectedIndex = 0);
                container.insertBefore(clone, container.lastElementChild);
            }
        </script>
    </div>
</body>
</html>
