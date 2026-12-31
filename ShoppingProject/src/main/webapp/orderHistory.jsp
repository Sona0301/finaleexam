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

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Order History</title>
</head>

<body>

<h2>My Order History</h2>

<table border="1" cellpadding="10">
    <tr>
        <th>Order ID</th>
        <th>Order Date</th>
        <th>Total Amount</th>
        <th>Status</th>
    </tr>

<%
try {
    if (dbUser == null || dbPassword == null) {
        throw new Exception("資料庫環境變數尚未設定");
    }

    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        // 取得目前會員的訂單紀錄
        String sql =
            "SELECT order_id, created_at, total_amount, status " +
            "FROM orders " +
            "WHERE member_id = ? " +
            "ORDER BY created_at DESC";

        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, memberId);

            try (ResultSet rs = pstmt.executeQuery()) {

                boolean hasOrders = false;

                while (rs.next()) {
                    hasOrders = true;

                    int orderId = rs.getInt("order_id");
                    Timestamp createdAt = rs.getTimestamp("created_at");
                    double totalAmount = rs.getDouble("total_amount");
                    String status = rs.getString("status");
%>

<tr>
    <td>
        <a href="orderDetail.jsp?order_id=<%= orderId %>">
            <%= orderId %>
        </a>
    </td>
    <td><%= createdAt %></td>
    <td><%= String.format("%.2f", totalAmount) %></td>
    <td><%= status %></td>
</tr>

<%
                }

                if (!hasOrders) {
%>
    <tr>
        <td colspan="4">No orders yet.</td>
    </tr>
<%
                }
            }
        }
    }

} catch (Exception e) {
    out.println("<p>Failed to load order history: "
        + e.getMessage() + "</p>");
}
%>

</table>

<br>

<a href="cart.jsp">Back to Shopping Cart</a>

</body>
</html>