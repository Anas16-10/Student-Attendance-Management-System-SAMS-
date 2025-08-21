package com.servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.*;
import java.sql.*;
import java.util.*;
import com.dao.DatabaseConnection;

// iText imports
import com.itextpdf.text.Document;
import com.itextpdf.text.DocumentException;
import com.itextpdf.text.Element;
import com.itextpdf.text.Font;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.Phrase;
import com.itextpdf.text.pdf.PdfPCell;
import com.itextpdf.text.pdf.PdfPTable;
import com.itextpdf.text.pdf.PdfWriter;

@WebServlet("/GenerateReportServlet")
public class GenerateReportServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String reportType = request.getParameter("reportType"); // "pdf" or "csv"
        String reportFor = request.getParameter("reportFor"); // "admin" or "faculty"
        String semesterId = request.getParameter("semesterId");
        String subjectId = request.getParameter("subjectId");
        String teacherId = request.getParameter("teacherId");
        String fromDate = request.getParameter("fromDate");
        String toDate = request.getParameter("toDate");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            StringBuilder query = new StringBuilder(
                "SELECT s.name as student_name, s.usn, sub.name as subject_name, " +
                "sem.name as semester_name, t.name as teacher_name, a.date, a.status " +
                "FROM attendance a " +
                "JOIN students s ON a.student_id = s.id " +
                "JOIN subjects sub ON a.subject_id = sub.id " +
                "JOIN semesters sem ON a.semester_id = sem.id " +
                "JOIN teachers t ON a.teacher_id = t.id " +
                "WHERE 1=1"
            );
            
            List<Object> params = new ArrayList<>();
            
            if (semesterId != null && !semesterId.isEmpty()) {
                query.append(" AND a.semester_id = ?");
                params.add(Integer.parseInt(semesterId));
            }
            
            if (subjectId != null && !subjectId.isEmpty()) {
                query.append(" AND a.subject_id = ?");
                params.add(Integer.parseInt(subjectId));
            }
            
            if (teacherId != null && !teacherId.isEmpty()) {
                query.append(" AND a.teacher_id = ?");
                params.add(Integer.parseInt(teacherId));
            }
            
            if (fromDate != null && !fromDate.isEmpty()) {
                query.append(" AND a.date >= ?");
                params.add(fromDate);
            }
            
            if (toDate != null && !toDate.isEmpty()) {
                query.append(" AND a.date <= ?");
                params.add(toDate);
            }
            
            query.append(" ORDER BY s.name, a.date");
            
            PreparedStatement stmt = conn.prepareStatement(query.toString());
            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }
            
            ResultSet rs = stmt.executeQuery();
            List<Map<String, Object>> data = new ArrayList<>();
            
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                row.put("student_name", rs.getString("student_name"));
                row.put("usn", rs.getString("usn"));
                row.put("subject_name", rs.getString("subject_name"));
                row.put("semester_name", rs.getString("semester_name"));
                row.put("teacher_name", rs.getString("teacher_name"));
                row.put("date", rs.getString("date"));
                row.put("status", rs.getBoolean("status") ? "Present" : "Absent");
                data.add(row);
            }
            
            if ("pdf".equals(reportType)) {
                generatePDF(response, data);
            } else {
                generateCSV(response, data);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error generating report");
        }
    }
    
    private void generatePDF(HttpServletResponse response, List<Map<String, Object>> data) 
            throws IOException {
        try {
            Document document = new Document();
            ByteArrayOutputStream baos = new ByteArrayOutputStream();
            PdfWriter.getInstance(document, baos);
            
            document.open();
            
            // Add title
            Font titleFont = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
            Paragraph title = new Paragraph("Attendance Report", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(20);
            document.add(title);
            
            // Create table
            PdfPTable table = new PdfPTable(7);
            table.setWidthPercentage(100);
            
            // Add headers
            String[] headers = {"Student Name", "USN", "Subject", "Semester", "Teacher", "Date", "Status"};
            for (String header : headers) {
                PdfPCell cell = new PdfPCell(new Phrase(header));
                cell.setHorizontalAlignment(Element.ALIGN_CENTER);
                cell.setPadding(5);
                table.addCell(cell);
            }
            
            // Add data
            for (Map<String, Object> row : data) {
                table.addCell(new PdfPCell(new Phrase(row.get("student_name").toString())));
                table.addCell(new PdfPCell(new Phrase(row.get("usn").toString())));
                table.addCell(new PdfPCell(new Phrase(row.get("subject_name").toString())));
                table.addCell(new PdfPCell(new Phrase(row.get("semester_name").toString())));
                table.addCell(new PdfPCell(new Phrase(row.get("teacher_name").toString())));
                table.addCell(new PdfPCell(new Phrase(row.get("date").toString())));
                table.addCell(new PdfPCell(new Phrase(row.get("status").toString())));
            }
            
            document.add(table);
            document.close();
            
            // Set response headers
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "attachment; filename=attendance_report.pdf");
            
            // Write PDF to response
            response.getOutputStream().write(baos.toByteArray());
        } catch (DocumentException e) {
            throw new IOException("Error generating PDF: " + e.getMessage(), e);
        }
    }
    
    private void generateCSV(HttpServletResponse response, List<Map<String, Object>> data) 
            throws IOException {
        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=attendance_report.csv");
        
        try (PrintWriter writer = response.getWriter()) {
            // Write headers
            writer.println("Student Name,USN,Subject,Semester,Teacher,Date,Status");
            
            // Write data
            for (Map<String, Object> row : data) {
                writer.println(String.format("%s,%s,%s,%s,%s,%s,%s",
                    escapeCsvField(row.get("student_name").toString()),
                    escapeCsvField(row.get("usn").toString()),
                    escapeCsvField(row.get("subject_name").toString()),
                    escapeCsvField(row.get("semester_name").toString()),
                    escapeCsvField(row.get("teacher_name").toString()),
                    escapeCsvField(row.get("date").toString()),
                    escapeCsvField(row.get("status").toString())
                ));
            }
        }
    }
    
    private String escapeCsvField(String field) {
        if (field == null) return "";
        if (field.contains(",") || field.contains("\"") || field.contains("\n")) {
            return "\"" + field.replace("\"", "\"\"") + "\"";
        }
        return field;
    }
} 