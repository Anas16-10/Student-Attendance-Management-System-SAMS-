<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%
    String teacherEmail = (String) session.getAttribute("teacherEmail");
    if (teacherEmail == null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Mark Attendance</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script>
        function autoSubmit() {
            document.getElementById('attendanceForm').submit();
        }
    </script>
</head>
<body>
<div class="container">
    <h2 class="text-center">Mark Attendance</h2>

    <form id="attendanceForm" action="TeacherMarkAttendanceServlet" method="get" class="form-grid">
        <div class="form-group">
            <label class="form-label">Select Semester:</label>
            <select name="semesterId" class="form-control" required onchange="autoSubmit()">
                <option value="">-- Select Semester --</option>
                <c:forEach var="semester" items="${semesters}">
                    <option value="${semester.key}" ${semester.key == selectedSemesterId ? 'selected' : ''}>${semester.value}</option>
                </c:forEach>
            </select>
        </div>

        <c:if test="${not empty selectedSemesterId}">
            <div class="form-group">
                <label class="form-label">Select Subject:</label>
                <select name="subjectId" class="form-control" required onchange="autoSubmit()">
                    <option value="">-- Select Subject --</option>
                    <c:forEach var="subject" items="${subjects}">
                        <option value="${subject.key}" ${subject.key == selectedSubjectId ? 'selected' : ''}>${subject.value}</option>
                    </c:forEach>
                </select>
            </div>
        </c:if>
    </form>

    <c:if test="${attendanceAlreadyMarked}">
        <p class="text-center text-bold text-red">Attendance for today already marked!</p>
        <div class="table-responsive">
            <table class="table">
                <thead>
                    <tr>
                        <th>Student Name</th>
                        <th>USN</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="record" items="${markedAttendance}">
                        <tr>
                            <td>${record.name}</td>
                            <td>${record.usn}</td>
                            <td>${record.status}</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </c:if>

    <c:if test="${not empty students}">
        <form action="AttendanceServlet" method="post" class="form-grid">
            <input type="hidden" name="semesterId" value="${selectedSemesterId}">
            <input type="hidden" name="subjectId" value="${selectedSubjectId}">

            <div class="table-responsive">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Student Name</th>
                            <th>USN</th>
                            <th>Attendance</th>
                        </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="student" items="${students}">
                        <tr>
                            <td>${student.name}</td>
                            <td>${student.usn}</td>
                            <td class="radio-group">
                                <label><input type="radio" name="status_${student.id}" value="Present" required> Present</label>
                                <label><input type="radio" name="status_${student.id}" value="Absent"> Absent</label>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>

            <button type="submit" class="btn btn-primary w-full">Submit Attendance</button>
        </form>
    </c:if>

    <a href="<%= request.getContextPath() %>/teacher/dashboard.jsp" class="back-btn">← Back to Dashboard</a>
</div>
</body>
</html>
