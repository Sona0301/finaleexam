<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
request.setCharacterEncoding("UTF-8");

// 取得表單資料
String customerName = request.getParameter("customerName");
String email = request.getParameter("email");
String inquiry = request.getParameter("inquiry");

// 檢查資料
if (customerName == null || customerName.trim().isEmpty() ||
    email == null || email.trim().isEmpty() ||
    inquiry == null || inquiry.trim().isEmpty()) {

    response.sendRedirect("contactUs.jsp");
    return;
}

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 儲存聯絡表單
        String sql =
            "INSERT INTO contacts (customer_name, email, inquiry) " +
            "VALUES (?, ?, ?)";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setString(1, customerName.trim());
            pstmt.setString(2, email.trim());
            pstmt.setString(3, inquiry.trim());

            pstmt.executeUpdate();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Contact Submitted</title>
</head>
<body>

<h1>Thank You!</h1>
<p>Your inquiry has been submitted successfully.</p>

<a href="contactUs.jsp">Back to Contact Us</a>

</body>
</html>

<%
} catch (Exception e) {
    out.println("<p>Failed to submit inquiry: "
        + e.getMessage() + "</p>");
}
%>