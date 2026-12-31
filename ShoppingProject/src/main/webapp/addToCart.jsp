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

// 取得商品 ID
String productIdParam = request.getParameter("product_id");

if (productIdParam == null || !productIdParam.matches("\\d+")) {
    out.println("Invalid product ID.");
    return;
}

int productId = Integer.parseInt(productIdParam);

String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 檢查商品是否存在及庫存是否足夠
        String checkSql = "SELECT stock FROM products WHERE product_id = ?";

        try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
            checkStmt.setInt(1, productId);

            try (ResultSet rs = checkStmt.executeQuery()) {
                if (!rs.next()) {
                    out.println("Product not found.");
                    return;
                }

                if (rs.getInt("stock") <= 0) {
                    out.println("This product is out of stock.");
                    return;
                }
            }
        }

        // 將商品加入購物車，若商品已存在則增加數量
        String sql = "INSERT INTO cart (member_id, product_id, quantity) " +
                     "VALUES (?, ?, 1) " +
                     "ON DUPLICATE KEY UPDATE quantity = quantity + 1";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, memberId);
            pstmt.setInt(2, productId);
            pstmt.executeUpdate();
        }
    }

    response.sendRedirect("cart.jsp");
    return;

} catch (Exception e) {
    out.println("Failed to add product to cart: " + e.getMessage());
}
%>