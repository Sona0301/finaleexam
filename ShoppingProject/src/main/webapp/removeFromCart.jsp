```jsp
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
request.setCharacterEncoding("UTF-8");

// 確認使用者是否已登入
Integer memberId = (Integer) session.getAttribute("member_id");

if (memberId == null) {
    response.sendRedirect("login.jsp");
    return;
}

// 取得商品ID
String productIdStr = request.getParameter("product_id");

int productId = 0;

try {
    productId = Integer.parseInt(productIdStr);
} catch (NumberFormatException e) {
    response.sendRedirect("cart.jsp");
    return;
}

if (productId <= 0) {
    response.sendRedirect("cart.jsp");
    return;
}

String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

try {
    if (dbUser == null || dbPassword == null) {
        throw new Exception("資料庫環境變數尚未設定");
    }

    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 刪除目前會員購物車中的指定商品
        String sql =
            "DELETE FROM cart WHERE member_id = ? AND product_id = ?";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, memberId);
            pstmt.setInt(2, productId);

            pstmt.executeUpdate();
        }
    }

    // 刪除完成後返回購物車
    response.sendRedirect("cart.jsp");
    return;

} catch (Exception e) {
    e.printStackTrace();
    out.println("<p>Failed to remove item: "
        + e.getMessage() + "</p>");
}
%>