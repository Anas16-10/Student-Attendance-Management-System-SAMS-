# Student Attendance Management System (SAMS)

## Overview
SAMS is a web-based Student Attendance Management System designed for educational institutions. It allows Admins, Teachers, and Students to manage and view attendance records efficiently through a user-friendly interface. The system is built using Java Servlets, JSP, and MySQL, and is deployable on Apache Tomcat.

## Features
- **Role-based Login:** Separate dashboards for Admin, Teacher, and Student.
- **Admin Panel:**
  - Add/Delete Students and Teachers
  - Generate attendance reports
- **Teacher Panel:**
  - Mark attendance for students
  - View attendance records by semester and subject
- **Student Panel:**
  - View personal attendance records and percentage by subject
- **Session Management:** Secure login/logout for all users
- **Modern UI:** Responsive and visually appealing interface

## Prerequisites
- **Java JDK 11 or above**
- **Apache Tomcat 10.0.x or 10.1.x**
- **MySQL Server 8.x**
- **Maven** (for building from source, if needed)
- **JDBC Driver for MySQL** (already included in `WebContent/WEB-INF/lib/`)

## Setup Instructions

### 1. Database Setup
- Create a MySQL database named `sams` (or update the name in `DatabaseConnection.java` if you use a different name).
- Import the provided `database.sql` file to create the required tables and sample data:
  ```
  mysql -u root -p < database.sql
  ```
- Update the MySQL username and password in `src/com/dao/DatabaseConnection.java` if needed:
  ```java
  private static final String URL = "jdbc:mysql://localhost:3306/sams";
  private static final String USER = "root";
  private static final String PASSWORD = "your_mysql_password";
  ```

### 2. Build and Deploy
- **Option 1: Using WAR file**
  1. Use the provided `SAMS.war` file.
  2. Copy `SAMS.war` to the `webapps` directory of your Apache Tomcat installation.
  3. Start Tomcat. The app will be deployed automatically.
- **Option 2: Build from Source**
  1. Compile the Java source files in `src/` and package them into a WAR file using your IDE or Maven.
  2. Place the generated WAR in Tomcat's `webapps` directory.

### 3. Access the Application
- Open your browser and go to: `http://localhost:8080/SAMS/`
- Login as Admin, Teacher, or Student using the credentials set in your database.

## Usage

### Admin
- **Dashboard:** Manage students and teachers, generate reports.
- **Add/Delete:** Use the forms to add or remove students/teachers.

### Teacher
- **Dashboard:** Mark attendance, view attendance records by semester/subject.
- **Mark Attendance:** Enter student USN, date, and status (Present/Absent).

### Student
- **Dashboard:** View your attendance records and percentage by subject.

## Project Structure
- `src/com/dao/` - Data Access Objects for database operations
- `src/com/servlets/` - Java Servlets for handling requests
- `WebContent/` - JSP pages, CSS, and static resources
- `WebContent/WEB-INF/web.xml` - Servlet and JSP configuration
- `database.sql` - Database schema and sample data
- `SAMS.war` - Deployable WAR file

## Hosting with Apache Tomcat
1. Download and install [Apache Tomcat](https://tomcat.apache.org/).
2. Place `SAMS.war` in the `webapps` folder.
3. Start Tomcat using `bin/startup.sh` (Linux/Mac) or `bin/startup.bat` (Windows).
4. Access the app at `http://localhost:8080/SAMS/`.

## Notes
- Change default database credentials in `DatabaseConnection.java` for security.
- Ensure MySQL server is running before starting Tomcat.
- For any issues, check Tomcat logs in the `logs/` directory.

---

**Enjoy using SAMS!**
`
