<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
request.setCharacterEncoding("UTF-8");

// 確認管理者是否已登入
Integer memberId = (Integer) session.getAttribute("member_id");
String role = (String) session.getAttribute("role");

if (memberId == null) {
    response.sendRedirect("login.jsp");
    return;
}

if (!"admin".equals(role)) {
    response.sendRedirect("cart.jsp");
    return;
}

// 資料庫連線設定
String url = "jdbc:mysql://localhost:3306/shopping?useSSL=false&serverTimezone=Asia/Taipei&characterEncoding=UTF-8";
String dbUser = "root";
String dbPassword = "db_password";

String[] statuses = {
    "未處理",
    "處理中",
    "已出貨",
    "配送中",
    "已完成"
};
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Orders</title>
</head>
<body>

<h2>All Orders</h2>

<table border="1" cellpadding="10">
    <tr>
        <th>Order ID</th>
        <th>Member ID</th>
        <th>Username</th>
        <th>Order Date</th>
        <th>Total Amount</th>
        <th>Status</th>
        <th>Update Status</th>
    </tr>

<%
try {
    Class.forName("com.mysql.cj.jdbc.Driver");

    try (Connection conn = DriverManager.getConnection(url, dbUser, dbPassword)) {

        String sql =
            "SELECT o.order_id, o.member_id, m.username, " +
            "o.created_at, o.total_amount, o.status " +
            "FROM orders o " +
            "JOIN members m ON o.member_id = m.member_id " +
            "ORDER BY o.created_at DESC";

        try (PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            boolean hasOrders = false;

            while (rs.next()) {
                hasOrders = true;

                int orderId = rs.getInt("order_id");
                int orderMemberId = rs.getInt("member_id");
                String username = rs.getString("username");
                Timestamp createdAt = rs.getTimestamp("created_at");
                double totalAmount = rs.getDouble("total_amount");
                String status = rs.getString("status");
%>

    <tr>
        <td><%= orderId %></td>
        <td><%= orderMemberId %></td>
        <td><%= username %></td>
        <td><%= createdAt %></td>
        <td>NT$ <%= String.format("%.2f", totalAmount) %></td>
        <td><%= status %></td>

        <td>
            <form action="updateOrderStatus.jsp" method="post">
                <input type="hidden" name="order_id"
                       value="<%= orderId %>">

                <select name="status">
                    <% for (String s : statuses) { %>
                        <option value="<%= s %>"
                            <%= s.equals(status) ? "selected" : "" %>>
                            <%= s %>
                        </option>
                    <% } %>
                </select>

                <button type="submit">Update</button>
            </form>
        </td>
    </tr>

<%
            }

            if (!hasOrders) {
%>
    <tr>
        <td colspan="7">No orders yet.</td>
    </tr>
<%
            }
        }
    }

} catch (Exception e) {
    out.println("<p>Failed to load orders: "
        + e.getMessage() + "</p>");
}
%>

</table>

</body>
</html>