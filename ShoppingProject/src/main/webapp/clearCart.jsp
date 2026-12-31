<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
    // 登入確認
    Integer memberId = (Integer) session.getAttribute("member_id");

    if (memberId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
    String dbUser = "root";
    String dbPassword = "db_password";

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");

        try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

            // 目前會員的購物車全部清空
            String sql = "DELETE FROM cart WHERE member_id = ?";

            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, memberId);
                pstmt.executeUpdate();
            }
        }

        response.sendRedirect("cart.jsp");
        return;

    } catch (Exception e) {
        e.printStackTrace();
        out.println("Error: " + e.getMessage());
    }
%>