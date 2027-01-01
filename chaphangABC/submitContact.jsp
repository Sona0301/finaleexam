<%@ include file="/WEB-INF/jspf/shop.jspf" %>
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
if(!"POST".equals(request.getMethod())){response.sendError(405);return;}
request.setCharacterEncoding("UTF-8");

// 取得表單資料
String customerName = request.getParameter("customerName");
String email = request.getParameter("email");
String inquiry = request.getParameter("inquiry");

// 檢查資料
if (customerName == null || customerName.trim().isEmpty() ||
    email == null || email.trim().isEmpty() ||
    inquiry == null || inquiry.trim().isEmpty() || customerName.length()>100 || email.length()>150 || inquiry.length()>5000 || !email.matches("^[^\\s@]+@[^\\s@]+[.][^\\s@]+$")) {

    response.sendRedirect("contactUs.jsp");
    return;
}

// 資料庫連線設定

try {

    try (Connection conn = openDB()) {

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
response.sendRedirect("contactUs.jsp?sent=1");return;
} catch (Exception e) {
    application.log("shop request",e);out.println("<p>暫時無法完成操作，請稍後再試。</p>");
}
%>