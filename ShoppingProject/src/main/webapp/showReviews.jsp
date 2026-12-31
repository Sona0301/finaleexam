<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
request.setCharacterEncoding("UTF-8");

// 取得商品編號
String productIdParam = request.getParameter("product_id");

if (productIdParam == null || productIdParam.trim().isEmpty()) {
    out.println("<p>Product ID is missing.</p>");
    return;
}

int productId;

try {
    productId = Integer.parseInt(productIdParam);

    if (productId <= 0) {
        out.println("<p>Invalid Product ID.</p>");
        return;
    }

} catch (NumberFormatException e) {
    out.println("<p>Invalid Product ID.</p>");
    return;
}

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Product Reviews</title>
</head>
<body>

<h2>Product Reviews</h2>

<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        String sql =
            "SELECT r.rating, r.comment, r.created_at, m.username " +
            "FROM reviews r " +
            "JOIN members m ON r.member_id = m.member_id " +
            "WHERE r.product_id = ? " +
            "ORDER BY r.created_at DESC";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, productId);

            try (ResultSet rs = pstmt.executeQuery()) {

                boolean hasReviews = false;

                while (rs.next()) {
                    hasReviews = true;

                    int rating = rs.getInt("rating");
                    String comment = rs.getString("comment");
                    Timestamp createdAt = rs.getTimestamp("created_at");
                    String username = rs.getString("username");
%>

<hr>

<p>Username: <%= username %></p>
<p>Rating: <%= rating %> / 5</p>
<p>Comment: <%= comment %></p>
<p>Date: <%= createdAt %></p>

<%
                }

                if (!hasReviews) {
%>

<p>No reviews yet.</p>

<%
                }
            }
        }
    }

} catch (Exception e) {
    out.println("<p>Failed to load reviews: "
        + e.getMessage() + "</p>");
}
%>

<br>

<a href="javascript:history.back()">Back</a>

</body>
</html>